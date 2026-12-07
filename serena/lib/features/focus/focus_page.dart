// ignore_for_file: public_member_api_docs
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/core/widgets/serena_focus_hero_banner.dart';
import 'package:serena/services/soundscape_service.dart';

class FocusPage extends StatelessWidget {
  const FocusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final focus = Get.find<FocusController>();

    return SerenaBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          children: [
            Text(
              'Sesi Fokus 🎯',
              style: AppTypography.h1.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pilih teknik fokus untuk memaksimalkan belajarmu.',
              style: AppTypography.subtitle.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            const _ActiveFocusCard(),
            const SizedBox(height: 14),
            Obx(() {
              final track = focus.selectedSoundscape.value;
              final shield = focus.focusShieldEnabled.value;
              return Row(
                children: [
                  Expanded(
                    child: _QuickStatusPill(
                      icon: LucideIcons.headphones,
                      label: 'Soundscape: ${track.label}',
                      active: track != SoundscapeTrack.off,
                      onTap: () => Get.toNamed<void>(Routes.pomodoro),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickStatusPill(
                      icon: LucideIcons.shieldCheck,
                      label: shield ? 'Shield: Aktif' : 'Shield: Nonaktif',
                      active: shield,
                      onTap: () => focus.toggleFocusShield(!shield),
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 22),
            Text('Pilih Mode', style: AppTypography.cardTitle),
            const SizedBox(height: 12),
            _ModeCard(
              icon: LucideIcons.timer,
              title: 'Pomodoro',
              subtitle: '25 mnt fokus · 5 mnt istirahat',
              description: 'Teknik klasik untuk produktivitas tinggi',
              gradient: AppColors.primaryGradient,
              onTap: () => Get.toNamed<void>(Routes.pomodoro),
            ),
            const SizedBox(height: 12),
            _ModeCard(
              icon: LucideIcons.brain,
              title: 'Deep Focus',
              subtitle: 'Durasi panjang, tanpa interupsi',
              description: 'Untuk tugas besar yang butuh konsentrasi penuh',
              gradient: const LinearGradient(
                colors: [AppColors.heroBlue, AppColors.accent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              onTap: () => Get.toNamed<void>(Routes.deepFocus),
            ),
            const SizedBox(height: 12),
            _ModeCard(
              icon: LucideIcons.shield,
              title: 'Exam Mode',
              subtitle: '90 menit sesi panjang · Focus Shield',
              description: 'Mode ujian dengan perlindungan distraksi maksimal',
              gradient: const LinearGradient(
                colors: [AppColors.danger, AppColors.avatarPeach],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              onTap: () => Get.toNamed<void>(Routes.examMode),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => Get.toNamed<void>(Routes.focusHistory),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.glassBorderCard),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      LucideIcons.barChart3,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('Laporan Fokus', style: AppTypography.buttonSecondary),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.textMuted,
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

class _QuickStatusPill extends StatelessWidget {
  const _QuickStatusPill({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.primaryTint : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? AppColors.primaryDark : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: active ? AppColors.primaryDark : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveFocusCard extends StatelessWidget {
  const _ActiveFocusCard();

  @override
  Widget build(BuildContext context) {
    final focus = Get.find<FocusController>();
    return Obx(() {
      final isRunning = focus.phase.value == FocusPhase.running;
      final isPaused = focus.phase.value == FocusPhase.paused;
      final isBreak = focus.phase.value == FocusPhase.breakTime;
      final isActive = isRunning || isPaused || isBreak;
      final taskTitle = focus.activeTask.value?.title;

      final statusLabel = isBreak
          ? 'Waktu istirahat ☕'
          : isRunning
              ? (taskTitle != null
                  ? 'Sedang fokus · $taskTitle'
                  : 'Sedang fokus')
              : isPaused
                  ? 'Sesi terjeda'
                  : 'Pomodoro 25/5';

      final ctaLabel = isBreak
          ? 'Lewati Istirahat'
          : isRunning
              ? 'Jeda Fokus'
              : isPaused
                  ? 'Lanjutkan'
                  : 'Mulai Sesi';

      void handleAction() {
        if (isBreak) {
          focus.skipBreak();
        } else if (isRunning) {
          focus.pause();
        } else if (isPaused) {
          focus.resume();
        } else {
          Get.toNamed<void>(Routes.pomodoro);
        }
      }

      return SerenaFocusHeroBanner(
        statusLabel: statusLabel,
        timerDigits: isActive ? focus.formattedRemaining : '25:00',
        ctaLabel: ctaLabel,
        isRunning: isRunning,
        isPaused: isPaused,
        onIconTap: handleAction,
        onCtaTap:
            isActive ? () => Get.toNamed<void>(Routes.pomodoro) : handleAction,
      );
    });
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String description;
  final LinearGradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.glassBorderCard),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowIndigo07,
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
              child: Icon(icon, size: 28, color: AppColors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.cardTitle),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTypography.subtitle),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: AppTypography.caption,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
