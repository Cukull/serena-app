import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/app/app_assets.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/validators/validators.dart';
import 'package:serena/core/widgets/app_auth_brand.dart';
import 'package:serena/core/widgets/app_fill_button.dart';
import 'package:serena/core/widgets/app_password_strength.dart';
import 'package:serena/core/widgets/app_pill_field.dart';
import 'package:serena/core/widgets/app_ui.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _done = false;

  AuthController get _auth => Get.find<AuthController>();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final ok = await _auth.updatePassword(_password.text);
    if (ok && mounted) {
      setState(() => _done = true);
    } else {
      final err = _auth.errorMessage.value;
      if (err != null && err.isNotEmpty) {
        AppSnackbar.error(
          err,
          title: 'Gagal memperbarui sandi',
          context: mounted ? context : null,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final matches =
        _confirm.text.isNotEmpty && _confirm.text == _password.text;

    return Scaffold(
      body: SerenaBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
            child: _done
                ? _buildSuccess()
                : Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthBrandHeader(onBack: () => Get.back<void>()),
                        const SizedBox(height: 22),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.heroBlue12,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.heroBlue22,
                              ),
                            ),
                            child: Text(
                              'ATUR KATA SANDI BARU',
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
                        Text(
                          'Buat Kata Sandi Baru',
                          style: AppTypography.serif(25),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Gunakan minimal 8 karakter dengan kombinasi huruf, '
                          'angka, dan simbol agar akunmu tetap aman.',
                          style: AppTypography.body.copyWith(
                            fontSize: 13.5,
                            color: AppColors.webSlate,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: AppColors.rgbaSlateBorder90,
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
                              AppPillField(
                                controller: _password,
                                hint: 'Kata Sandi Baru',
                                icon: LucideIcons.lock,
                                obscure: true,
                                textInputAction: TextInputAction.next,
                                onChanged: (_) => setState(() {}),
                                validator: AppValidators.password,
                              ),
                              const SizedBox(height: 6),
                              AppStrengthBar(password: _password.text),
                              const SizedBox(height: 14),
                              AppPillField(
                                controller: _confirm,
                                hint: 'Konfirmasi Kata Sandi Baru',
                                icon: LucideIcons.lock,
                                obscure: true,
                                showToggle: false,
                                showValidBadge: matches,
                                textInputAction: TextInputAction.done,
                                onChanged: (_) => setState(() {}),
                                onSubmitted: (_) => _submit(),
                                validator: AppValidators.confirmPassword(
                                  () => _password.text,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Obx(
                                () => AppFillButton(
                                  label: 'Simpan Kata Sandi',
                                  variant: AppFillVariant.emerald,
                                  onPressed:
                                      _auth.isLoading.value ? null : _submit,
                                  isLoading: _auth.isLoading.value,
                                  leading: const Icon(
                                    LucideIcons.check,
                                    size: 18,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccess() {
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
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Pemulihan Kata Sandi Berhasil',
          textAlign: TextAlign.center,
          style: AppTypography.serif(25),
        ),
        const SizedBox(height: 8),
        Text(
          'Kode verifikasi telah dikonfirmasi dan akun Anda siap digunakan '
          'kembali.',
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
                  _ResetStatusPill('● Terverifikasi'),
                  _ResetStatusPill('● Aman'),
                  _ResetStatusPill('● Siap Digunakan'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppFillButton(
          label: 'Kembali ke Masuk',
          variant: AppFillVariant.emerald,
          onPressed: () => Get.offAllNamed<void>(Routes.login),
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

class _ResetStatusPill extends StatelessWidget {
  const _ResetStatusPill(this.label);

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
