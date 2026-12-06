import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/app/app_assets.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_auth_brand.dart';
import 'package:serena/core/widgets/app_fill_button.dart';
import 'package:serena/core/widgets/app_otp_boxes.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VerifyPage extends StatefulWidget {
  const VerifyPage({super.key});

  @override
  State<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends State<VerifyPage> {
  static const int _initialSeconds = 48;

  String _otp = '';
  bool _verified = false;
  int _secondsLeft = _initialSeconds;
  Timer? _countdown;

  AuthController get _auth => Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _countdown?.cancel();
    setState(() => _secondsLeft = _initialSeconds);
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

  String get _formattedTimer {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _verifyCode() async {
    final email = _auth.pendingEmail;
    if (email == null || email.isEmpty) {
      AppSnackbar.error(
        'Silakan daftar atau masuk ulang.',
        title: 'Email tidak ditemukan',
        context: context,
      );
      return;
    }
    if (_otp.length < 6) {
      AppSnackbar.warning(
        'Masukkan 6 digit kode verifikasi.',
        title: 'Kode belum lengkap',
        context: context,
      );
      return;
    }
    final ok = await _auth.verifyOtp(
      email: email,
      token: _otp,
      type: OtpType.signup,
    );
    if (ok && mounted) {
      setState(() => _verified = true);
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

  Future<void> _confirmViaLink() async {
    final ok = await _auth.confirmEmailVerified();
    if (ok && mounted) {
      setState(() => _verified = true);
    } else {
      final err = _auth.errorMessage.value;
      if (err != null && err.isNotEmpty) {
        AppSnackbar.warning(
          err,
          title: 'Belum terverifikasi',
          context: mounted ? context : null,
        );
      }
    }
  }

  Future<void> _resend() async {
    final email = _auth.pendingEmail;
    if (email == null || email.isEmpty) {
      AppSnackbar.error(
        'Silakan daftar ulang.',
        title: 'Email tidak ditemukan',
        context: context,
      );
      return;
    }
    final ok = await _auth.resendVerificationEmail(email);
    if (ok) {
      _startTimer();
      AppSnackbar.success(
        'Kode verifikasi baru dikirim ke $email.',
        title: 'Terkirim',
        context: mounted ? context : null,
      );
    } else {
      final err = _auth.errorMessage.value;
      if (err != null && err.isNotEmpty) {
        AppSnackbar.error(
          err,
          title: 'Gagal mengirim ulang',
          context: mounted ? context : null,
        );
      }
    }
  }

  void _continueOnboarding() {
    final target =
        _auth.onboardingDone.value ? Routes.main : Routes.onboarding;
    Get.offAllNamed<void>(target);
  }

  @override
  Widget build(BuildContext context) {
    final email = _auth.pendingEmail ?? 'emailmu';

    return Scaffold(
      body: SerenaBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
            child: _verified
                ? _buildSuccessStep()
                : _buildOtpStep(email),
          ),
        ),
      ),
    );
  }

  Widget _buildOtpStep(String email) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthBrandHeader(
          onBack: () => Get.offNamed<void>(Routes.login),
        ),
        const SizedBox(height: 22),
        Center(
          child: Container(
            width: 88,
            height: 88,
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
              width: 52,
              height: 40,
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
                size: 22,
                color: AppColors.deepBlue,
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(
                begin: 0,
                end: -5,
                duration: 1800.ms,
                curve: Curves.easeInOut,
              ),
        ),
        const SizedBox(height: 20),
        Text(
          'Verifikasi Akun Kamu',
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
            fontWeight: FontWeight.w500,
            color: AppColors.webSlate,
            height: 1.55,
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
                onCompleted: (_) => _verifyCode(),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: _secondsLeft == 0 && !_auth.isLoading.value
                          ? _resend
                          : null,
                      child: Opacity(
                        opacity: _secondsLeft == 0 ? 1 : 0.55,
                        child: Text(
                          'Kirim Ulang Kode',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                  ),
                  const SizedBox(width: 8),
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
                      _formattedTimer,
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
            onPressed: _auth.isLoading.value ? null : _verifyCode,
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
        const SizedBox(height: 6),
        Center(
          child: TextButton(
            onPressed: _auth.isLoading.value ? null : _confirmViaLink,
            child: Text(
              'Saya sudah klik link di email',
              style: AppTypography.body.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.heroBlue,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthBrandHeader(),
        const SizedBox(height: 22),
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              gradient: AppColors.emeraldGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.rgbaEmerald35,
                  offset: Offset(0, 14),
                  blurRadius: 30,
                ),
              ],
            ),
            child: const Icon(
              LucideIcons.check,
              color: AppColors.white,
              size: 38,
            ),
          ).animate().scale(
                begin: const Offset(0.5, 0.5),
                end: const Offset(1, 1),
                duration: 360.ms,
                curve: Curves.easeOutBack,
              ),
        ),
        const SizedBox(height: 18),
        Text(
          'Verifikasi Berhasil',
          textAlign: TextAlign.center,
          style: AppTypography.serif(26),
        ),
        const SizedBox(height: 8),
        Text(
          'Selamat datang di Serena. Mulai atur jadwal kuliah, pantau tugas, '
          'dan raih fokus belajarmu sekarang.',
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            fontSize: 13.5,
            color: AppColors.webSlate,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(28),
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            children: [
              SvgPicture.asset(AppAssets.studyDesk, height: 110),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.emerald50,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.emerald200),
                ),
                child: Text(
                  '✨ Perjalanan produktifmu dimulai',
                  style: AppTypography.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.emeraldDark,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _StatusPill(label: '● Terverifikasi'),
                  _StatusPill(label: '● Aman'),
                  _StatusPill(label: '● Siap Digunakan'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppFillButton(
          label: 'Lanjutkan',
          variant: AppFillVariant.emerald,
          onPressed: _continueOnboarding,
          trailing: const Icon(
            LucideIcons.arrowRight,
            size: 18,
            color: AppColors.white,
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.slate100,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: AppColors.slate600,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
      ),
    );
  }
}
