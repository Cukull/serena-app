import 'package:flutter/gestures.dart';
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
import 'package:serena/core/widgets/app_password_strength.dart';
import 'package:serena/core/widgets/app_pill_field.dart';
import 'package:serena/core/widgets/app_terms_sheet.dart';
import 'package:serena/core/widgets/app_ui.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  AuthController get _auth => Get.find<AuthController>();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final ok = await _auth.register(
      fullName: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
    );
    if (!ok) {
      final err = _auth.errorMessage.value;
      if (err != null && err.isNotEmpty) {
        AppSnackbar.error(
          err,
          title: 'Gagal mendaftar',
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthBrandHeader(
                    compact: true,
                    onBack: () => Get.back<void>(),
                  ),
                  const SizedBox(height: 14),
                  const _StepIndicator(step: 2, total: 4),
                  const SizedBox(height: 14),
                  Text('Buat Akun Baru', style: AppTypography.serif(25)),
                  const SizedBox(height: 4),
                  Text(
                    'Bergabung dengan 12rb+ mahasiswa mengatur jadwal dan '
                    'belajar lebih fokus',
                    style: AppTypography.body.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.webSlate,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppPillField(
                    controller: _name,
                    hint: 'Nama Lengkap',
                    icon: LucideIcons.user,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    validator: (v) =>
                        AppValidators.required(v, 'Nama lengkap wajib diisi'),
                  ),
                  const SizedBox(height: 13),
                  AppPillField(
                    controller: _email,
                    hint: 'Alamat Email',
                    validator: AppValidators.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const SizedBox(height: 13),
                  AppPillField(
                    controller: _password,
                    hint: 'Kata Sandi',
                    icon: LucideIcons.lock,
                    obscure: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: (_) => setState(() {}),
                    validator: AppValidators.password,
                  ),
                  const SizedBox(height: 6),
                  AppStrengthBar(password: _password.text),
                  const SizedBox(height: 13),
                  AppPillField(
                    controller: _confirm,
                    hint: 'Konfirmasi Kata Sandi',
                    icon: LucideIcons.lock,
                    obscure: true,
                    showToggle: false,
                    showValidBadge: matches,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _submit(),
                    validator:
                        AppValidators.confirmPassword(() => _password.text),
                  ),
                  const SizedBox(height: 14),
                  Obx(
                    () => AppFillButton(
                      label: 'Buat Akun',
                      variant: AppFillVariant.emerald,
                      onPressed: _submit,
                      isLoading: _auth.isLoading.value,
                      leading: const Icon(
                        LucideIcons.check,
                        size: 18,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      text: 'Dengan mendaftar, kamu menyetujui ',
                      children: [
                        TextSpan(
                          text: 'Ketentuan Layanan',
                          style: const TextStyle(
                            color: AppColors.heroBlue,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.heroBlue,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => showTermsPrivacySheet(
                                  context,
                                  title: 'Ketentuan Layanan',
                                ),
                        ),
                        const TextSpan(text: ' dan '),
                        TextSpan(
                          text: 'Kebijakan Privasi',
                          style: const TextStyle(
                            color: AppColors.heroBlue,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.heroBlue,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => showTermsPrivacySheet(
                                  context,
                                  title: 'Kebijakan Privasi',
                                ),
                        ),
                        const TextSpan(text: ' kami.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun? ',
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
            ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= total; i++) ...[
          Container(
            width: i == step ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              gradient: i == step ? AppColors.webPrimary : null,
              color: i == step ? null : AppColors.borderSlate,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          if (i < total) const SizedBox(width: 6),
        ],
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'Langkah $step dari $total — Profil Kamu',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.stepSmall.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.slateBlueGray,
            ),
          ),
        ),
      ],
    );
  }
}
