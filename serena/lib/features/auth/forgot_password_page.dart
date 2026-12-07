import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/validators/validators.dart';
import 'package:serena/core/widgets/app_auth_brand.dart';
import 'package:serena/core/widgets/app_fill_button.dart';
import 'package:serena/core/widgets/app_otp_boxes.dart';
import 'package:serena/core/widgets/app_pill_field.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  int _step = 1; // 1 = input email, 2 = verifikasi kode OTP / recovery
  String _otp = '';
  int _secondsLeft = 48;
  Timer? _countdown;

  AuthController get _auth => Get.find<AuthController>();

  @override
  void dispose() {
    _countdown?.cancel();
    _email.dispose();
    super.dispose();
  }

  void _startTimer() {
    _countdown?.cancel();
    setState(() => _secondsLeft = 48);
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _sendReset() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final ok = await _auth.forgotPassword(_email.text.trim());
    if (ok && mounted) {
      setState(() => _step = 2);
      _startTimer();
      AppSnackbar.success(
        'Kode & link pemulihan sudah dikirim ke ${_email.text.trim()}.',
        title: 'Terkirim',
        context: context,
      );
    } else {
      final err = _auth.errorMessage.value;
      if (err != null && err.isNotEmpty) {
        AppSnackbar.error(
          err,
          title: 'Gagal mengirim',
          context: mounted ? context : null,
        );
      }
    }
  }

  Future<void> _verifyRecoveryOtp() async {
    if (_otp.length < 6) {
      AppSnackbar.warning(
        'Masukkan 6 digit kode pemulihan.',
        title: 'Kode belum lengkap',
        context: context,
      );
      return;
    }
    final ok = await _auth.verifyOtp(
      email: _email.text.trim(),
      token: _otp,
      type: OtpType.recovery,
    );
    if (ok) {
      await Get.toNamed<void>(Routes.resetPassword);
    } else {
      final err = _auth.errorMessage.value;
      if (err != null && err.isNotEmpty) {
        AppSnackbar.error(
          err,
          title: 'Verifikasi gagal',
          context: mounted ? context : null,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SerenaBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
            child: _step == 1 ? _buildStepEmail() : _buildStepOtp(),
          ),
        ),
      ),
    );
  }

  Widget _buildStepEmail() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthBrandHeader(onBack: () => Get.back<void>()),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.heroBlue12,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.heroBlue22),
              ),
              child: Text(
                'PULIHKAN AKUN KAMU',
                style: AppTypography.badgeLabel.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                  color: AppColors.heroBlue,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text('Lupa Kata Sandi?', style: AppTypography.serif(26)),
          const SizedBox(height: 6),
          Text(
            'Masukkan email terdaftarmu di bawah ini, dan kami akan '
            'mengirimkan kode & link untuk mengatur ulang kata sandi.',
            style: AppTypography.body.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.webSlate,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
            decoration: BoxDecoration(
              color: AppColors.white95,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: AppColors.webFieldBorder,
                width: 1.5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowSlate04,
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ALAMAT EMAIL',
                  style: AppTypography.sectionLabel.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    color: AppColors.slateBlueGray,
                  ),
                ),
                const SizedBox(height: 10),
                AppPillField(
                  controller: _email,
                  hint: 'nama@email.com',
                  icon: null,
                  fillColor: AppColors.slate50,
                  borderColor: AppColors.borderSlate,
                  suffix: const Icon(
                    LucideIcons.mail,
                    size: 19,
                    color: AppColors.slate400,
                  ),
                  validator: AppValidators.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  onSubmitted: (_) => _sendReset(),
                ),
                const SizedBox(height: 14),
                Obx(
                  () => AppFillButton(
                    label: 'Dapatkan Kode Verifikasi',
                    onPressed: _sendReset,
                    isLoading: _auth.isLoading.value,
                    trailing: const Icon(
                      LucideIcons.arrowRight,
                      size: 18,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Ingat kata sandi Anda? ',
                style: AppTypography.body.copyWith(
                  fontSize: 13,
                  color: AppColors.webSlate,
                ),
              ),
              GestureDetector(
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Get.back<void>();
                  } else {
                    Get.offNamed<void>(Routes.login);
                  }
                },
                child: Text(
                  'Masuk',
                  style: AppTypography.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.heroBlue,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.heroBlue,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepOtp() {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    final email = _email.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthBrandHeader(onBack: () => setState(() => _step = 1)),
        const SizedBox(height: 20),
        Center(
          child: Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const RadialGradient(
                colors: [AppColors.sky100, AppColors.sky100Transparent],
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.rgbaSky200Alpha80,
                width: 1.5,
              ),
            ),
            child: Container(
              width: 50,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.link12,
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                LucideIcons.mail,
                size: 20,
                color: AppColors.deepBlue,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Atur Ulang Kata Sandi',
          textAlign: TextAlign.center,
          style: AppTypography.serif(25),
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            text: 'Kami telah mengirimkan 6 digit kode ke ',
            children: [
              TextSpan(
                text: email,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.webLink,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            fontSize: 13.5,
            color: AppColors.webSlate,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 22),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.rgbaSlateBorder90,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowSlate04,
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Column(
            children: [
              Text(
                'MASUKKAN KODE VERIFIKASI',
                textAlign: TextAlign.center,
                style: AppTypography.sectionLabel.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  color: AppColors.slateBlueGray,
                ),
              ),
              const SizedBox(height: 14),
              AppOtpBoxes(
                onChanged: (v) => setState(() => _otp = v),
                onCompleted: (_) => _verifyRecoveryOtp(),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _secondsLeft == 0
                        ? () async {
                            final ok = await _auth.forgotPassword(email);
                            if (ok) _startTimer();
                          }
                        : null,
                    child: Opacity(
                      opacity: _secondsLeft == 0 ? 1 : 0.55,
                      child: Text(
                        'Kirim Ulang Kode',
                        style: AppTypography.body.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.heroBlue,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.heroBlue,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.rgbaHeroBlue12,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.rgbaHeroBlue25,
                      ),
                    ),
                    child: Text(
                      '$m:$s',
                      style: AppTypography.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.heroBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Obx(
          () => AppFillButton(
            label: 'Verifikasi & Lanjutkan',
            onPressed: _auth.isLoading.value ? null : _verifyRecoveryOtp,
            isLoading: _auth.isLoading.value,
            trailing: const Icon(
              LucideIcons.arrowRight,
              size: 18,
              color: AppColors.white,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Tidak menerima kode? Periksa folder spam atau hubungi bantuan.',
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(
            fontSize: 12,
            color: AppColors.webSlate,
          ),
        ),
      ],
    );
  }
}
