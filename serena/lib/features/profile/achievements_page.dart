import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/controllers/achievement_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/achievement.dart';

/// Halaman Pencapaian & Badge (F7).
class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final hasCtrl = Get.isRegistered<AchievementController>();
    final ctrl = hasCtrl ? Get.find<AchievementController>() : null;

    return SerenaBackground(
      child: Scaffold(
        backgroundColor: AppColors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    AppCircleButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Get.back<void>(),
                      semanticLabel: 'Kembali',
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Pencapaian & Badge',
                        style: AppTypography.pageTitle,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ctrl == null
                    ? const Center(child: Text('Pencapaian belum tersedia.'))
                    : Obx(() {
                        if (ctrl.isLoading.value &&
                            ctrl.achievements.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final err = ctrl.errorMessage.value;
                        if (err != null && ctrl.achievements.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: AppCard(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(err, style: AppTypography.cardTitle),
                                    const SizedBox(height: 12),
                                    AppFilledButton(
                                      label: 'Coba Lagi',
                                      onTap: ctrl.fetchAll,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }

                        final list = ctrl.achievements;
                        final total = ctrl.totalCount;
                        final unlocked = ctrl.unlockedCount;
                        final ratio = total == 0 ? 0.0 : unlocked / total;

                        return RefreshIndicator(
                          onRefresh: ctrl.fetchAll,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: AppColors.profileGradient,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: AppColors.heroBlue25,
                                      blurRadius: 20,
                                      offset: Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          LucideIcons.trophy,
                                          size: 22,
                                          color: AppColors.white,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '$unlocked dari $total Pencapaian Terbuka',
                                            style: AppTypography.cardTitle
                                                .copyWith(color: AppColors.white),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        minHeight: 8,
                                        backgroundColor:
                                            AppColors.white.withValues(alpha: 0.3),
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                          AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              if (list.isEmpty)
                                AppCard(
                                  child: Text(
                                    'Belum ada daftar pencapaian.',
                                    textAlign: TextAlign.center,
                                    style: AppTypography.subtitle,
                                  ),
                                )
                              else
                                for (final a in list) ...[
                                  _AchievementCard(
                                    achievement: a,
                                    progress: ctrl.progressFor(a.id),
                                    unlocked: ctrl.isUnlocked(a.id),
                                    unlockedAt: ctrl.unlockedAtFor(a.id),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                            ],
                          ),
                        );
                      }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({
    required this.achievement,
    required this.progress,
    required this.unlocked,
    required this.unlockedAt,
  });

  final Achievement achievement;
  final int progress;
  final bool unlocked;
  final DateTime? unlockedAt;

  IconData _iconFor(String? code) => switch (code) {
        'check-circle' => LucideIcons.checkCircle2,
        'list-checks' => LucideIcons.listChecks,
        'award' => LucideIcons.award,
        'timer' => LucideIcons.timer,
        'flame' => LucideIcons.flame,
        'zap' => LucideIcons.zap,
        'clock' => LucideIcons.clock,
        'trophy' => LucideIcons.trophy,
        _ => LucideIcons.sparkles,
      };

  @override
  Widget build(BuildContext context) {
    final target = achievement.target <= 0 ? 1 : achievement.target;
    final clamped = progress.clamp(0, target);
    final ratio = unlocked ? 1.0 : (clamped / target);

    return AppCard(
      border: unlocked ? AppColors.okPillBorder : AppColors.divider,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconTile(
            size: 48,
            background: unlocked ? AppColors.tileGreen : AppColors.glassBadge,
            child: Icon(
              _iconFor(achievement.icon),
              size: 22,
              color: unlocked ? AppColors.accentDark : AppColors.textFaint,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        achievement.title,
                        style: AppTypography.fieldValue.copyWith(
                          color: unlocked
                              ? AppColors.textPrimary
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                    if (unlocked)
                      const AppStatusPill(label: 'Terbuka')
                    else
                      Text(
                        '$clamped/$target',
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                if (achievement.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    achievement.description!,
                    style: AppTypography.subtitle.copyWith(fontSize: 12.5),
                  ),
                ],
                const SizedBox(height: 8),
                if (unlocked && unlockedAt != null)
                  Text(
                    'Terbuka ${DateFormat('d MMM yyyy').format(unlockedAt!.toLocal())}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.accentDark,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: AppColors.progressTrack,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        unlocked ? AppColors.accent : AppColors.primary,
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
