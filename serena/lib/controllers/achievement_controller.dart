import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/models/achievement.dart';
import 'package:serena/repositories/achievement_repository.dart';

/// Mengelola master pencapaian (`achievements`) dan progres pengguna
/// (`user_achievements`) dari Supabase.
class AchievementController extends GetxController {
  AchievementController({required this.repo});

  final AchievementRepository repo;

  final achievements = <Achievement>[].obs;
  final userAchievements = <UserAchievement>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  Worker? _authWorker;

  String? get _uid {
    if (!Get.isRegistered<AuthController>()) return null;
    final auth = Get.find<AuthController>();
    return auth.user.value?.id ?? auth.authRepo.currentUserId;
  }

  int get totalCount => achievements.length;

  int get unlockedCount {
    final unlockedIds = userAchievements
        .where((ua) => ua.isUnlocked)
        .map((ua) => ua.achievementId)
        .toSet();
    return achievements.where((a) => unlockedIds.contains(a.id)).length;
  }

  UserAchievement? _entryFor(String achievementId) {
    for (final ua in userAchievements) {
      if (ua.achievementId == achievementId) return ua;
    }
    return null;
  }

  int progressFor(String achievementId) =>
      _entryFor(achievementId)?.progress ?? 0;

  bool isUnlocked(String achievementId) =>
      _entryFor(achievementId)?.isUnlocked ?? false;

  DateTime? unlockedAtFor(String achievementId) =>
      _entryFor(achievementId)?.unlockedAt;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<AuthController>()) {
      final auth = Get.find<AuthController>();
      _authWorker = ever(auth.user, (profile) {
        final uid = profile?.id ?? auth.authRepo.currentUserId;
        if (uid == null) {
          clear();
        } else {
          fetchAll();
        }
      });
    }

    if (_uid != null) {
      fetchAll();
    }
  }

  @override
  void onClose() {
    _authWorker?.dispose();
    super.onClose();
  }

  void clear() {
    achievements.clear();
    userAchievements.clear();
    errorMessage.value = null;
    isLoading.value = false;
  }

  Future<void> fetchAll() async {
    final uid = _uid;
    if (uid == null) {
      clear();
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await Future.wait([
        repo.fetchAchievements(),
        repo.fetchUserAchievements(uid),
      ]);
      achievements.value = results[0] as List<Achievement>;
      userAchievements.value = results[1] as List<UserAchievement>;
    } on Object catch (e) {
      debugPrint('AchievementController.fetchAll error: $e');
      errorMessage.value = 'Gagal memuat pencapaian.';
    } finally {
      isLoading.value = false;
    }
  }
}
