import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/controllers/user_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/utils/streak_calculator.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/features/profile/widgets/avatar_picker_helper.dart';
import 'package:serena/models/focus_session.dart';
import 'package:serena/models/task.dart';
import 'package:serena/models/user_preferences.dart';

/// Tab Profil — terhubung penuh ke AuthController, UserController,
/// TaskController, dan FocusController.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SerenaBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _greeting(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                children: [
                  _heroCard(context),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
                    child: Text(
                      'Pengaturan',
                      style: AppTypography.label.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  _menuTile(
                    icon: LucideIcons.user,
                    gradient: const LinearGradient(
                      colors: [AppColors.ceruleanSoft, AppColors.orchidPurple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    title: 'Pengaturan profil',
                    subtitle: 'Ubah nama, info akademik, minat, dan foto',
                    onTap: () => Get.toNamed<void>(Routes.editProfile),
                  ),
                  const SizedBox(height: 12),
                  _menuTile(
                    icon: LucideIcons.barChart3,
                    gradient: const LinearGradient(
                      colors: [AppColors.heroBlue, AppColors.primary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    title: 'Statistik produktivitas',
                    subtitle: 'Pantau grafik tugas & fokus mingguanmu',
                    onTap: () => Get.toNamed<void>(Routes.stats),
                  ),
                  const SizedBox(height: 12),
                  _menuTile(
                    icon: LucideIcons.award,
                    gradient: const LinearGradient(
                      colors: [AppColors.warning, AppColors.pink500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    title: 'Pencapaian & Badge',
                    subtitle: 'Lihat milestone belajar yang sudah terbuka',
                    onTap: () => Get.toNamed<void>(Routes.achievements),
                  ),
                  const SizedBox(height: 12),
                  _menuTile(
                    icon: LucideIcons.bellRing,
                    gradient: const LinearGradient(
                      colors: [AppColors.sky400, AppColors.indigo500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    title: 'Notifikasi & Pengingat',
                    subtitle: 'Atur pengingat tugas dan jeda fokus',
                    onTap: () => _openNotificationPrefsSheet(context),
                  ),
                  const SizedBox(height: 12),
                  _menuTile(
                    icon: LucideIcons.shieldCheck,
                    gradient: const LinearGradient(
                      colors: [AppColors.cobaltSoft, AppColors.tealBright],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    title: 'Keamanan & privasi',
                    subtitle: 'Kata sandi, 2FA, biometrik, dan sesi aktif',
                    onTap: () => Get.toNamed<void>(Routes.settings),
                  ),
                  const SizedBox(height: 20),
                  _logoutButton(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _greeting() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Profil', style: AppTypography.h1),
                const SizedBox(height: 4),
                Text(
                  'Atur akun dan keamananmu di sini.',
                  style: AppTypography.subtitle.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
          AppCircleButton(
            icon: LucideIcons.pencil,
            semanticLabel: 'Ubah profil',
            onTap: () => Get.toNamed<void>(Routes.editProfile),
          ),
        ],
      ),
    );
  }

  Widget _heroCard(BuildContext context) {
    final hasAuth = Get.isRegistered<AuthController>();
    final hasTasks = Get.isRegistered<TaskController>();
    final hasFocus = Get.isRegistered<FocusController>();
    final hasUser = Get.isRegistered<UserController>();

    return Obx(() {
      final profile = hasAuth ? Get.find<AuthController>().user.value : null;
      final name = profile?.displayName ?? 'Pengguna Serena';
      final email = profile?.email ?? '-';
      final initials = profile?.initials ?? 'U';
      final avatarUrl = profile?.avatarUrl;
      final uploading =
          hasUser ? Get.find<UserController>().isLoading.value : false;

      final taskList =
          hasTasks ? Get.find<TaskController>().tasks.toList() : <Task>[];
      final sessionList = hasFocus
          ? Get.find<FocusController>().sessions.toList()
          : <FocusSession>[];

      final completedTasks =
          taskList.where((t) => t.status == TaskStatus.completed).length;
      final focusFormatted =
          formatFocusMinutes(totalCompletedFocusMinutes(sessionList));
      final streakDays = calculateStreakDays(taskList, sessionList);

      final hasPhoto = avatarUrl != null && avatarUrl.trim().isNotEmpty;

      return Container(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
        decoration: const BoxDecoration(
          gradient: AppColors.profileGradient,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(44),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(44),
            bottomLeft: Radius.circular(18),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.heroBlue35,
              blurRadius: 32,
              offset: Offset(0, 16),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: AppColors.avatarGradient,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 3.5),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.rgbaBlack15,
                            offset: Offset(0, 6),
                            blurRadius: 18,
                          ),
                        ],
                        image: hasPhoto
                            ? DecorationImage(
                                image: NetworkImage(avatarUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: uploading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.white,
                              ),
                            )
                          : hasPhoto
                              ? null
                              : Text(
                                  initials,
                                  style: AppTypography.h1.copyWith(
                                    color: AppColors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                    ),
                    Positioned(
                      right: -4,
                      bottom: -2,
                      child: AppCircleButton(
                        icon: LucideIcons.camera,
                        size: 30,
                        iconSize: 16,
                        color: AppColors.primary,
                        semanticLabel: 'Ganti foto profil',
                        onTap: () => pickAndUploadAvatar(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: AppTypography.h3.copyWith(
                    fontSize: 21,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    fontSize: 14,
                    color: AppColors.white.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _miniStat('$completedTasks', 'Tugas selesai'),
                    const SizedBox(width: 10),
                    _miniStat(focusFormatted, 'Waktu fokus'),
                    const SizedBox(width: 10),
                    _miniStat('$streakDays', 'Hari beruntun'),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _miniStat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTypography.label.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.white,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(
                fontSize: 11.5,
                color: AppColors.white.withValues(alpha: 0.92),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required LinearGradient gradient,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, size: 22, color: AppColors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.cardTitle),
                      const SizedBox(height: 3),
                      Text(subtitle, style: AppTypography.subtitle),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openNotificationPrefsSheet(BuildContext context) {
    final hasUser = Get.isRegistered<UserController>();
    final userCtrl = hasUser ? Get.find<UserController>() : null;
    final uid = userCtrl?.profile?.id ??
        (Get.isRegistered<AuthController>()
            ? Get.find<AuthController>().authRepo.currentUserId
            : null) ??
        'local';
    final initial = userCtrl?.preferences.value ?? UserPreferences(userId: uid);

    var taskRem = initial.taskReminderEnabled;
    var focusRem = initial.focusBreakReminderEnabled;

    showAppSheet(
      context,
      title: 'Notifikasi & Pengingat',
      child: StatefulBuilder(
        builder: (sheetCtx, setSheetState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pengingat Tugas & Tenggat',
                        style: AppTypography.fieldValue,
                      ),
                      Text(
                        'Notifikasi sebelum waktu pengumpulan',
                        style: AppTypography.subtitle,
                      ),
                    ],
                  ),
                ),
                AppSwitch(
                  value: taskRem,
                  semanticLabel: 'Pengingat tugas',
                  onChanged: (v) => setSheetState(() => taskRem = v),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pengingat Jeda Fokus',
                        style: AppTypography.fieldValue,
                      ),
                      Text(
                        'Notifikasi saat sesi fokus atau istirahat selesai',
                        style: AppTypography.subtitle,
                      ),
                    ],
                  ),
                ),
                AppSwitch(
                  value: focusRem,
                  semanticLabel: 'Pengingat jeda fokus',
                  onChanged: (v) => setSheetState(() => focusRem = v),
                ),
              ],
            ),
            const SizedBox(height: 22),
            AppFilledButton(
              label: 'Simpan Pengaturan',
              onTap: () async {
                if (userCtrl != null) {
                  await userCtrl.updatePreferences(
                    initial.copyWith(
                      taskReminderEnabled: taskRem,
                      focusBreakReminderEnabled: focusRem,
                    ),
                  );
                }
                if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                if (context.mounted) {
                  showAppToast(
                    context,
                    'Preferensi notifikasi disimpan ✓',
                    type: AppFeedbackType.success,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _logoutButton(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          backgroundColor: AppColors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          builder: (sheetCtx) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderCool,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Keluar dari Serena?',
                    textAlign: TextAlign.center,
                    style: AppTypography.h3.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kamu perlu masuk lagi untuk melihat jadwal dan tugasmu.',
                    textAlign: TextAlign.center,
                    style: AppTypography.lead,
                  ),
                  const SizedBox(height: 18),
                  AppFilledButton(
                    label: 'Ya, keluar',
                    style: AppButtonStyle.danger,
                    onTap: () async {
                      Navigator.of(sheetCtx).pop();
                      await Get.find<AuthController>().logout();
                    },
                  ),
                  const SizedBox(height: 10),
                  AppFilledButton(
                    label: 'Tetap di sini',
                    style: AppButtonStyle.ghost,
                    onTap: () => Navigator.of(sheetCtx).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.dangerDark,
          backgroundColor: AppColors.dangerTint,
          side: const BorderSide(color: AppColors.dangerBorder, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: AppTypography.button.copyWith(
            color: AppColors.dangerDark,
          ),
        ),
        child: const Text('Keluar dari akun'),
      ),
    );
  }
}
