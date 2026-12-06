import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/core/widgets/app_feedback.dart';

class LoginController extends GetxController {
  final emailC = TextEditingController();
  final passC = TextEditingController();

  final isLoading = false.obs;

  /// Validasi baru aktif setelah user pertama kali menekan Sign In.
  final autoValidate = false.obs;

  AuthController get auth => Get.find<AuthController>();

  String? validateEmail(String v) =>
      GetUtils.isEmail(v.trim()) ? null : 'Email tidak valid';

  String? validatePassword(String v) =>
      v.length >= 6 ? null : 'Minimal 6 karakter';

  Future<void> submit([GlobalKey<FormState>? formKey]) async {
    if (isLoading.value) return;

    autoValidate.value = true;
    if (formKey != null && !(formKey.currentState?.validate() ?? false)) return;

    FocusManager.instance.primaryFocus?.unfocus();
    isLoading.value = true;
    try {
      await auth.login(email: emailC.text.trim(), password: passC.text);
      final err = auth.errorMessage.value;
      if (err != null && err.isNotEmpty) {
        AppSnackbar.error(err, title: 'Login gagal');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogle() async {
    AppSnackbar.info(
      'Login dengan Google belum diaktifkan.',
      title: 'Belum tersedia',
    );
  }

  void goToSignUp() => Get.toNamed<void>(Routes.register);

  void goToForgotPassword() => Get.toNamed<void>(Routes.forgotPassword);

  @override
  void onClose() {
    emailC.dispose();
    passC.dispose();
    super.onClose();
  }
}
