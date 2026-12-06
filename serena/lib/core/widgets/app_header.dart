// ignore_for_file: public_member_api_docs
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/app/app_assets.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/controllers/main_controller.dart';
import 'package:serena/controllers/notification_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';

/// App-wide header: logo Serena + notif bell (interactive) + avatar.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _LogoIcon(),
          const SizedBox(width: 10),
          _Wordmark(),
          const Spacer(),
          const _NotifBell(),
          const SizedBox(width: 12),
          Obx(() {
            final profile = auth.user.value;
            final initials = profile?.initials ?? 'U';
            final avatarUrl = profile?.avatarUrl;
            return GestureDetector(
              onTap: () => MainController.to.goTab(3),
              child: _AvatarBadge(
                initials: initials,
                avatarUrl: avatarUrl,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _LogoIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.85)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.rgbaRoyalShadow08,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Image.asset(
        AppAssets.logo,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.wordmark,
      height: 24,
      fit: BoxFit.contain,
    );
  }
}

class _NotifBell extends StatelessWidget {
  const _NotifBell();

  @override
  Widget build(BuildContext context) {
    final hasNotifCtrl = Get.isRegistered<NotificationController>();
    return Semantics(
      button: true,
      label: 'Notifikasi',
      child: Material(
        color: AppColors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Get.toNamed<void>(Routes.notifications),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.rgbaRoyalShadow08,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  LucideIcons.bell,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
              ),
              if (hasNotifCtrl)
                Obx(() {
                  final unread =
                      Get.find<NotificationController>().unreadCount;
                  if (unread <= 0) return const SizedBox.shrink();
                  return Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 2),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge({required this.initials, this.avatarUrl});

  final String initials;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = avatarUrl != null && avatarUrl!.trim().isNotEmpty;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.avatarPeach, AppColors.avatarPink],
        ),
        shape: BoxShape.circle,
        image: hasPhoto
            ? DecorationImage(
                image: NetworkImage(avatarUrl!),
                fit: BoxFit.cover,
              )
            : null,
        boxShadow: const [
          BoxShadow(
            color: AppColors.rgbaAvatarPink25,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: hasPhoto
          ? null
          : Text(
              initials,
              style: AppTypography.avatarInitial.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
    );
  }
}
