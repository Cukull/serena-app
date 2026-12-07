import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/main_controller.dart';
import 'package:serena/controllers/notification_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/controllers/user_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_header.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/core/widgets/deadline_card.dart';
import 'package:serena/core/widgets/section_header.dart';
import 'package:serena/core/widgets/serena_focus_hero_banner.dart';
import 'package:serena/core/widgets/stat_card.dart';
import 'package:serena/models/task.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SerenaBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshHome,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                  children: const [
                    _GreetingSection(),
                    SizedBox(height: 16),
                    _FocusHeroSection(),
                    SizedBox(height: 24),
                    _StatsSection(),
                    SizedBox(height: 24),
                    _DeadlineSection(),
                    SizedBox(height: 24),
                    _AgendaSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshHome() async {
    final futures = <Future<void>>[
      if (Get.isRegistered<TaskController>())
        Get.find<TaskController>().fetchTasks(),
      if (Get.isRegistered<FocusController>())
        Get.find<FocusController>().fetchSessions(),
      if (Get.isRegistered<UserController>())
        Get.find<UserController>().refreshProfile(),
      if (Get.isRegistered<NotificationController>())
        Get.find<NotificationController>().fetchNotifications(),
    ];
    await Future.wait(futures);
  }
}

// ── Greeting ──────────────────────────────────────────────────────────────────

class _GreetingSection extends StatelessWidget {
  const _GreetingSection();

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Obx(() {
      final name = auth.user.value?.firstName ?? 'Kamu';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_greeting()}, $name 👋',
            style: AppTypography.h1.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Yuk, buat hari ini produktif dan tenang.',
            style: AppTypography.subtitle.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
            ),
          ),
        ],
      );
    });
  }
}

// ── Focus Hero Banner ─────────────────────────────────────────────────────────

class _FocusHeroSection extends StatelessWidget {
  const _FocusHeroSection();

  @override
  Widget build(BuildContext context) {
    final focus = Get.find<FocusController>();
    return Obx(() {
      final isRunning = focus.phase.value == FocusPhase.running;
      final isPaused = focus.phase.value == FocusPhase.paused;
      final isActive = isRunning || isPaused;

      return SerenaFocusHeroBanner(
        statusLabel: isRunning
            ? 'Sedang fokus'
            : isPaused
                ? 'Sesi terjeda'
                : 'Siap fokus · Pomodoro 25/5',
        timerDigits: isActive ? focus.formattedRemaining : '25:00',
        ctaLabel: isRunning
            ? 'Jeda Fokus'
            : isPaused
                ? 'Lanjutkan'
                : 'Mulai Sesi',
        isRunning: isRunning,
        isPaused: isPaused,
        onIconTap: () => _handleFocusAction(focus),
        onCtaTap: () => _handleFocusAction(focus),
      );
    });
  }

  void _handleFocusAction(FocusController focus) {
    if (focus.phase.value == FocusPhase.running) {
      focus.pause();
    } else if (focus.phase.value == FocusPhase.paused) {
      focus.resume();
    } else {
      MainController.to.goTab(2);
    }
  }
}

// ── Stats Section ─────────────────────────────────────────────────────────────

class _StatsSection extends StatelessWidget {
  const _StatsSection();

  @override
  Widget build(BuildContext context) {
    final tasks = Get.find<TaskController>();
    final focus = Get.find<FocusController>();

    return Obx(() {
      final remaining = tasks.tasks
          .where(
            (t) =>
                t.status != TaskStatus.completed &&
                t.status != TaskStatus.cancelled,
          )
          .length;
      final completed =
          tasks.tasks.where((t) => t.status == TaskStatus.completed).length;

      final today = DateTime.now();
      final todayMinutes = focus.sessions.where((s) {
        final d = s.startedAt;
        return d.year == today.year &&
            d.month == today.month &&
            d.day == today.day;
      }).fold<int>(0, (sum, s) => sum + (s.actualMinutes ?? 0));

      final focusLabel = todayMinutes >= 60
          ? '${todayMinutes ~/ 60}j ${todayMinutes % 60}m'
          : '${todayMinutes}m';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Statistik Harian',
            actionLabel: 'Lihat grafik →',
            onAction: () => Get.toNamed<void>(Routes.stats),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: _buildChecklistIcon(),
                  value: '$remaining',
                  label: 'Tugas tersisa',
                  iconGradient: const LinearGradient(
                    colors: [AppColors.ceruleanSoft, AppColors.orchidPurple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: () => Get.toNamed<void>(
                    Routes.stats,
                    arguments: const {'metric': 'tasks'},
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: const Icon(
                    LucideIcons.hourglass,
                    color: AppColors.ceruleanSoft,
                    size: 22,
                  ),
                  value: focusLabel,
                  label: 'Waktu fokus',
                  iconBg: AppColors.blueWash,
                  iconColor: AppColors.ceruleanSoft,
                  onTap: () => Get.toNamed<void>(
                    Routes.stats,
                    arguments: const {'metric': 'focus'},
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: const Icon(
                    LucideIcons.check,
                    color: AppColors.white,
                    size: 22,
                  ),
                  value: '$completed',
                  label: 'Selesai',
                  iconGradient: const LinearGradient(
                    colors: [AppColors.cobaltSoft, AppColors.tealBright],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: () => Get.toNamed<void>(
                    Routes.stats,
                    arguments: const {'metric': 'done'},
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildChecklistIcon() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < 3; i++) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 14,
                height: 3,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            ],
          ),
          if (i < 2) const SizedBox(height: 3.5),
        ],
      ],
    );
  }
}

// ── Deadline Section ──────────────────────────────────────────────────────────

class _DeadlineSection extends StatelessWidget {
  const _DeadlineSection();

  @override
  Widget build(BuildContext context) {
    final tasks = Get.find<TaskController>();
    return Obx(() {
      final upcoming = tasks.tasks
          .where(
            (t) =>
                t.deadline != null &&
                t.status != TaskStatus.completed &&
                t.status != TaskStatus.cancelled,
          )
          .toList()
        ..sort((a, b) => a.deadline!.compareTo(b.deadline!));

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Tenggat Terdekat',
            actionLabel: 'Lihat semua',
            onAction: () {
              tasks.plannerTab.value = 1;
              MainController.to.goTab(1);
            },
          ),
          const SizedBox(height: 12),
          if (upcoming.isNotEmpty)
            for (final task in upcoming.take(1))
              DeadlineCard.fromTask(
                task: task,
                onTap: () => Get.toNamed<void>(
                  Routes.plannerDetail.replaceFirst(':id', task.id),
                ),
              )
          else
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
              border: AppColors.divider,
              child: Row(
                children: [
                  const AppIconTile(
                    background: AppColors.tileGreen,
                    child: Icon(
                      LucideIcons.leaf,
                      size: 20,
                      color: AppColors.accentDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tidak ada tenggat mendesak 🌿',
                          style: AppTypography.fieldValue.copyWith(
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Semua tugas terjadwal aman terkendali.',
                          style: AppTypography.subtitle.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppPillButton(
                    label: '+ Tugas',
                    onTap: () => Get.toNamed<void>(Routes.plannerCreate),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}

// ── Agenda Section ────────────────────────────────────────────────────────────

class _AgendaSection extends StatelessWidget {
  const _AgendaSection();

  @override
  Widget build(BuildContext context) {
    final tasks = Get.find<TaskController>();
    return Obx(() {
      final today = DateTime.now();
      bool isToday(DateTime? dt) {
        if (dt == null) return false;
        final local = dt.toLocal();
        return local.year == today.year &&
            local.month == today.month &&
            local.day == today.day;
      }

      final todayTasks = tasks.tasks
          .where((t) => isToday(t.scheduledStart) || isToday(t.deadline))
          .toList()
        ..sort((a, b) {
          final ta = (a.scheduledStart ?? a.deadline ?? today).toLocal();
          final tb = (b.scheduledStart ?? b.deadline ?? today).toLocal();
          return ta.compareTo(tb);
        });

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Agenda Hari Ini'),
          const SizedBox(height: 12),
          if (todayTasks.isNotEmpty) ...[
            for (int i = 0; i < todayTasks.length; i++)
              _buildTaskTimelineItem(todayTasks[i], i == todayTasks.length - 1),
          ] else ...[
            GestureDetector(
              onTap: () => MainController.to.goTab(1),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.periwinkle20),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowIndigo04,
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Belum ada tugas hari ini 🎉',
                      style: AppTypography.body.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ketuk untuk melihat agenda lainnya di Jadwal',
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.webSlate,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _buildTaskTimelineItem(Task task, bool isLast) {
    final anchor = (task.scheduledStart ?? task.deadline)?.toLocal();
    final timeStr =
        anchor != null ? DateFormat('HH:mm').format(anchor) : 'Hari ini';

    final isLecture = task.taskType == TaskType.lecture;
    final isUrgent = task.priority == TaskPriority.urgent;
    final dotColor = isLecture
        ? AppColors.plannerBlue
        : isUrgent
            ? AppColors.alertRed
            : AppColors.skyBlueBright;
    final categoryColor = isLecture
        ? AppColors.cornflowerBlue
        : isUrgent
            ? AppColors.alertRed
            : AppColors.primaryViolet;

    final metaParts = <String>[
      if (task.courseName != null && task.courseName!.trim().isNotEmpty)
        task.courseName!.trim(),
      if (task.locationDetail != null && task.locationDetail!.trim().isNotEmpty)
        task.locationDetail!.trim(),
      if (task.description != null && task.description!.trim().isNotEmpty)
        task.description!.trim(),
    ];

    final tags = <({String label, Color bg, Color textColor})>[
      (
        label: isLecture ? 'Kuliah' : task.priority.label,
        bg: isUrgent && !isLecture ? AppColors.roseBorder : AppColors.infoBg,
        textColor: isUrgent && !isLecture
            ? AppColors.dangerDark
            : AppColors.secondaryDark,
      ),
      if (task.locationChannel != null)
        (
          label: task.locationChannel!.label,
          bg: AppColors.rgbaViolet400Alpha12,
          textColor: AppColors.primaryViolet,
        ),
      if (task.courseName != null && task.courseName!.trim().isNotEmpty)
        (
          label: task.courseName!.trim(),
          bg: AppColors.rgbaViolet400Alpha12,
          textColor: AppColors.primaryViolet,
        ),
      if (task.status == TaskStatus.completed)
        (
          label: 'Selesai ✓',
          bg: AppColors.emerald100,
          textColor: AppColors.emeraldDark,
        ),
    ];

    return _AgendaTimelineItem(
      time: timeStr,
      category: task.taskType.label.toUpperCase(),
      categoryColor: categoryColor,
      dotColor: dotColor,
      title: task.title,
      meta: metaParts.isNotEmpty ? metaParts.join(' · ') : null,
      isLast: isLast,
      onTap: () => Get.toNamed<void>(
        Routes.plannerDetail.replaceFirst(':id', task.id),
      ),
      tags: tags,
    );
  }
}

class _AgendaTimelineItem extends StatelessWidget {
  const _AgendaTimelineItem({
    required this.time,
    required this.category,
    required this.categoryColor,
    required this.dotColor,
    required this.title,
    required this.tags,
    this.meta,
    this.isLast = false,
    this.onTap,
  });

  final String time;
  final String category;
  final Color categoryColor;
  final Color dotColor;
  final String title;
  final String? meta;
  final List<({String label, Color bg, Color textColor})> tags;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 50,
          top: 22,
          bottom: isLast ? 14 : 0,
          child: SizedBox(
            width: 1.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.rgbaIceBorder70
                    .withValues(alpha: isLast ? 0.5 : 0.7),
              ),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 38,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  time,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: onTap,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        border: Border(
                          left: BorderSide(
                            color: AppColors.violet400,
                            width: 5,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.rgbaRoyalShadow06,
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 11,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                              color: categoryColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.25,
                            ),
                          ),
                          if (meta != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              meta!,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              for (final tag in tags)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tag.bg,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    tag.label,
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: tag.textColor,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
