import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/main_controller.dart';
import 'package:serena/controllers/notification_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/app_notification.dart';

/// Pusat Notifikasi pengguna.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<NotificationController>();
    return Scaffold(
      body: SerenaBackground(
        child: SafeArea(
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
                        'Notifikasi',
                        style: AppTypography.h2.copyWith(fontSize: 22),
                      ),
                    ),
                    Obx(() {
                      if (ctrl.unreadCount == 0) {
                        return const SizedBox.shrink();
                      }
                      return AppPillButton(
                        label: 'Tandai dibaca',
                        onTap: ctrl.markAllAsRead,
                      );
                    }),
                  ],
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (ctrl.isLoading.value && ctrl.notifications.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final err = ctrl.errorMessage.value;
                  if (err != null && ctrl.notifications.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: AppCard(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                LucideIcons.wifiOff,
                                size: 36,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(height: 12),
                              Text(err, style: AppTypography.cardTitle),
                              const SizedBox(height: 12),
                              AppFilledButton(
                                label: 'Coba Lagi',
                                onTap: ctrl.fetchNotifications,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  if (ctrl.notifications.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: ctrl.fetchNotifications,
                      child: ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          const SizedBox(height: 60),
                          AppCard(
                            padding: const EdgeInsets.symmetric(
                              vertical: 32,
                              horizontal: 20,
                            ),
                            child: Column(
                              children: [
                                const AppIconTile(
                                  background: AppColors.tileBlue,
                                  size: 56,
                                  child: Icon(
                                    LucideIcons.bellOff,
                                    size: 26,
                                    color: AppColors.secondaryDark,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Belum ada notifikasi',
                                  style: AppTypography.cardTitle,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Pengingat tugas, tenggat waktu, dan sesi '
                                  'fokusmu akan muncul di sini.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.subtitle,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: ctrl.fetchNotifications,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                      itemCount: ctrl.notifications.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = ctrl.notifications[index];
                        return _NotificationTile(
                          item: item,
                          onTap: () => _handleTap(ctrl, item),
                        );
                      },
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

  Future<void> _handleTap(
    NotificationController ctrl,
    AppNotification item,
  ) async {
    await ctrl.markAsRead(item.id);
    if (item.type == AppNotificationType.focusBreak) {
      MainController.to.goTab(2);
      return;
    }
    if (item.relatedId != null && item.relatedId!.isNotEmpty) {
      await Get.toNamed<void>(
        Routes.plannerDetail.replaceFirst(':id', item.relatedId!),
      );
    }
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, bg, fg) = switch (item.type) {
      AppNotificationType.deadline => (
          LucideIcons.alarmClock,
          AppColors.tileRed,
          AppColors.danger,
        ),
      AppNotificationType.focusBreak => (
          LucideIcons.timer,
          AppColors.tileViolet,
          AppColors.primary,
        ),
      AppNotificationType.task => (
          LucideIcons.checkSquare,
          AppColors.tileBlue,
          AppColors.secondaryDark,
        ),
    };

    final time = item.scheduledFor ?? item.createdAt;
    final timeStr =
        time != null ? DateFormat('dd MMM, HH:mm').format(time) : '';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AppCard(
        border: item.isRead ? null : AppColors.primary.withValues(alpha: 0.35),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIconTile(
              background: bg,
              child: Icon(icon, size: 20, color: fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: AppTypography.fieldValue.copyWith(
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      if (!item.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  if (item.body != null && item.body!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.body!,
                      style: AppTypography.subtitle.copyWith(height: 1.4),
                    ),
                  ],
                  if (timeStr.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(timeStr, style: AppTypography.caption),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
