import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/app/app_assets.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';

/// Header brand layar auth: logo + wordmark, dengan tombol kembali & tagline
/// opsional.
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    super.key,
    this.onBack,
    this.onTap,
    this.showTagline = false,
    this.compact = false,
  });

  final VoidCallback? onBack;
  final VoidCallback? onTap;
  final bool showTagline;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final boxSize = compact ? 38.0 : 44.0;
    final boxRadius = compact ? 14.0 : 16.0;
    final boxPadding = compact ? 7.0 : 8.0;
    final wordmarkHeight = compact ? 20.0 : 22.0;

    final brand = GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: boxSize,
                height: boxSize,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.cyan22, AppColors.violet22],
                  ),
                  borderRadius: BorderRadius.circular(boxRadius),
                  border: Border.all(color: AppColors.cyan38),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.cyan20,
                      blurRadius: 20,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(boxPadding),
                  child: Image.asset(AppAssets.logo),
                ),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .moveY(
                    begin: 0,
                    end: -3,
                    duration: 1750.ms,
                    curve: Curves.easeInOut,
                  ),
              const SizedBox(width: 12),
              Image.asset(AppAssets.wordmark, height: wordmarkHeight),
            ],
          ),
          if (showTagline) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.rgbaCyan12,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.rgbaCyan25,
                ),
              ),
              child: Text(
                'BALANCE YOUR MIND, STUDY & LIFE',
                style: AppTypography.badgeLabel.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  color: AppColors.webSlate,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (onBack == null) {
      return Center(child: brand);
    }

    return Row(
      children: [
        _CircleButton(icon: LucideIcons.chevronLeft, onTap: onBack!),
        Expanded(child: Center(child: brand)),
        const SizedBox(width: 36),
      ],
    );
  }
}

/// Badge pil kecil biru untuk layar pemulihan & atur ulang kata sandi.
class AuthPillBadge extends StatelessWidget {
  const AuthPillBadge({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.heroBlue12,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.heroBlue22),
        ),
        child: Text(
          label,
          style: AppTypography.badgeLabel.copyWith(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.2,
            color: AppColors.heroBlue,
          ),
        ),
      ),
    );
  }
}

/// Kartu sukses verifikasi / pemulihan kata sandi sesuai `.success-card-stage`
/// dan `.success-check-circle` di `serena-web`.
class AuthSuccessView extends StatelessWidget {
  const AuthSuccessView({
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 76,
            height: 76,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.emeraldLight, AppColors.emerald],
              ),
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
          )
              .animate()
              .scale(
                begin: const Offset(0.6, 0.6),
                end: const Offset(1, 1),
                duration: 420.ms,
                curve: Curves.easeOutBack,
              )
              .fadeIn(duration: 280.ms),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTypography.serif(25),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: AppColors.webSlate,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: AppColors.rgbaSlateBorder90,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.rgbaSlate05,
                blurRadius: 30,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              SvgPicture.asset(AppAssets.studyDesk, height: 110),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.emerald50,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.emerald200),
                ),
                child: Text(
                  '✨ Perjalanan produktifmu dimulai',
                  style: AppTypography.caption.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.emeraldDark,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  _SlatePill(label: '● Terverifikasi'),
                  _SlatePill(label: '● Aman'),
                  _SlatePill(label: '● Siap Digunakan'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SlatePill extends StatelessWidget {
  const _SlatePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.slate100,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppColors.slate600,
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Material(
        color: AppColors.white80,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.webFieldBorder),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Icon(icon, size: 20, color: AppColors.slate800),
        ),
      ),
    );
  }
}
