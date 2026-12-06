// ignore_for_file: public_member_api_docs
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/core/theme/app_colors.dart';

/// Hero banner fokus utama (dipakai di HomePage dan FocusPage).
class SerenaFocusHeroBanner extends StatelessWidget {
  const SerenaFocusHeroBanner({
    super.key,
    required this.statusLabel,
    required this.timerDigits,
    required this.ctaLabel,
    required this.isRunning,
    required this.isPaused,
    required this.onCtaTap,
    this.onIconTap,
  });

  final String statusLabel;
  final String timerDigits;
  final String ctaLabel;
  final bool isRunning;
  final bool isPaused;
  final VoidCallback onCtaTap;
  final VoidCallback? onIconTap;

  static const _borderRadius = BorderRadius.only(
    topLeft: Radius.circular(44),
    topRight: Radius.circular(18),
    bottomRight: Radius.circular(44),
    bottomLeft: Radius.circular(18),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 200),
      decoration: const BoxDecoration(
        borderRadius: _borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.violet500, AppColors.heroBlue, AppColors.heroTeal],
          stops: [0.0, 0.52, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.rgbaHeroBlue35,
            offset: Offset(0, 16),
            blurRadius: 32,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _borderRadius,
        child: Stack(
          children: [
            Positioned(
              top: -40,
              right: -30,
              child: IgnorePointer(
                child: Container(
                  width: 180,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.white.withValues(alpha: 0.45),
                        AppColors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 26,
              height: 21,
              child: IgnorePointer(
                child: ColoredBox(
                  color: AppColors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 26,
              child: IgnorePointer(
                child: ColoredBox(
                  color: AppColors.white.withValues(alpha: 0.16),
                ),
              ),
            ),
            Positioned(
              right: 18,
              top: 28,
              child: IgnorePointer(
                child: _AnimatedHourglass(
                  isRunning: isRunning,
                  isPaused: isPaused,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 156),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 88),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _StatusRow(
                            statusLabel: statusLabel,
                            isPaused: isPaused,
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              timerDigits,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 46,
                                fontWeight: FontWeight.w800,
                                color: AppColors.white,
                                letterSpacing: -1,
                                height: 1.1,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _HeroCtaPill(
                      ctaLabel: ctaLabel,
                      isRunning: isRunning,
                      onCtaTap: onCtaTap,
                      onIconTap: onIconTap,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.statusLabel,
    required this.isPaused,
  });

  final String statusLabel;
  final bool isPaused;

  @override
  Widget build(BuildContext context) {
    final dotColor =
        isPaused ? AppColors.warning : AppColors.mintGlow;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 16,
          height: 16,
          child: Center(
            child: Container(
              width: isPaused ? 8 : 16,
              height: isPaused ? 8 : 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isPaused
                    ? dotColor
                    : AppColors.rgbaMintGlow32,
              ),
              child: isPaused
                  ? null
                  : Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dotColor,
                        ),
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            statusLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroCtaPill extends StatelessWidget {
  const _HeroCtaPill({
    required this.ctaLabel,
    required this.isRunning,
    required this.onCtaTap,
    this.onIconTap,
  });

  final String ctaLabel;
  final bool isRunning;
  final VoidCallback onCtaTap;
  final VoidCallback? onIconTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCtaTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 210, maxWidth: 236),
        child: Container(
          height: 52,
          padding: const EdgeInsets.fromLTRB(6, 0, 14, 0),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [
              BoxShadow(
                color: AppColors.rgbaNavy35,
                offset: Offset(0, 8),
                blurRadius: 18,
                spreadRadius: -6,
              ),
            ],
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: onIconTap ?? onCtaTap,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.violet500, AppColors.sky400],
                    ),
                  ),
                  child: Icon(
                    isRunning ? LucideIcons.pause : LucideIcons.play,
                    size: 18,
                    color: AppColors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ctaLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.tealDeep,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppColors.tealMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedHourglass extends StatefulWidget {
  const _AnimatedHourglass({
    required this.isRunning,
    required this.isPaused,
  });

  final bool isRunning;
  final bool isPaused;

  @override
  State<_AnimatedHourglass> createState() => _AnimatedHourglassState();
}

class _AnimatedHourglassState extends State<_AnimatedHourglass>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycleCtrl;

  @override
  void initState() {
    super.initState();
    _cycleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
      value: 0.14,
    );
    if (widget.isRunning) {
      _cycleCtrl.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedHourglass oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRunning && !_cycleCtrl.isAnimating) {
      _cycleCtrl.repeat();
    } else if (!widget.isRunning && _cycleCtrl.isAnimating) {
      _cycleCtrl.stop();
    }
  }

  @override
  void dispose() {
    _cycleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _cycleCtrl,
      builder: (context, _) {
        final t = _cycleCtrl.value;
        double angle;
        double sandLevel;
        var isFlipping = false;

        if (t < 0.42) {
          angle = 0.0;
          sandLevel = t / 0.42;
        } else if (t < 0.50) {
          isFlipping = true;
          sandLevel = 1.0;
          final p = (t - 0.42) / 0.08;
          angle = Curves.easeInOutBack.transform(p) * math.pi;
        } else if (t < 0.92) {
          angle = math.pi;
          sandLevel = (t - 0.50) / 0.42;
        } else {
          isFlipping = true;
          sandLevel = 1.0;
          final p = (t - 0.92) / 0.08;
          angle = math.pi + Curves.easeInOutBack.transform(p) * math.pi;
        }

        return SizedBox(
          width: 76,
          height: 114,
          child: CustomPaint(
            painter: _HourglassPainter(
              angle: angle,
              sandLevel: sandLevel,
              isFlipping: isFlipping || widget.isPaused,
              streamPhase: t * 48,
            ),
          ),
        );
      },
    );
  }
}

class _HourglassPainter extends CustomPainter {
  const _HourglassPainter({
    required this.angle,
    required this.sandLevel,
    required this.isFlipping,
    required this.streamPhase,
  });

  final double angle;
  final double sandLevel;
  final bool isFlipping;
  final double streamPhase;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(angle);
    canvas.translate(-cx, -cy);

    final capsuleRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: 48, height: 96),
      const Radius.circular(24),
    );

    canvas.drawRRect(
      capsuleRect,
      Paint()
        ..color = AppColors.white.withValues(alpha: 0.18)
        ..style = PaintingStyle.fill,
    );

    canvas.drawRRect(
      capsuleRect,
      Paint()
        ..color = AppColors.white.withValues(alpha: 0.95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    final shinePath = Path()
      ..moveTo(cx - 16, cy - 32)
      ..quadraticBezierTo(cx - 20, cy, cx - 16, cy + 32);
    canvas.drawPath(
      shinePath,
      Paint()
        ..color = AppColors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    final sandShader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.lavenderSoft, AppColors.mintBright],
    ).createShader(Rect.fromLTWH(cx - 20, cy - 38, 40, 76));

    final sandPaint = Paint()
      ..shader = sandShader
      ..style = PaintingStyle.fill;

    final topRemaining = (1.0 - sandLevel).clamp(0.0, 1.0);
    if (topRemaining > 0.04) {
      final topSandPath = Path();
      final sandTopY = cy - 4 - 30 * topRemaining;
      const waistWidth = 6.0;
      final topWidth = 10.0 + 22.0 * topRemaining;

      topSandPath
        ..moveTo(cx - topWidth / 2, sandTopY)
        ..lineTo(cx + topWidth / 2, sandTopY)
        ..quadraticBezierTo(
          cx + waistWidth / 2 + 2,
          cy - 4,
          cx + waistWidth / 2,
          cy - 2,
        )
        ..lineTo(cx - waistWidth / 2, cy - 2)
        ..quadraticBezierTo(
          cx - waistWidth / 2 - 2,
          cy - 4,
          cx - topWidth / 2,
          sandTopY,
        )
        ..close();
      canvas.drawPath(topSandPath, sandPaint);
    }

    final botFill = sandLevel.clamp(0.0, 1.0);
    if (botFill > 0.04) {
      final botSandPath = Path();
      final botSandH = 30.0 * botFill;
      final botBaseY = cy + 34;
      final botSurfaceY = botBaseY - botSandH;
      const baseWidth = 32.0;
      final surfaceWidth = 10.0 + 22.0 * botFill;

      botSandPath
        ..moveTo(cx - surfaceWidth / 2, botSurfaceY)
        ..lineTo(cx + surfaceWidth / 2, botSurfaceY)
        ..quadraticBezierTo(
          cx + baseWidth / 2,
          botBaseY - 4,
          cx + baseWidth / 2 - 4,
          botBaseY,
        )
        ..lineTo(cx - baseWidth / 2 + 4, botBaseY)
        ..quadraticBezierTo(
          cx - baseWidth / 2,
          botBaseY - 4,
          cx - surfaceWidth / 2,
          botSurfaceY,
        )
        ..close();
      canvas.drawPath(botSandPath, sandPaint);
    }

    canvas.restore();

    if (!isFlipping && sandLevel < 0.96) {
      final streamPaint = Paint()
        ..color = AppColors.mintBright.withValues(alpha: 0.92)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;

      final streamTop = cy - 2;
      final streamBot = cy + 32 - (28.0 * sandLevel);
      if (streamBot > streamTop + 4) {
        const dashLength = 4.0;
        const dashSpace = 3.5;
        var y = streamTop + (streamPhase % (dashLength + dashSpace));
        while (y < streamBot) {
          final nextY = math.min(y + dashLength, streamBot);
          canvas.drawLine(Offset(cx, y), Offset(cx, nextY), streamPaint);
          y += dashLength + dashSpace;
        }
      }
    }
  }

  @override
  bool shouldRepaint(_HourglassPainter old) =>
      old.angle != angle ||
      old.sandLevel != sandLevel ||
      old.isFlipping != isFlipping ||
      old.streamPhase != streamPhase;
}
