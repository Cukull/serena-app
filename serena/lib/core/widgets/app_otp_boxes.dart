import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';

/// 6 kotak input OTP (44×52) dengan auto-focus maju/mundur dan dukungan paste
/// 6 digit.
class AppOtpBoxes extends StatefulWidget {
  const AppOtpBoxes({
    required this.onChanged,
    this.onCompleted,
    super.key,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<AppOtpBoxes> createState() => _AppOtpBoxesState();
}

class _AppOtpBoxesState extends State<AppOtpBoxes> {
  static const int _length = 6;
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _nodes;
  late final List<FocusNode> _keyNodes;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_length, (_) => TextEditingController());
    _nodes = List.generate(
      _length,
      (_) => FocusNode()..addListener(_handleFocusChange),
    );
    _keyNodes = List.generate(
      _length,
      (_) => FocusNode(skipTraversal: true),
    );
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n
        ..removeListener(_handleFocusChange)
        ..dispose();
    }
    for (final kn in _keyNodes) {
      kn.dispose();
    }
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) setState(() {});
  }

  String get _code => _controllers.map((c) => c.text).join();

  void _notify() {
    final code = _code;
    widget.onChanged(code);
    if (code.length == _length) {
      widget.onCompleted?.call(code);
    }
  }

  void _handleInput(int index, String value) {
    if (_isUpdating) return;
    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.length > 1) {
      _isUpdating = true;
      for (var i = 0; i < _length; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      _isUpdating = false;
      final focusIdx = digits.length >= _length ? _length - 1 : digits.length;
      _nodes[focusIdx].requestFocus();
      _notify();
      return;
    }

    if (digits.isEmpty) {
      if (_controllers[index].text.isNotEmpty) {
        _isUpdating = true;
        _controllers[index].clear();
        _isUpdating = false;
      }
      if (index > 0) {
        _nodes[index - 1].requestFocus();
      }
      _notify();
      return;
    }

    _isUpdating = true;
    _controllers[index].text = digits;
    _controllers[index].selection = const TextSelection.collapsed(offset: 1);
    _isUpdating = false;

    if (index < _length - 1) {
      _nodes[index + 1].requestFocus();
    } else {
      _nodes[index].unfocus();
    }
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.maxWidth >= 284
            ? 44.0
            : ((constraints.maxWidth - 20) / _length).clamp(28.0, 44.0);

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(_length, (i) {
            final focused = _nodes[i].hasFocus;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: boxWidth,
              height: 52,
              alignment: Alignment.center,
              transform: focused
                  ? Matrix4.translationValues(0, -2, 0)
                  : Matrix4.identity(),
              decoration: BoxDecoration(
                color: focused ? AppColors.white : AppColors.slate50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: focused
                      ? AppColors.primaryBlue
                      : AppColors.borderSlate,
                  width: 1.5,
                ),
                boxShadow: focused
                    ? const [
                        BoxShadow(
                          color: AppColors.rgbaPrimaryBlue20,
                          spreadRadius: 3,
                        ),
                      ]
                    : null,
              ),
              child: KeyboardListener(
                focusNode: _keyNodes[i],
                onKeyEvent: (event) {
                  if (event is KeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.backspace &&
                      _controllers[i].text.isEmpty &&
                      i > 0) {
                    _nodes[i - 1].requestFocus();
                  }
                },
                child: TextField(
                  controller: _controllers[i],
                  focusNode: _nodes[i],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  cursorColor: AppColors.primaryBlue,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppTypography.h2.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate800,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (v) => _handleInput(i, v),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

/// Ilustrasi amplop melayang dalam lingkaran aura biru bertepi putus-putus.
class AuthOtpEnvelope extends StatelessWidget {
  const AuthOtpEnvelope({
    this.auraSize = 88,
    this.cardWidth = 52,
    this.cardHeight = 40,
    super.key,
  });

  final double auraSize;
  final double cardWidth;
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: auraSize,
        height: auraSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: auraSize,
              height: auraSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.rgbaSky100Alpha90,
                    AppColors.rgbaSky200Alpha40,
                    AppColors.rgbaSky200Transparent,
                  ],
                  stops: [0, 0.7, 1],
                ),
              ),
            ),
            CustomPaint(
              size: Size(auraSize, auraSize),
              painter: const _DashedCirclePainter(
                color: AppColors.sky200Alpha80,
                strokeWidth: 1.5,
              ),
            ),
            Container(
              width: cardWidth,
              height: cardHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.rgbaHeroBlue25,
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                LucideIcons.mail,
                size: 24,
                color: AppColors.webLink,
              ),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(
                  begin: 0,
                  end: -4,
                  duration: 1800.ms,
                  curve: Curves.easeInOut,
                ),
          ],
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.shortestSide - strokeWidth) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    const dashCount = 24;
    const sweep = (2 * math.pi) / dashCount;
    const dashSweep = sweep * 0.55;
    final rect = Rect.fromCircle(center: center, radius: radius);

    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(rect, i * sweep, dashSweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// Kartu input OTP putih (`.otp-input-card`) beserta header, kotak 6 digit,
/// tombol kirim ulang, dan badge timer.
class AuthOtpCard extends StatelessWidget {
  const AuthOtpCard({
    required this.onChanged,
    required this.onCompleted,
    required this.onResend,
    required this.formattedTimer,
    this.isLoading = false,
    super.key,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String> onCompleted;
  final VoidCallback? onResend;
  final String formattedTimer;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.rgbaSlateBorder90,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.rgbaSlate04,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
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
            onChanged: onChanged,
            onCompleted: onCompleted,
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: GestureDetector(
                    onTap: isLoading ? null : onResend,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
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
                    formattedTimer,
                    style: AppTypography.caption.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.heroBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
