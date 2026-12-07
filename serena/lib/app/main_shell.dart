import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/controllers/main_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/features/focus/focus_page.dart';
import 'package:serena/features/home/home_page.dart';
import 'package:serena/features/planner/planner_page.dart';
import 'package:serena/features/profile/profile_page.dart';

/// Shell bottom-tab. Tab diganti via MainController (IndexedStack),
/// bukan route terpisah — state tiap tab terjaga.
/// Navigasi mengikuti `serena-web/components/bottom-nav`.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _tabs = <(IconData, String)>[
    (LucideIcons.home, 'Beranda'),
    (LucideIcons.calendarDays, 'Jadwal'),
    (LucideIcons.timer, 'Fokus'),
    (LucideIcons.user, 'Akun'),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<MainController>()
        ? Get.find<MainController>()
        : Get.put(MainController(), permanent: true);
    return Obx(
      () => Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: controller.tabIndex.value,
          children: const [
            HomePage(),
            PlannerPage(),
            FocusPage(),
            ProfilePage(),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 350),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(34),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.rgbaSlateIndigo06,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                      BoxShadow(
                        color: AppColors.rgbaSlateIndigo16,
                        blurRadius: 32,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(34),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(34),
                          border: Border.all(color: AppColors.white),
                        ),
                        child: Row(
                          children: [
                            for (var i = 0; i < _tabs.length; i++) ...[
                              if (i > 0) const SizedBox(width: 4),
                              Expanded(
                                child: _NavItem(
                                  icon: _tabs[i].$1,
                                  label: _tabs[i].$2,
                                  active: controller.tabIndex.value == i,
                                  onTap: () => controller.switchTab(i),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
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
    const inactiveColor = AppColors.slateSoft;
    return Semantics(
      selected: active,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 62,
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryBlue, AppColors.primaryPurple],
                  )
                : null,
            borderRadius: BorderRadius.circular(26),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: AppColors.rgbaPrimary38,
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                offset: active ? const Offset(0, -1) : Offset.zero,
                child: Icon(
                  icon,
                  size: 22,
                  color: active ? AppColors.white : inactiveColor,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.badgeLabel.copyWith(
                  fontSize: 11.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  color: active ? AppColors.white : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
