// ignore_for_file: public_member_api_docs
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/models/task.dart';

/// Kartu tenggat terdekat sesuai desain serena-web (upcoming-deadline).
class DeadlineCard extends StatelessWidget {
  const DeadlineCard({
    required this.title,
    required this.subtitle,
    this.tag = 'DEADLINE MENDEKAT',
    this.progress = 0.58,
    this.badges = const [
      (label: 'Segera', isUrgent: true),
      (label: 'LMS', isUrgent: false),
    ],
    this.onTap,
    super.key,
  });

  factory DeadlineCard.fromTask({
    required Task task,
    VoidCallback? onTap,
  }) {
    final deadline = task.deadline;
    final now = DateTime.now();
    final daysLeft = deadline?.difference(
      DateTime(now.year, now.month, now.day),
    ).inDays;

    final String subtitle;
    if (deadline == null) {
      subtitle = 'Tanpa batas waktu';
    } else if (daysLeft == 0) {
      final hour = deadline.toLocal().hour.toString().padLeft(2, '0');
      final minute = deadline.toLocal().minute.toString().padLeft(2, '0');
      subtitle = 'Batas waktu: Hari ini, $hour.$minute WIB';
    } else if (daysLeft != null && daysLeft < 0) {
      subtitle = 'Terlambat ${-daysLeft} hari';
    } else {
      subtitle = 'Batas: $daysLeft hari lagi';
    }

    final isUrgent = daysLeft != null && daysLeft <= 2;
    final channelLabel =
        task.locationChannel?.label ?? task.taskType.label;
    final badges = <({String label, bool isUrgent})>[
      (label: task.priority.label, isUrgent: isUrgent),
      (label: channelLabel, isUrgent: false),
    ];

    return DeadlineCard(
      title: task.title,
      subtitle: subtitle,
      progress: (task.progress / 100.0).clamp(0.0, 1.0),
      badges: badges,
      onTap: onTap,
    );
  }

  final String title;
  final String subtitle;
  final String tag;
  final double progress;
  final List<({String label, bool isUrgent})> badges;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.roseSurfaceSoft, AppColors.roseSurfaceTint],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.dangerBorder),
          boxShadow: const [
            BoxShadow(
              color: AppColors.rgbaDanger12,
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header: Tag + Bell
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tag,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: AppColors.coralSoft,
                  ),
                ),
                const Icon(
                  LucideIcons.alarmClock,
                  size: 20,
                  color: AppColors.danger,
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Body: Info (Left) + Metrics & Badges (Right)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 104,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          height: 7,
                          width: double.infinity,
                          color: AppColors.roseBorderSoft,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress.clamp(0.05, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.coralLight,
                                    AppColors.danger,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Badges Row
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final b in badges)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: b.isUrgent
                                    ? AppColors.roseBorder
                                    : AppColors.infoBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                b.label,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: b.isUrgent
                                      ? AppColors.dangerDark
                                      : AppColors.secondaryDark,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
