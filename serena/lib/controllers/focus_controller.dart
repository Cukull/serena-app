import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/models/focus_session.dart';
import 'package:serena/models/task.dart';
import 'package:serena/repositories/focus_repository.dart';
import 'package:serena/services/focus_shield_service.dart';
import 'package:serena/services/soundscape_service.dart';

/// Fase timer fokus.
enum FocusPhase { idle, running, paused, breakTime, completed }

/// Timer fokus (idle → running → paused → breakTime → completed/cancelled),
/// lengkap dengan persistence background, Soundscape, dan Focus Shield.
class FocusController extends GetxController with WidgetsBindingObserver {
  FocusController({
    required this.repo,
    SoundscapeService? soundscapeService,
    FocusShieldService? shieldService,
    bool enablePersistence = true,
  })  : _soundscape = soundscapeService ?? SoundscapeService(),
        _shield = shieldService ?? FocusShieldService(),
        _enablePersistence = enablePersistence;

  static const _activeStateKey = 'active_focus_state';

  final FocusRepository repo;
  final SoundscapeService _soundscape;
  final FocusShieldService _shield;
  final bool _enablePersistence;

  final sessions = <FocusSession>[].obs;
  final phase = FocusPhase.idle.obs;
  final mode = FocusMode.pomodoro.obs;
  final totalSeconds = 0.obs;
  final remainingSeconds = 0.obs;
  final isLoading = false.obs;

  final activeTask = Rxn<Task>();
  final breakMinutes = 5.obs;
  final selectedSoundscape = SoundscapeTrack.off.obs;
  final soundscapeVolume = 0.6.obs;
  final focusShieldEnabled = false.obs;
  final distractionCount = 0.obs;
  final lastCompletedSession = Rxn<FocusSession>();

  Timer? _timer;
  DateTime? _startedAt;
  DateTime? _targetEndTime;
  Worker? _authWorker;

  String? get _uid {
    if (!Get.isRegistered<AuthController>()) return null;
    final auth = Get.find<AuthController>();
    return auth.user.value?.id ?? auth.authRepo.currentUserId;
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);

    if (Get.isRegistered<AuthController>()) {
      final auth = Get.find<AuthController>();
      _authWorker = ever(auth.user, (profile) {
        final uid = profile?.id ?? auth.authRepo.currentUserId;
        if (uid == null) {
          clear();
        } else {
          _loadForUser(uid);
        }
      });
    }

    final uid = _uid;
    if (uid != null) {
      _loadForUser(uid);
    }
    _restoreActiveState();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _authWorker?.dispose();
    _timer?.cancel();
    unawaited(_soundscape.dispose());
    unawaited(_shield.disable());
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (phase.value == FocusPhase.running && focusShieldEnabled.value) {
        distractionCount.value++;
      }
    } else if (state == AppLifecycleState.resumed) {
      if ((phase.value == FocusPhase.running ||
              phase.value == FocusPhase.breakTime) &&
          _targetEndTime != null) {
        final diff = _targetEndTime!.difference(DateTime.now()).inSeconds;
        if (diff <= 0) {
          remainingSeconds.value = 0;
          if (phase.value == FocusPhase.breakTime) {
            skipBreak();
          } else {
            unawaited(finish());
          }
        } else {
          remainingSeconds.value = diff;
        }
      }
    }
  }

  void _loadForUser(String uid) {
    final cached = repo.getLocalSessions(uid);
    if (cached.isNotEmpty) {
      sessions.value = cached;
    }
    fetchSessions();
  }

  void clear() {
    _timer?.cancel();
    _startedAt = null;
    _targetEndTime = null;
    _clearPersistedState();
    phase.value = FocusPhase.idle;
    totalSeconds.value = 0;
    remainingSeconds.value = 0;
    activeTask.value = null;
    distractionCount.value = 0;
    lastCompletedSession.value = null;
    sessions.clear();
    isLoading.value = false;
    unawaited(_soundscape.stop());
    unawaited(_shield.disable());
  }

  Future<void> fetchSessions({
    int? limit = 30,
    DateTime? from,
    DateTime? to,
  }) async {
    final uid = _uid;
    if (uid == null) {
      sessions.clear();
      return;
    }
    isLoading.value = true;
    try {
      sessions.value = await repo.fetchSessions(
        uid,
        limit: limit,
        from: from,
        to: to,
      );
    } on Object {
      final cached = repo.getLocalSessions(uid);
      if (cached.isNotEmpty) {
        sessions.value = cached;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteSession(String id) async {
    sessions.removeWhere((s) => s.id == id);
    try {
      await repo.deleteSession(id, userId: _uid);
    } on Object catch (e) {
      debugPrint('deleteSession error: $e');
    }
  }

  String get formattedRemaining {
    final s = remainingSeconds.value;
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  double get progress => totalSeconds.value == 0
      ? 0
      : (1 - (remainingSeconds.value / totalSeconds.value)).clamp(0.0, 1.0);

  bool get isRunning => phase.value == FocusPhase.running;
  bool get isActive =>
      phase.value == FocusPhase.running ||
      phase.value == FocusPhase.paused ||
      phase.value == FocusPhase.breakTime;

  void start(
    FocusMode m,
    int minutes, {
    int? breakMins,
    Task? task,
    bool? shield,
  }) {
    _timer?.cancel();
    mode.value = m;
    if (breakMins != null) breakMinutes.value = breakMins;
    if (task != null) activeTask.value = task;
    if (shield != null) focusShieldEnabled.value = shield;

    distractionCount.value = 0;
    lastCompletedSession.value = null;
    totalSeconds.value = minutes * 60;
    remainingSeconds.value = minutes * 60;
    _startedAt = DateTime.now();
    _targetEndTime = _startedAt!.add(Duration(seconds: totalSeconds.value));
    phase.value = FocusPhase.running;
    _persistActiveState();
    _startTicker();

    if (selectedSoundscape.value != SoundscapeTrack.off) {
      unawaited(_soundscape.play(selectedSoundscape.value));
    }
    if (focusShieldEnabled.value) {
      unawaited(_shield.enable());
    }
  }

  void startBreak([int? customMinutes]) {
    final mins = customMinutes ?? breakMinutes.value;
    if (mins <= 0) {
      skipBreak();
      return;
    }
    _timer?.cancel();
    totalSeconds.value = mins * 60;
    remainingSeconds.value = mins * 60;
    _targetEndTime = DateTime.now().add(Duration(seconds: totalSeconds.value));
    phase.value = FocusPhase.breakTime;
    _persistActiveState();
    _startTicker();
    unawaited(_soundscape.pause());
    unawaited(_shield.disable());
  }

  void skipBreak() {
    _timer?.cancel();
    _targetEndTime = null;
    _clearPersistedState();
    phase.value = FocusPhase.idle;
    totalSeconds.value = 0;
    remainingSeconds.value = 0;
  }

  void dismissCompleted() {
    if (phase.value == FocusPhase.completed) {
      phase.value = FocusPhase.idle;
    }
  }

  Future<void> setSoundscape(SoundscapeTrack track) async {
    selectedSoundscape.value = track;
    if (track == SoundscapeTrack.off) {
      await _soundscape.stop();
    } else if (phase.value == FocusPhase.running) {
      await _soundscape.play(track);
    }
  }

  Future<void> setVolume(double volume) async {
    soundscapeVolume.value = volume.clamp(0.0, 1.0);
    await _soundscape.setVolume(soundscapeVolume.value);
  }

  Future<void> toggleFocusShield(bool enabled) async {
    focusShieldEnabled.value = enabled;
    if (enabled && phase.value == FocusPhase.running) {
      await _shield.enable();
    } else {
      await _shield.disable();
    }
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_targetEndTime != null &&
        (phase.value == FocusPhase.running ||
            phase.value == FocusPhase.breakTime)) {
      final diff = _targetEndTime!.difference(DateTime.now()).inSeconds;
      if (diff <= 0) {
        remainingSeconds.value = 0;
        if (phase.value == FocusPhase.breakTime) {
          skipBreak();
        } else {
          unawaited(finish());
        }
      } else {
        remainingSeconds.value = diff;
      }
    } else {
      if (remainingSeconds.value <= 1) {
        remainingSeconds.value = 0;
        if (phase.value == FocusPhase.breakTime) {
          skipBreak();
        } else {
          unawaited(finish());
        }
      } else {
        remainingSeconds.value--;
      }
    }
  }

  void pause() {
    if (phase.value != FocusPhase.running) return;
    _timer?.cancel();
    _targetEndTime = null;
    phase.value = FocusPhase.paused;
    _persistActiveState();
    unawaited(_soundscape.pause());
  }

  void resume() {
    if (phase.value != FocusPhase.paused) return;
    _targetEndTime =
        DateTime.now().add(Duration(seconds: remainingSeconds.value));
    phase.value = FocusPhase.running;
    _persistActiveState();
    _startTicker();
    if (selectedSoundscape.value != SoundscapeTrack.off) {
      unawaited(_soundscape.resume());
    }
  }

  Future<void> finish() async {
    _timer?.cancel();
    final elapsed = totalSeconds.value - remainingSeconds.value;
    _targetEndTime = null;
    _clearPersistedState();
    phase.value = FocusPhase.completed;
    await _soundscape.stop();
    await _shield.disable();
    await _record(elapsed, FocusStatus.completed);
  }

  Future<void> cancel() async {
    _timer?.cancel();
    final elapsed = totalSeconds.value - remainingSeconds.value;
    final wasRunningOrPaused = phase.value == FocusPhase.running ||
        phase.value == FocusPhase.paused;
    _targetEndTime = null;
    _clearPersistedState();
    phase.value = FocusPhase.idle;
    await _soundscape.stop();
    await _shield.disable();
    // Sesi dibatalkan hanya disimpan bila sudah berjalan >= 1 menit.
    if (wasRunningOrPaused && elapsed >= 60) {
      await _record(elapsed, FocusStatus.cancelled);
    }
  }

  Future<void> _record(int actualSeconds, FocusStatus status) async {
    final uid = _uid;
    if (uid == null) return;
    final now = DateTime.now();
    final started =
        _startedAt ?? now.subtract(Duration(seconds: actualSeconds));
    final plannedMins =
        (totalSeconds.value ~/ 60) > 0 ? (totalSeconds.value ~/ 60) : 1;
    final session = FocusSession(
      id: '',
      userId: uid,
      taskId: activeTask.value?.id,
      mode: mode.value,
      plannedMinutes: plannedMins,
      actualMinutes: actualSeconds ~/ 60,
      breakMinutes: breakMinutes.value,
      soundscape: selectedSoundscape.value.dbValue,
      focusShieldEnabled: focusShieldEnabled.value,
      startedAt: started,
      endedAt: now,
      status: status,
    );
    try {
      final saved = await repo.insertSession(session);
      lastCompletedSession.value = saved;
      sessions.insert(0, saved);
      await fetchSessions();
    } on Object catch (e) {
      debugPrint('FocusController._record error: $e');
    }
  }

  void _persistActiveState() {
    if (!_enablePersistence) return;
    try {
      unawaited(
        GetStorage()
            .write(_activeStateKey, {
              'mode': mode.value.dbValue,
              'phase': phase.value.name,
              'total_seconds': totalSeconds.value,
              'remaining_seconds': remainingSeconds.value,
              'started_at': _startedAt?.toUtc().toIso8601String(),
              'end_at': _targetEndTime?.toUtc().toIso8601String(),
              'break_minutes': breakMinutes.value,
              'task_id': activeTask.value?.id,
              'shield': focusShieldEnabled.value,
              'soundscape': selectedSoundscape.value.dbValue,
            })
            .catchError((_) {}),
      );
    } on Object catch (_) {}
  }

  void _clearPersistedState() {
    if (!_enablePersistence) return;
    try {
      unawaited(GetStorage().remove(_activeStateKey).catchError((_) {}));
    } on Object catch (_) {}
  }

  void _restoreActiveState() {
    if (!_enablePersistence) return;
    try {
      final raw = GetStorage().read<Map<String, dynamic>>(_activeStateKey);
      if (raw == null) return;
      final savedPhase = raw['phase'] as String?;
      if (savedPhase != FocusPhase.running.name &&
          savedPhase != FocusPhase.paused.name &&
          savedPhase != FocusPhase.breakTime.name) {
        return;
      }

      mode.value = focusModeFromDb(raw['mode'] as String?);
      totalSeconds.value = raw['total_seconds'] as int? ?? 0;
      breakMinutes.value = raw['break_minutes'] as int? ?? 5;
      focusShieldEnabled.value = raw['shield'] as bool? ?? false;
      selectedSoundscape.value =
          soundscapeTrackFromDb(raw['soundscape'] as String?);

      final taskId = raw['task_id'] as String?;
      if (taskId != null && Get.isRegistered<TaskController>()) {
        for (final t in Get.find<TaskController>().tasks) {
          if (t.id == taskId) {
            activeTask.value = t;
            break;
          }
        }
      }

      final startedStr = raw['started_at'] as String?;
      if (startedStr != null) {
        _startedAt = DateTime.tryParse(startedStr)?.toLocal();
      }

      if (savedPhase == FocusPhase.paused.name) {
        remainingSeconds.value = raw['remaining_seconds'] as int? ?? 0;
        phase.value = FocusPhase.paused;
        return;
      }

      final endStr = raw['end_at'] as String?;
      final endAt = endStr == null ? null : DateTime.tryParse(endStr)?.toLocal();
      if (endAt == null) return;
      final diff = endAt.difference(DateTime.now()).inSeconds;
      if (diff <= 0) {
        _clearPersistedState();
        return;
      }

      _targetEndTime = endAt;
      remainingSeconds.value = diff;
      phase.value = savedPhase == FocusPhase.breakTime.name
          ? FocusPhase.breakTime
          : FocusPhase.running;
      _startTicker();
    } on Object catch (_) {}
  }
}
