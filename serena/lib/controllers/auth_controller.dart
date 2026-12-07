import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/achievement_controller.dart';
import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/main_controller.dart';
import 'package:serena/controllers/notification_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/controllers/user_controller.dart';
import 'package:serena/core/widgets/app_feedback.dart';
import 'package:serena/models/profile.dart';
import 'package:serena/repositories/auth_repository.dart';
import 'package:serena/repositories/profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Session + onboarding state. Didaftarkan permanent di AppBindings.
/// Mendengarkan `onAuthStateChange` dan jadi satu-satunya sumber
/// kebenaran status login/onboarding untuk AuthMiddleware.
class AuthController extends GetxController {
  AuthController({
    required this.authRepo,
    required this.profileRepo,
  });

  /// Diisi oleh `main()` sebelum runApp, dipakai sebagai status sinkron
  /// pertama agar AuthMiddleware langsung benar saat cold start.
  static bool bootLoggedIn = false;
  static bool bootOnboarded = false;

  final AuthRepository authRepo;
  final ProfileRepository profileRepo;

  final isLoggedIn = false.obs;
  final onboardingDone = false.obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final user = Rxn<Profile>();

  bool _isLoggingIn = false;
  String? _pendingEmail;

  String? get pendingEmail =>
      _pendingEmail ?? GetStorage().read<String>('pending_email');

  StreamSubscription<AuthState>? _sub;

  @override
  void onInit() {
    super.onInit();
    markSession(loggedIn: bootLoggedIn, onboarded: bootOnboarded);
    _sub = authRepo.authStateChanges.listen(
      (state) => unawaited(_onAuthState(state)),
    );
    _restore();
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  void markSession({required bool loggedIn, required bool onboarded}) {
    isLoggedIn.value = loggedIn;
    onboardingDone.value = onboarded;
  }

  Future<void> _restore() async {
    await _applySession(authRepo.currentSession);
  }

  Future<void> _onAuthState(AuthState state) async {
    await _applySession(state.session);
    if (_isLoggingIn) return;

    if (state.event == AuthChangeEvent.passwordRecovery) {
      if (Get.currentRoute != Routes.resetPassword) {
        await Get.offAllNamed<void>(Routes.resetPassword);
      }
      return;
    }

    // Deep link konfirmasi email / OAuth dari luar flow login biasa:
    if (state.event == AuthChangeEvent.signedIn ||
        state.event == AuthChangeEvent.userUpdated) {
      if (state.session != null) {
        final target = onboardingDone.value ? Routes.main : Routes.onboarding;
        if (Get.currentRoute != target &&
            Get.currentRoute != Routes.resetPassword) {
          AppSnackbar.success(
            'Selamat datang di Serena!',
            title: 'Email Terkonfirmasi',
          );
          await Get.offAllNamed<void>(target);
        }
      }
    }
  }

  Future<void> _applySession(Session? session) async {
    if (session == null) {
      markSession(loggedIn: false, onboarded: false);
      user.value = null;
      return;
    }
    isLoggedIn.value = true;
    final store = GetStorage();
    final localOnboarded =
        store.read<bool>('onboarding_completed_${session.user.id}') ?? false;
    onboardingDone.value = localOnboarded;

    // Bersihkan sisa penyimpanan sandi plaintext jika ada dari versi lama.
    if (store.hasData('pending_password')) {
      await store.remove('pending_password');
    }

    try {
      final profile = await profileRepo
          .fetchProfile(session.user.id)
          .timeout(const Duration(seconds: 4));
      if (profile != null) {
        user.value = profile;
        onboardingDone.value = profile.onboardingCompleted || localOnboarded;
        await store.write(
          'onboarding_completed_${session.user.id}',
          onboardingDone.value,
        );
      } else {
        user.value ??= Profile(
          id: session.user.id,
          email: session.user.email,
          fullName: session.user.userMetadata?['full_name'] as String?,
          onboardingCompleted: localOnboarded,
        );
      }
    } on Object catch (e) {
      debugPrint('PROFILE_FETCH_FAIL: $e');
      user.value ??= Profile(
        id: session.user.id,
        email: session.user.email,
        fullName: session.user.userMetadata?['full_name'] as String?,
        onboardingCompleted: localOnboarded,
      );
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;
    _pendingEmail = email.trim();
    final store = GetStorage();
    await store.write('pending_email', _pendingEmail);
    await store.remove('pending_password');
    try {
      await authRepo
          .signUp(
            email: _pendingEmail!,
            password: password,
            fullName: fullName,
          )
          .timeout(const Duration(seconds: 6));
      await Get.toNamed<void>(Routes.verify);
      return true;
    } on AuthError catch (e) {
      errorMessage.value = e.message;
      return false;
    } on TimeoutException {
      errorMessage.value = 'Waktu pendaftaran habis. Periksa jaringan Anda.';
      return false;
    } on Object {
      errorMessage.value = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;
    _isLoggingIn = true;
    try {
      await authRepo
          .signIn(email: email, password: password)
          .timeout(const Duration(seconds: 5));
      final id = authRepo.currentUserId;
      if (id == null) return;
      await _applySession(authRepo.currentSession);

      final target = onboardingDone.value ? Routes.main : Routes.onboarding;
      await Get.offAllNamed<void>(target);
    } on AuthError catch (e) {
      errorMessage.value = e.message;
    } on TimeoutException {
      errorMessage.value = 'Koneksi ke server timeout. Periksa internet Anda.';
    } on Object {
      errorMessage.value = 'Terjadi kesalahan. Coba lagi.';
    } finally {
      _isLoggingIn = false;
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogle() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      await authRepo.signInWithGoogle().timeout(const Duration(seconds: 8));
    } on AuthError catch (e) {
      errorMessage.value = e.message;
    } on TimeoutException {
      errorMessage.value = 'Koneksi login Google timeout. Coba lagi.';
    } on Object {
      errorMessage.value =
          'Login dengan Google gagal atau belum dikonfigurasi di server.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> verifyOtp({
    required String email,
    required String token,
    required OtpType type,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;
    _isLoggingIn = true;
    try {
      await authRepo
          .verifyOtp(email: email.trim(), token: token.trim(), type: type)
          .timeout(const Duration(seconds: 6));
      await _applySession(authRepo.currentSession);
      await GetStorage().remove('pending_email');
      return true;
    } on AuthError catch (e) {
      errorMessage.value = e.message;
      return false;
    } on TimeoutException {
      errorMessage.value = 'Verifikasi kode timeout. Coba lagi.';
      return false;
    } on Object {
      errorMessage.value =
          'Kode verifikasi tidak valid atau gagal diverifikasi.';
      return false;
    } finally {
      _isLoggingIn = false;
      isLoading.value = false;
    }
  }

  Future<bool> resendVerificationEmail(String email) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      await authRepo
          .resendVerificationEmail(email.trim())
          .timeout(const Duration(seconds: 6));
      return true;
    } on AuthError catch (e) {
      errorMessage.value = e.message;
      return false;
    } on TimeoutException {
      errorMessage.value = 'Waktu permintaan habis. Coba lagi.';
      return false;
    } on Object {
      errorMessage.value = 'Gagal mengirim ulang kode verifikasi.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      await authRepo
          .resetPassword(email.trim())
          .timeout(const Duration(seconds: 6));
      return true;
    } on AuthError catch (e) {
      errorMessage.value = e.message;
      return false;
    } on TimeoutException {
      errorMessage.value = 'Waktu permintaan habis. Coba lagi.';
      return false;
    } on Object {
      errorMessage.value = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updatePassword(String newPassword) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      await authRepo
          .updatePassword(newPassword)
          .timeout(const Duration(seconds: 6));
      return true;
    } on AuthError catch (e) {
      errorMessage.value = e.message;
      return false;
    } on TimeoutException {
      errorMessage.value = 'Waktu permintaan habis. Coba lagi.';
      return false;
    } on Object {
      errorMessage.value = 'Gagal memperbarui kata sandi.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Dipanggil user dari /verify setelah klik link di email.
  Future<bool> confirmEmailVerified() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      if (authRepo.currentSession != null) {
        try {
          await authRepo.refreshSession().timeout(const Duration(seconds: 4));
        } on Object catch (e) {
          debugPrint('refreshSession error: $e');
        }
      }

      final id = authRepo.currentUserId;
      if (id != null) {
        await _applySession(authRepo.currentSession);
        await GetStorage().remove('pending_email');
        return true;
      }

      errorMessage.value = 'Email belum terkonfirmasi. Masukkan kode 6 digit '
          'dari email atau klik link verifikasi lalu coba lagi.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> completeOnboarding({
    required String goal,
    String? university,
    String? major,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    final id = authRepo.currentUserId ?? 'guest';
    final trimmedGoal = goal.trim();
    final trimmedUniv = university?.trim();
    final trimmedMajor = major?.trim();
    final store = GetStorage();
    await store.write('onboarding_completed_$id', true);
    await store.write('onboarding_completed', true);
    if (trimmedGoal.isNotEmpty) {
      await store.write('user_goal_$id', trimmedGoal);
      await store.write('user_goal', trimmedGoal);
    }
    onboardingDone.value = true;
    if (user.value != null) {
      user.value = user.value!.copyWith(
        onboardingCompleted: true,
        university: (trimmedUniv != null && trimmedUniv.isNotEmpty)
            ? trimmedUniv
            : user.value!.university,
        major: (trimmedMajor != null && trimmedMajor.isNotEmpty)
            ? trimmedMajor
            : user.value!.major,
      );
    }

    if (id != 'guest') {
      unawaited(
        _syncOnboardingRemote(
          id: id,
          goal: trimmedGoal,
          university: trimmedUniv,
          major: trimmedMajor,
        ),
      );
    }

    isLoading.value = false;
    await Get.offAllNamed<void>(Routes.main);
  }

  Future<void> _syncOnboardingRemote({
    required String id,
    required String goal,
    String? university,
    String? major,
  }) async {
    try {
      if (goal.isNotEmpty) {
        await profileRepo
            .insertGoal(id, goal)
            .timeout(const Duration(seconds: 4));
      }
      if ((university != null && university.isNotEmpty) ||
          (major != null && major.isNotEmpty)) {
        await profileRepo
            .updateProfile(
              id,
              university: (university != null && university.isNotEmpty)
                  ? university
                  : null,
              major: (major != null && major.isNotEmpty) ? major : null,
            )
            .timeout(const Duration(seconds: 4));
      }
      await profileRepo
          .setOnboardingCompleted(id)
          .timeout(const Duration(seconds: 4));
    } on Object catch (e) {
      debugPrint('ONBOARDING_REMOTE_SYNC_FAIL (saved locally): $e');
    }
  }

  Future<void> logout() async {
    await authRepo.signOut();
    bootLoggedIn = false;
    bootOnboarded = false;
    _pendingEmail = null;
    markSession(loggedIn: false, onboarded: false);
    user.value = null;

    if (Get.isRegistered<TaskController>()) {
      Get.find<TaskController>().clear();
    }
    if (Get.isRegistered<FocusController>()) {
      Get.find<FocusController>().clear();
    }
    if (Get.isRegistered<UserController>()) {
      Get.find<UserController>().clear();
    }
    if (Get.isRegistered<NotificationController>()) {
      Get.find<NotificationController>().clear();
    }
    if (Get.isRegistered<AchievementController>()) {
      Get.find<AchievementController>().clear();
    }
    if (Get.isRegistered<MainController>()) {
      MainController.to.switchTab(0);
    }

    await Get.offAllNamed<void>(Routes.login);
  }
}
