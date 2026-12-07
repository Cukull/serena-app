// ignore_for_file: public_member_api_docs
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/focus_session.dart';
import 'package:serena/models/task.dart';
import 'package:serena/services/soundscape_service.dart';

/// Tampilan timer sesi fokus lengkap dengan task picker nyata, fase istirahat,
/// Soundscape, dan Focus Shield.
class FocusTimerView extends StatefulWidget {
  const FocusTimerView({
    required this.mode,
    required this.initialMinutes,
    this.initialTask,
    this.defaultFocusShield = false,
    this.allowAdjust = true,
    this.title,
    super.key,
  });

  final FocusMode mode;
  final int initialMinutes;
  final Task? initialTask;
  final bool defaultFocusShield;
  final bool allowAdjust;
  final String? title;

  @override
  State<FocusTimerView> createState() => _FocusTimerViewState();
}

class _FocusTimerViewState extends State<FocusTimerView> {
  late int _minutes = widget.initialMinutes;
  late int _breakMinutes = 5;
  Task? _selectedTask;

  FocusController get c => Get.find<FocusController>();

  List<int> get _focusOptions => switch (widget.mode) {
        FocusMode.examMode => [45, 60, 90, 120],
        FocusMode.deepFocus => [30, 45, 60, 90],
        FocusMode.pomodoro => [25, 30, 45, 60],
      };

  static const _breakOptions = [5, 10, 15, 20];

  @override
  void initState() {
    super.initState();
    _selectedTask = widget.initialTask ?? c.activeTask.value;
    _breakMinutes = c.breakMinutes.value;
    if (widget.defaultFocusShield && !c.isActive) {
      c.toggleFocusShield(true);
    }
  }

  Future<bool> _confirmLeaveIfActive() async {
    final active = c.phase.value == FocusPhase.running ||
        c.phase.value == FocusPhase.paused;
    if (!active) return true;

    final shield = c.focusShieldEnabled.value;
    final leave = await showAppConfirmDialog(
      context,
      title: shield ? 'Focus Shield Aktif' : 'Batalkan Sesi?',
      message: shield
          ? 'Focus Shield aktif — yakin keluar? Sesi >1 menit akan dicatat sebagai dibatalkan.'
          : 'Sesi fokus sedang berjalan. Jika keluar dan membatalkan sesi (>1 menit), riwayat akan dicatat sebagai dibatalkan.',
      cancelLabel: 'Tetap Fokus',
      confirmLabel: 'Keluar & Batalkan',
      type: AppFeedbackType.warning,
      isDestructive: true,
    );
    if (leave) {
      await c.cancel();
      return true;
    }
    return false;
  }

  Future<void> _handleStart() async {
    if (c.isActive && c.mode.value != widget.mode) {
      final replace = await showAppConfirmDialog(
        context,
        title: 'Sesi Lain Sedang Berjalan',
        message: 'Mode ${c.mode.value.label} sedang aktif. Ganti dengan sesi '
            '${widget.mode.label} baru?',
        cancelLabel: 'Batal',
        confirmLabel: 'Ganti Sesi',
        type: AppFeedbackType.warning,
      );
      if (!replace) return;
      await c.cancel();
    }

    c.start(
      widget.mode,
      _minutes,
      breakMins: _breakMinutes,
      task: _selectedTask,
      shield: c.focusShieldEnabled.value,
    );
  }

  Future<void> _showTaskPickerSheet() async {
    final activeTasks = Get.isRegistered<TaskController>()
        ? Get.find<TaskController>()
            .tasks
            .where(
              (t) =>
                  t.status != TaskStatus.completed &&
                  t.status != TaskStatus.cancelled,
            )
            .toList()
        : <Task>[];

    await showAppSheet(
      context,
      title: 'Pilih Tugas Fokus',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TaskPickerTile(
            title: 'Fokus Umum (tanpa tugas)',
            subtitle: 'Belajar mandiri atau membaca materi bebas',
            selected: _selectedTask == null,
            onTap: () {
              setState(() => _selectedTask = null);
              c.activeTask.value = null;
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 8),
          if (activeTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Belum ada tugas aktif di Jadwal.',
                textAlign: TextAlign.center,
                style: AppTypography.subtitle,
              ),
            )
          else
            for (final t in activeTasks) ...[
              _TaskPickerTile(
                title: t.title,
                subtitle: [
                  if (t.courseName != null && t.courseName!.isNotEmpty)
                    t.courseName!,
                  if (t.deadline != null)
                    DateFormat('d MMM, HH:mm').format(t.deadline!.toLocal()),
                ].join(' · '),
                selected: _selectedTask?.id == t.id,
                onTap: () {
                  setState(() => _selectedTask = t);
                  c.activeTask.value = t;
                  Navigator.of(context).pop();
                },
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeaveIfActive() && context.mounted) {
          Get.back<void>();
        }
      },
      child: SerenaBackground(
        child: Scaffold(
          backgroundColor: AppColors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                _buildTopHeader(),
                Expanded(
                  child: Obx(() {
                    final phase = c.phase.value;
                    final isThisModeActive =
                        (phase == FocusPhase.running ||
                            phase == FocusPhase.paused) &&
                        c.mode.value == widget.mode;
                    final isBreak = phase == FocusPhase.breakTime;
                    final isCompleted = phase == FocusPhase.completed;

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      children: [
                        _buildTaskPreview(isThisModeActive || isBreak),
                        const SizedBox(height: 16),
                        if (isCompleted)
                          _buildCompletedSummary()
                        else ...[
                          _buildTimerDisplay(isThisModeActive, isBreak),
                          const SizedBox(height: 18),
                          if (!isBreak) ...[
                            _buildDurationCard(isThisModeActive),
                            const SizedBox(height: 14),
                          ],
                          _buildSoundscapeCard(),
                          const SizedBox(height: 12),
                          _buildFocusShieldCard(),
                          const SizedBox(height: 14),
                          const Text(
                            'Selesai sesi tidak berarti tugas sudah dikumpulkan ke LMS.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 18),
                          _buildActionButtons(isThisModeActive, isBreak),
                        ],
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Kembali',
            child: GestureDetector(
              onTap: () async {
                if (await _confirmLeaveIfActive()) {
                  Get.back<void>();
                }
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.rgbaSoftBorder80,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.rgbaShadowBlue08,
                      offset: Offset(0, 2),
                      blurRadius: 6,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.chevronLeft,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title ?? widget.mode.label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                Text(
                  'Fokus pada satu tugas hingga selesai',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slatePeriwinkle,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Laporan Fokus',
            child: GestureDetector(
              onTap: () => Get.toNamed<void>(Routes.focusHistory),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.rgbaSoftBorder80,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.rgbaShadowBlue08,
                      offset: Offset(0, 2),
                      blurRadius: 6,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.barChart3,
                  size: 17,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskPreview(bool locked) {
    final task = c.activeTask.value ?? _selectedTask;
    final eyebrow = task != null
        ? [
            if (task.courseName?.trim().isNotEmpty ?? false)
              task.courseName!.trim().toUpperCase(),
            if (task.lecturer?.trim().isNotEmpty ?? false)
              task.lecturer!.trim().toUpperCase(),
          ].join(' · ')
        : widget.mode.label.toUpperCase();
    final safeEyebrow = eyebrow.isEmpty
        ? (task?.taskType.label.toUpperCase() ?? widget.mode.label.toUpperCase())
        : eyebrow;
    final title = task?.title ?? 'Fokus Umum (tanpa tugas)';
    final meta = task == null
        ? 'Ketuk untuk memilih tugas dari Jadwal'
        : [
            if (task.deadline != null)
              DateFormat('d MMM, HH:mm').format(task.deadline!.toLocal()),
            if (task.locationChannel != null) task.locationChannel!.label,
          ].join(' · ');

    return GestureDetector(
      onTap: locked ? null : _showTaskPickerSheet,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.rgbaCoolBorder90,
          ),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.rgbaBlue12,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                widget.mode == FocusMode.examMode
                    ? LucideIcons.shield
                    : widget.mode == FocusMode.deepFocus
                        ? LucideIcons.brain
                        : LucideIcons.database,
                color: AppColors.webLink,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    safeEyebrow,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textMuted,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta.isEmpty ? 'Tugas aktif terpilih' : meta,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: AppColors.slatePeriwinkle,
                    ),
                  ),
                ],
              ),
            ),
            if (!locked)
              const Icon(
                Icons.swap_horiz_rounded,
                size: 20,
                color: AppColors.indigo500,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerDisplay(bool isActive, bool isBreak) {
    final isRunning = isActive && c.isRunning;
    final isPaused = isActive && c.phase.value == FocusPhase.paused;

    final String timeStr;
    if (isActive || isBreak) {
      timeStr = c.formattedRemaining;
    } else {
      final m = _minutes.toString().padLeft(2, '0');
      timeStr = '$m:00';
    }

    final statusText = isBreak
        ? 'Waktu istirahat'
        : isRunning
            ? 'Sedang fokus'
            : isPaused
                ? 'Sesi dijeda'
                : 'Siap fokus';

    final dotColor = isBreak
        ? AppColors.emerald
        : isPaused
            ? AppColors.warning
            : AppColors.indigo500;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.rgbaIndigo500Alpha10,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  statusText,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.indigo600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            timeStr,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 64,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -2,
              height: 1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Waktu tersisa: fokus $_minutes menit / istirahat $_breakMinutes min',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppColors.slatePeriwinkle,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ambil napas sejenak, lalu lanjutkan fokusmu.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationCard(bool locked) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.rgbaFrostBorder90,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.rgbaCoolBlue05,
            offset: Offset(0, 4),
            blurRadius: 14,
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Atur Durasi',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Sesuaikan fokus dan istirahat',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: AppColors.slatePeriwinkle,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  c.breakMinutes.value = _breakMinutes;
                  showAppToast(
                    context,
                    'Durasi fokus $_minutes mnt disimpan ✓',
                    type: AppFeedbackType.success,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.indigo500,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Simpan Durasi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < _focusOptions.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _DurationPillBtn(
                    label: '${_focusOptions[i]} mnt',
                    selected: _minutes == _focusOptions[i],
                    onTap: locked
                        ? null
                        : () => setState(() => _minutes = _focusOptions[i]),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceInput,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.rgbaSoftBorder90,
                  ),
                ),
                child: Text(
                  '$_minutes',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'fokus · menit',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < _breakOptions.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _DurationPillBtn(
                    label: '${_breakOptions[i]} mnt',
                    selected: _breakMinutes == _breakOptions[i],
                    onTap: () {
                      setState(() => _breakMinutes = _breakOptions[i]);
                      c.breakMinutes.value = _breakOptions[i];
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceInput,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.rgbaSoftBorder90,
                  ),
                ),
                child: Text(
                  '$_breakMinutes',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'istirahat · menit',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSoundscapeCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.headphones,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text('SOUNDSCAPE AMBIENT', style: AppTypography.sectionLabel),
            ],
          ),
          const SizedBox(height: 10),
          Obx(() {
            final current = c.selectedSoundscape.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final track in SoundscapeTrack.values)
                      _DurationChip(
                        label: track.label,
                        selected: current == track,
                        onTap: () => c.setSoundscape(track),
                      ),
                  ],
                ),
                if (current != SoundscapeTrack.off) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.volume2,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                      Expanded(
                        child: Slider(
                          value: c.soundscapeVolume.value,
                          min: 0,
                          max: 1,
                          activeColor: AppColors.primary,
                          onChanged: c.setVolume,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFocusShieldCard() {
    return Obx(() {
      final enabled = c.focusShieldEnabled.value;
      final distractions = c.distractionCount.value;
      return AppCard(
        child: Row(
          children: [
            const AppIconTile(
              background: AppColors.tileViolet,
              child: Icon(
                LucideIcons.shieldCheck,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Focus Shield', style: AppTypography.fieldValue),
                  Text(
                    enabled && distractions > 0
                        ? 'Layar tetap menyala · $distractions perpindahan app'
                        : 'Jaga layar menyala & pantau distraksi',
                    style: AppTypography.subtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            AppSwitch(
              value: enabled,
              semanticLabel: 'Aktifkan Focus Shield',
              onChanged: c.toggleFocusShield,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildActionButtons(bool isActive, bool isBreak) {
    if (isBreak) {
      return AppFilledButton(
        label: 'Lewati Istirahat',
        style: AppButtonStyle.ghost,
        onTap: c.skipBreak,
      );
    }
    if (!isActive) {
      return Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.slate100,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    LucideIcons.pause,
                    size: 16,
                    color: AppColors.slate400,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Jeda',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate400,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: _handleStart,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.royalBlue, AppColors.indigoViolet],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.rgbaRoyalBlue30,
                      offset: Offset(0, 4),
                      blurRadius: 12,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      LucideIcons.play,
                      size: 16,
                      color: AppColors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Mulai Sesi',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    final isRunning = c.isRunning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: isRunning ? c.pause : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: AppColors.slate100,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        LucideIcons.pause,
                        size: 16,
                        color: isRunning
                            ? AppColors.slate700
                            : AppColors.slate400,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Jeda',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isRunning
                              ? AppColors.slate700
                              : AppColors.slate400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: !isRunning ? c.resume : null,
                child: Opacity(
                  opacity: !isRunning ? 1 : 0.65,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.royalBlue, AppColors.indigoViolet],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.rgbaRoyalBlue30,
                          offset: Offset(0, 4),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          LucideIcons.play,
                          size: 16,
                          color: AppColors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Lanjutkan',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: c.finish,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.rgbaSoftBorder90,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  LucideIcons.check,
                  size: 16,
                  color: AppColors.textPrimary,
                ),
                const SizedBox(width: 6),
                Text(
                  '✓ Selesai Sesi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: c.cancel,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: Text(
                'Batalkan Sesi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dangerDark,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedSummary() {
    final session = c.lastCompletedSession.value;
    final mins = session?.actualMinutes ?? session?.plannedMinutes ?? _minutes;
    final distractions = c.distractionCount.value;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              gradient: AppColors.emeraldGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              LucideIcons.check,
              size: 32,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text('Sesi Fokus Selesai!', style: AppTypography.h3),
          const SizedBox(height: 6),
          Text(
            'Kamu fokus selama $mins menit'
            '${c.focusShieldEnabled.value ? ' · $distractions gangguan terdeteksi' : ''}.',
            textAlign: TextAlign.center,
            style: AppTypography.subtitle,
          ),
          const SizedBox(height: 22),
          AppFilledButton(
            label: 'Mulai Istirahat (${c.breakMinutes.value} mnt)',
            onTap: c.startBreak,
          ),
          const SizedBox(height: 10),
          AppFilledButton(
            label: 'Selesai & Lihat Laporan',
            style: AppButtonStyle.ghost,
            onTap: () {
              c.dismissCompleted();
              Get.toNamed<void>(Routes.focusHistory);
            },
          ),
        ],
      ),
    );
  }
}

class _DurationPillBtn extends StatelessWidget {
  const _DurationPillBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.indigo500 : AppColors.slate100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.indigo500
                : AppColors.rgbaSoftBorder80,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.white : AppColors.slate600,
          ),
        ),
      ),
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTint : AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.chipLabel.copyWith(
            fontSize: 12.5,
            color: selected ? AppColors.primaryDark : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _TaskPickerTile extends StatelessWidget {
  const _TaskPickerTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTint : AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.fieldValue),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTypography.caption),
                  ],
                ],
              ),
            ),
            if (selected)
              const Icon(LucideIcons.check, size: 18, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
