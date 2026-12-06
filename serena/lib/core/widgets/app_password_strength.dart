// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_spacing.dart';
import 'package:serena/core/theme/app_typography.dart';

/// Skor: panjang ≥ 8, huruf besar & kecil, angka, simbol.
class AppPasswordStrength extends StatelessWidget {
  const AppPasswordStrength({required this.password, super.key});

  final String password;

  /// 0 (kosong) sampai 4.
  static int score(String p) {
    if (p.isEmpty) return 0;
    var s = 0;
    if (p.length >= 8) s++;
    if (RegExp('[a-z]').hasMatch(p) && RegExp('[A-Z]').hasMatch(p)) s++;
    if (RegExp(r'\d').hasMatch(p)) s++;
    if (RegExp('[^A-Za-z0-9]').hasMatch(p)) s++;
    return s == 0 ? 1 : s;
  }

  static const _labels = ['', 'Weak', 'Fair', 'Good', 'Strong'];
  static const _colors = [
    AppColors.progressTrack,
    AppColors.accent,
    AppColors.secondary,
    AppColors.strengthGood,
    AppColors.strengthStrong,
  ];

  @override
  Widget build(BuildContext context) {
    final level = score(password);
    final color = _colors[level];

    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(4, (i) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i == 3 ? 0 : 4),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: AppSizes.strengthBarHeight,
                    decoration: BoxDecoration(
                      color: i < level ? color : AppColors.progressTrack,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 46,
          child: Text(
            _labels[level],
            textAlign: TextAlign.right,
            style: AppTypography.helper.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Bar kekuatan kata sandi bergaya `serena-web` (4 segmen + label bahasa Indonesia).
class AppStrengthBar extends StatelessWidget {
  const AppStrengthBar({required this.password, super.key});

  final String password;

  static const _labels = [
    '',
    'Kekuatan kata sandi lemah — minimal 8 karakter',
    'Kekuatan kata sandi cukup — tambahkan angka',
    'Kekuatan kata sandi baik — coba tambahkan simbol',
    'Kekuatan kata sandi kuat',
  ];
  static const _segmentColors = [
    AppColors.sky400,
    AppColors.emeraldLight,
    AppColors.emerald,
    AppColors.emerald,
  ];
  static const _inactiveColor = AppColors.webFieldBorder;

  @override
  Widget build(BuildContext context) {
    final level = AppPasswordStrength.score(password);
    final labelColor = level == 1
        ? AppColors.sky600
        : AppColors.emerald;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: List.generate(4, (i) {
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 4,
                  margin: EdgeInsets.only(right: i == 3 ? 0 : 5),
                  decoration: BoxDecoration(
                    color: i < level ? _segmentColors[i] : _inactiveColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
        ),
        if (level > 0) ...[
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              _labels[level],
              style: AppTypography.caption.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: labelColor,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
