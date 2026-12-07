import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/app/app_assets.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/app/splash_gate.dart' show SplashGate;
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_terms_sheet.dart';
import 'package:serena/core/widgets/app_ui.dart';

/// Onboarding 3 slide (jadwal → fokus → tugas) + slider "Geser untuk Mulai".
/// Hanya tampil pada buka pertama kali; splash brand ada di [SplashGate].
class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  static const _slides = [
    _SlideSpec(
      badge: 'PERENCANAAN JADWAL',
      headline: 'Atur Jadwal Belajarmu',
      body: 'Susun jadwal kuliah, agenda harian, dan tenggat waktu secara rapi '
          'agar alur belajarmu lebih terencana dan tenang.',
      art: AppAssets.onboardSchedule,
      badgeBg: AppColors.skyIce,
      badgeFg: AppColors.sky600,
      badgeBorder: AppColors.sky200,
    ),
    _SlideSpec(
      badge: 'SESI FOKUS',
      headline: 'Fokus Belajar Tanpa Distraksi',
      body: 'Gunakan timer Pomodoro untuk menyelesaikan tugas kuliah dengan '
          'ritme teratur: 25 menit fokus penuh, 5 menit jeda istirahat.',
      art: AppAssets.onboardFocus,
      badgeBg: AppColors.indigo50,
      badgeFg: AppColors.indigo600,
      badgeBorder: AppColors.indigo100,
    ),
    _SlideSpec(
      badge: 'KELOLA TUGAS & STATISTIK',
      headline: 'Pantau Tugas & Tenggat Waktu',
      body:
          'Catat setiap tugas kuliah, prioritaskan yang mendesak, dan evaluasi '
          'capaian produktivitas belajarmu setiap minggu.',
      art: AppAssets.onboardTasks,
      badgeBg: AppColors.emerald50,
      badgeFg: AppColors.emeraldDark,
      badgeBorder: AppColors.emerald200,
    ),
  ];

  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (!mounted) return;
    if (_pages.hasClients) {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _start() {
    GetStorage().write('onboarding_seen', true);
    Get.toNamed<void>(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SerenaBackground(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 52,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: GestureDetector(
                      onTap: _start,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        child: Text(
                          'Lewati',
                          style: AppTypography.body.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  children: [
                    for (var i = 0; i < _slides.length; i++)
                      _InfoSlide(
                        spec: _slides[i],
                        index: i,
                        onNext:
                            i == _slides.length - 1 ? _start : () => _go(i + 1),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideSpec {
  const _SlideSpec({
    required this.badge,
    required this.headline,
    required this.body,
    required this.art,
    required this.badgeBg,
    required this.badgeFg,
    required this.badgeBorder,
  });

  final String badge;
  final String headline;
  final String body;
  final String art;
  final Color badgeBg;
  final Color badgeFg;
  final Color badgeBorder;
}

class _InfoSlide extends StatelessWidget {
  const _InfoSlide({
    required this.spec,
    required this.index,
    required this.onNext,
  });

  final _SlideSpec spec;
  final int index;
  final VoidCallback onNext;

  bool get _last => index == 2;

  /// Animasi melayang khas tiap slide (kartu bergoyang, karakter bernapas,
  /// lalu daftar tugas mengambang).
  Widget _floatingArt() {
    final art = SvgPicture.asset(spec.art).animate(
      onPlay: (c) => c.repeat(reverse: true),
      delay: (index * 150).ms,
    );
    switch (index) {
      case 0:
        return art
            .rotate(
              begin: -0.015,
              end: 0.005,
              duration: 1900.ms,
              curve: Curves.easeInOut,
            )
            .moveY(
              begin: 0,
              end: -6,
              duration: 1900.ms,
              curve: Curves.easeInOut,
            );
      case 1:
        return art
            .scaleXY(
              begin: 1,
              end: 1.02,
              duration: 1500.ms,
              curve: Curves.easeInOut,
            )
            .moveY(
              begin: 0,
              end: -2,
              duration: 1500.ms,
              curve: Curves.easeInOut,
            );
      default:
        return art
            .rotate(
              begin: 0.01,
              end: -0.01,
              duration: 2100.ms,
              curve: Curves.easeInOut,
            )
            .moveY(
              begin: 0,
              end: -7,
              duration: 2100.ms,
              curve: Curves.easeInOut,
            );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Column(
        children: [
          SizedBox(
            width: 180,
            height: 180,
            child: _floatingArt(),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: spec.badgeBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: spec.badgeBorder),
            ),
            child: Text(
              spec.badge,
              style: AppTypography.badgeLabel.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.8,
                color: spec.badgeFg,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            spec.headline,
            textAlign: TextAlign.center,
            style: AppTypography.h2.copyWith(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              spec.body,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(
                height: 1.5,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final active = i == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                width: active ? 22 : 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3.5),
                decoration: BoxDecoration(
                  gradient: active ? AppColors.webPrimary : null,
                  color: active ? null : AppColors.gray300,
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          if (!_last)
            GestureDetector(
              onTap: onNext,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  gradient: AppColors.webPrimary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.purple35,
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Lanjut',
                      style: AppTypography.button.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      LucideIcons.arrowRight,
                      size: 18,
                      color: AppColors.white,
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Text(
              'Geser tombol untuk mulai merencanakan',
              style: AppTypography.caption.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textFaint,
              ),
            ),
            const SizedBox(height: 10),
            _SwipeToStart(onCompleted: onNext),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                text: 'Dengan melanjutkan, kamu menyetujui ',
                children: [
                  TextSpan(
                    text: 'Syarat & Privasi',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () => showTermsPrivacySheet(context),
                  ),
                  const TextSpan(text: ' Serena.'),
                ],
              ),
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _SwipeToStart extends StatefulWidget {
  const _SwipeToStart({required this.onCompleted});

  final VoidCallback onCompleted;

  @override
  State<_SwipeToStart> createState() => _SwipeToStartState();
}

class _SwipeToStartState extends State<_SwipeToStart>
    with SingleTickerProviderStateMixin {
  static const _trackHeight = 52.0;
  static const _padding = 4.0;
  static const _knob = 44.0;

  double _offset = 0;
  double _from = 0;
  double _maxOffset = 0;

  late final AnimationController _snap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..addListener(() => setState(() => _offset = _from * (1 - _snap.value)));

  @override
  void dispose() {
    _snap.dispose();
    super.dispose();
  }

  void _update(double dx, double max) {
    setState(() => _offset = dx.clamp(0, max));
  }

  void _release() {
    if (_offset >= _maxOffset * 0.72) {
      widget.onCompleted();
      return;
    }
    _from = _offset;
    _snap.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _maxOffset = constraints.maxWidth - (_padding * 2) - _knob;
        return Semantics(
          button: true,
          label: 'Geser untuk mulai merencanakan',
          onTap: widget.onCompleted,
          child: GestureDetector(
            onHorizontalDragUpdate: (d) =>
                _update(_offset + d.delta.dx, _maxOffset),
            onHorizontalDragEnd: (_) => _release(),
            child: Container(
              height: _trackHeight,
              decoration: BoxDecoration(
                color: AppColors.white85,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.divider90, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 28),
                      child: Opacity(
                        opacity:
                            (1 - _offset / (_maxOffset == 0 ? 1 : _maxOffset))
                                .clamp(0, 1),
                        child: Text(
                          'Geser untuk Mulai',
                          style: AppTypography.body.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: _padding + _offset,
                    top: _padding,
                    child: Container(
                      width: _knob,
                      height: _knob,
                      decoration: const BoxDecoration(
                        gradient: AppColors.webPrimary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.purple40,
                            blurRadius: 14,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        LucideIcons.arrowRight,
                        size: 20,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
