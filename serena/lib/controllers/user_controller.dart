import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/models/profile.dart';
import 'package:serena/models/user_preferences.dart';
import 'package:serena/repositories/profile_repository.dart';

/// Profil & preferensi pengguna, sinkron dengan AuthController.user.
class UserController extends GetxController {
  UserController({required this.repo});

  final ProfileRepository repo;
  final isLoading = false.obs;
  final preferences = Rxn<UserPreferences>();

  Worker? _authWorker;

  Profile? get profile => Get.isRegistered<AuthController>()
      ? Get.find<AuthController>().user.value
      : null;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<AuthController>()) {
      final auth = Get.find<AuthController>();
      _authWorker = ever(auth.user, (p) {
        if (p == null) {
          preferences.value = null;
        } else if (preferences.value?.userId != p.id) {
          loadPreferences(p.id);
        }
      });
      final uid = auth.user.value?.id ?? auth.authRepo.currentUserId;
      if (uid != null) {
        loadPreferences(uid);
      }
    }
  }

  @override
  void onClose() {
    _authWorker?.dispose();
    super.onClose();
  }

  void clear() {
    preferences.value = null;
    isLoading.value = false;
  }

  Future<void> refreshProfile() async {
    if (!Get.isRegistered<AuthController>()) return;
    final auth = Get.find<AuthController>();
    final id = auth.user.value?.id ?? auth.authRepo.currentUserId;
    if (id == null) return;
    isLoading.value = true;
    try {
      final updated = await repo.fetchProfile(id);
      if (updated != null) {
        auth.user.value = updated;
      }
      preferences.value = await repo.fetchPreferences(id);
    } on Object catch (e) {
      debugPrint('refreshProfile error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPreferences(String userId) async {
    try {
      preferences.value = await repo.fetchPreferences(userId);
    } on Object catch (e) {
      debugPrint('loadPreferences error: $e');
    }
  }

  Future<bool> updateName(String fullName) => updateProfile(fullName: fullName);

  Future<bool> updateProfile({
    String? email,
    String? fullName,
    String? avatarUrl,
    String? phone,
    DateTime? dateOfBirth,
    String? university,
    String? major,
    String? nim,
    List<String>? interests,
  }) async {
    if (!Get.isRegistered<AuthController>()) return false;
    final auth = Get.find<AuthController>();
    final id = auth.user.value?.id ?? auth.authRepo.currentUserId;
    if (id == null) return false;
    isLoading.value = true;
    try {
      final updated = await repo.updateProfile(
        id,
        email: email,
        fullName: fullName,
        avatarUrl: avatarUrl,
        phone: phone,
        dateOfBirth: dateOfBirth,
        university: university,
        major: major,
        nim: nim,
        interests: interests,
      );
      auth.user.value = updated;
      return true;
    } on Object catch (e) {
      debugPrint('UserController.updateProfile error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> uploadAvatar(File file) async {
    if (!Get.isRegistered<AuthController>()) return null;
    final auth = Get.find<AuthController>();
    final id = auth.user.value?.id ?? auth.authRepo.currentUserId;
    if (id == null) return null;
    isLoading.value = true;
    try {
      final url = await repo.uploadAvatar(id, file);
      final current = auth.user.value;
      if (current != null) {
        auth.user.value = current.copyWith(avatarUrl: url);
      }
      return url;
    } on Object catch (e) {
      debugPrint('UserController.uploadAvatar error: $e');
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updatePreferences(UserPreferences next) async {
    isLoading.value = true;
    try {
      preferences.value = await repo.upsertPreferences(next);
      return true;
    } on Object catch (e) {
      debugPrint('UserController.updatePreferences error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
