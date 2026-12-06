// ignore_for_file: public_member_api_docs
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/task.dart';

String _safeFormat(String pattern, DateTime date) {
  try {
    return DateFormat(pattern, 'id').format(date);
  } catch (_) {
    try {
      return DateFormat(pattern, 'id_ID').format(date);
    } catch (_) {
      return DateFormat(pattern).format(date);
    }
  }
}

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key});

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  bool _isWeekMode = true;

  static const _weekdays = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

  @override
  Widget build(BuildContext context) {
    final c = Get.find<TaskController>();
    return SerenaBackground(
      child: SafeArea(
        bottom: false,
        child: Scaffold(
          backgroundColor: AppColors.transparent,
          body: Column(
            children: [
              _buildHeader(c),
              Expanded(
                child: Obx(() {
                  final filtered = c.visibleTasks;
                  return RefreshIndicator(
                    onRefresh: c.fetchTasks,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
                      children: [
                        if (_isWeekMode)
                          _WeekHeroAndStrip(
                            selectedDay: _selectedDay,
                            tasks: filtered,
                            weekdays: _weekdays,
                            onDaySelected: (d) => setState(() {
                              _selectedDay = d;
                              _focusedMonth = DateTime(d.year, d.month);
                            }),
                            onShowMonth: () =>
                                setState(() => _isWeekMode = false),
                            onStatTap: (tab) => c.plannerTab.value = tab,
                          )
                        else
                          _CalendarCard(
                            focusedMonth: _focusedMonth,
                            selectedDay: _selectedDay,
                            tasks: filtered,
                            weekdays: _weekdays,
                            onMonthChanged: (m) =>
                                setState(() => _focusedMonth = m),
                            onDaySelected: (d) => setState(() {
                              _selectedDay = d;
                              _focusedMonth = DateTime(d.year, d.month);
                              _isWeekMode = true;
                            }),
                          ),
                        if (c.categories.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _CategoryFilterRow(controller: c),
                        ],
                        const SizedBox(height: 18),
                        _SegmentedTabs(
                          activeTab: c.plannerTab.value,
                          onChanged: (i) => c.plannerTab.value = i,
                        ),
                        const SizedBox(height: 18),
                        if (c.plannerTab.value == 0)
                          _TimelineTab(
                            tasks: filtered,
                            selectedDay: _selectedDay,
                            isWeekMode: _isWeekMode,
                          )
                        else if (c.plannerTab.value == 1)
                          _DeadlinesTab(tasks: filtered)
                        else
                          _TasksTab(tasks: filtered),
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

  Widget _buildHeader(TaskController c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          Expanded(
            child: Obx(() {
              final weekTasks = _tasksInWeek(c.tasks, _selectedDay)
                  .where((t) => t.status != TaskStatus.cancelled)
                  .length;
              final monthRef = _isWeekMode ? _selectedDay : _focusedMonth;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isWeekMode ? 'Jadwal Mingguan' : 'Jadwal Bulanan',
                    style: AppTypography.h2.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.2,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_safeFormat('MMMM yyyy', monthRef)} · '
                    '$weekTasks tugas minggu ini',
                    style: AppTypography.subtitle.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slatePeriwinkle,
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: _isWeekMode ? 'Tampilan bulanan' : 'Tampilan mingguan',
            child: GestureDetector(
              onTap: () => setState(() => _isWeekMode = !_isWeekMode),
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.rgbaSoftBorder90,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.rgbaShadowBlue08,
                      offset: Offset(0, 2),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isWeekMode
                          ? LucideIcons.calendarDays
                          : LucideIcons.calendarRange,
                      size: 15,
                      color: AppColors.deepBlue,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _isWeekMode ? 'Bulanan' : 'Mingguan',
                      style: AppTypography.caption.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: 'Tambah tugas',
            child: GestureDetector(
              onTap: () => Get.toNamed<void>(Routes.plannerCreate),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.periwinkleBlue, AppColors.primaryPurple],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.rgbaPeriwinkleGlow38,
                      offset: Offset(0, 6),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: const Icon(
                  LucideIcons.plus,
                  size: 20,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Mode A: Kalender Bulanan (.month-calendar-card) ───────────────────────────

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({
    required this.focusedMonth,
    required this.selectedDay,
    required this.tasks,
    required this.weekdays,
    required this.onMonthChanged,
    required this.onDaySelected,
  });

  final DateTime focusedMonth;
  final DateTime selectedDay;
  final List<Task> tasks;
  final List<String> weekdays;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.white),
        boxShadow: const [
          BoxShadow(
            color: AppColors.rgbaCoolBlue08,
            offset: Offset(0, 8),
            blurRadius: 24,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Semantics(
                button: true,
                label: 'Bulan sebelumnya',
                child: GestureDetector(
                  onTap: () => onMonthChanged(
                    DateTime(focusedMonth.year, focusedMonth.month - 1),
                  ),
                  child: Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSlate,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      LucideIcons.chevronLeft,
                      size: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  _safeFormat('MMMM yyyy', focusedMonth),
                  style: AppTypography.label.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Semantics(
                button: true,
                label: 'Bulan berikutnya',
                child: GestureDetector(
                  onTap: () => onMonthChanged(
                    DateTime(focusedMonth.year, focusedMonth.month + 1),
                  ),
                  child: Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSlate,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: weekdays
                .map(
                  (d) => Expanded(
                    child: Text(
                      d,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slatePeriwinkle,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          _buildGrid(),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    final firstDay = DateTime(focusedMonth.year, focusedMonth.month);
    final lastDay = DateTime(focusedMonth.year, focusedMonth.month + 1, 0);
    final startOffset = firstDay.weekday % 7;
    final totalCells = startOffset + lastDay.day;
    final rows = (totalCells / 7).ceil();

    final dayDots = <int, List<Color>>{};
    for (final t in tasks) {
      final anchor = (t.scheduledStart ?? t.deadline)?.toLocal();
      if (anchor != null &&
          anchor.year == focusedMonth.year &&
          anchor.month == focusedMonth.month) {
        final c = t.status == TaskStatus.completed
            ? AppColors.emerald
            : t.taskType == TaskType.lecture
                ? AppColors.primaryBlue
                : (t.taskType == TaskType.exam ||
                        t.taskType == TaskType.project)
                    ? AppColors.violet500
                    : (t.priority == TaskPriority.urgent ||
                            t.priority == TaskPriority.high)
                        ? AppColors.warning
                        : AppColors.primaryBlue;
        dayDots.putIfAbsent(anchor.day, () => []);
        if (!dayDots[anchor.day]!.contains(c) &&
            dayDots[anchor.day]!.length < 3) {
          dayDots[anchor.day]!.add(c);
        }
      }
    }

    final now = DateTime.now();

    return Column(
      children: List.generate(rows, (rowIdx) {
        return Padding(
          padding: EdgeInsets.only(top: rowIdx == 0 ? 0 : 6),
          child: Row(
            children: List.generate(7, (colIdx) {
              final cellIdx = rowIdx * 7 + colIdx;
              final dayOffset = cellIdx - startOffset;
              final date = DateTime(
                focusedMonth.year,
                focusedMonth.month,
                1 + dayOffset,
              );
              final isCurrentMonth = date.month == focusedMonth.month &&
                  date.year == focusedMonth.year;
              final isSelected = isCurrentMonth && _sameDay(date, selectedDay);
              final isToday = isCurrentMonth && _sameDay(date, now);
              final List<Color> dots = isCurrentMonth
                  ? (dayDots[date.day] ?? const <Color>[])
                  : const <Color>[];

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: GestureDetector(
                    onTap: isCurrentMonth ? () => onDaySelected(date) : null,
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.primaryBlue, AppColors.periwinkleViolet],
                              )
                            : null,
                        color: !isSelected && isToday
                            ? AppColors.rgbaSkyBright12
                            : null,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isSelected
                            ? const [
                                BoxShadow(
                                  color: AppColors.rgbaPeriwinkleGlow35,
                                  offset: Offset(0, 4),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '${date.day}',
                            style: AppTypography.label.copyWith(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : isToday
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                              color: !isCurrentMonth
                                  ? AppColors.slate300
                                  : isSelected
                                      ? AppColors.white
                                      : isToday
                                          ? AppColors.deepBlue
                                          : AppColors.textPrimary,
                            ),
                          ),
                          if (dots.isNotEmpty)
                            Positioned(
                              bottom: 4,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var dIdx = 0;
                                      dIdx < dots.length;
                                      dIdx++) ...[
                                    if (dIdx > 0) const SizedBox(width: 2),
                                    Container(
                                      width: 4,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.white
                                            : dots[dIdx],
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }
}

// ── Mode B: Pekan Akademik Hero & Week Strip ──────────────────────────────────

class _WeekHeroAndStrip extends StatelessWidget {
  const _WeekHeroAndStrip({
    required this.selectedDay,
    required this.tasks,
    required this.weekdays,
    required this.onDaySelected,
    required this.onShowMonth,
    required this.onStatTap,
  });

  final DateTime selectedDay;
  final List<Task> tasks;
  final List<String> weekdays;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onShowMonth;
  final ValueChanged<int> onStatTap;

  @override
  Widget build(BuildContext context) {
    final start = _weekStartFor(selectedDay);
    final days = List.generate(7, (i) => start.add(Duration(days: i)));
    final weekTasks = _tasksInWeek(tasks, selectedDay);

    final lectureCount =
        weekTasks.where((t) => t.taskType == TaskType.lecture).length;
    final activeTaskCount = weekTasks
        .where(
          (t) =>
              t.taskType != TaskType.lecture &&
              t.status != TaskStatus.completed &&
              t.status != TaskStatus.cancelled,
        )
        .length;

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.plannerBlue,
                AppColors.plannerIndigo,
                AppColors.plannerViolet,
              ],
              stops: [0.0, 0.55, 1.0],
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.rgbaIndigoShadow28,
                offset: Offset(0, 12),
                blurRadius: 28,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                Positioned(
                  top: -30,
                  right: -30,
                  child: IgnorePointer(
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.rgbaWhite25,
                            AppColors.rgbaWhite0,
                          ],
                          stops: [0.0, 0.7],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.rgbaWhite18,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.mintGlow,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'PEKAN AKADEMIK',
                              style: AppTypography.caption.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Atur Alur Belajarmu',
                        style: AppTypography.h2.copyWith(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                          color: AppColors.white,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _safeFormat('EEEE, d MMMM yyyy', selectedDay),
                        style: AppTypography.caption.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _HeroStatBox(
                              count: '$lectureCount',
                              label: 'Kelas',
                              onTap: () => onStatTap(0),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _HeroStatBox(
                              count: '$activeTaskCount',
                              label: 'Tugas',
                              avoidPlainTextFinder: true,
                              onTap: () => onStatTap(2),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Minggu ini',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onShowMonth,
                    child: Text(
                      'Lihat Semua ›',
                      style: AppTypography.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: List.generate(7, (i) {
                final d = days[i];
                final active = _sameDay(d, selectedDay);
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                    child: GestureDetector(
                      onTap: () => onDaySelected(d),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 2,
                        ),
                        decoration: BoxDecoration(
                          gradient: active
                              ? const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primaryBlue,
                                    AppColors.indigoSoft,
                                  ],
                                )
                              : null,
                          color: active ? null : AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: active
                              ? null
                              : Border.all(
                                  color: AppColors.rgbaSoftBorder90,
                                ),
                          boxShadow: active
                              ? const [
                                  BoxShadow(
                                    color: AppColors.rgbaHeroBlueAlt35,
                                    offset: Offset(0, 6),
                                    blurRadius: 14,
                                  ),
                                ]
                              : const [
                                  BoxShadow(
                                    color: AppColors.rgbaShadowBlue04,
                                    offset: Offset(0, 2),
                                    blurRadius: 6,
                                  ),
                                ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              weekdays[i].toUpperCase(),
                              style: AppTypography.caption.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                                color: active
                                    ? AppColors.white.withValues(alpha: 0.85)
                                    : AppColors.slatePeriwinkle,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${d.day}',
                              style: AppTypography.label.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: active
                                    ? AppColors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroStatBox extends StatelessWidget {
  const _HeroStatBox({
    required this.count,
    required this.label,
    required this.onTap,
    this.avoidPlainTextFinder = false,
  });

  final String count;
  final String label;
  final VoidCallback onTap;
  final bool avoidPlainTextFinder;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTypography.caption.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: AppColors.white.withValues(alpha: 0.85),
    );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.rgbaWhite16,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.rgbaWhite25,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              count,
              style: AppTypography.h2.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                height: 1.1,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 2),
            if (avoidPlainTextFinder)
              Text.rich(TextSpan(text: label), style: labelStyle)
            else
              Text(label, style: labelStyle),
          ],
        ),
      ),
    );
  }
}

// ── Category Filter & Segmented Tabs ──────────────────────────────────────────

class _CategoryFilterRow extends StatelessWidget {
  const _CategoryFilterRow({required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Obx(() {
        final selected = controller.selectedCategoryId.value;
        return ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _CatChip(
              label: 'Semua Kategori',
              selected: selected == null,
              onTap: () => controller.selectedCategoryId.value = null,
            ),
            for (final cat in controller.categories) ...[
              const SizedBox(width: 8),
              _CatChip(
                label: cat.name,
                selected: selected == cat.id,
                onTap: () => controller.selectedCategoryId.value = cat.id,
              ),
            ],
          ],
        );
      }),
    );
  }
}

class _CatChip extends StatelessWidget {
  const _CatChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTint : AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.primaryDark : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({required this.activeTab, required this.onChanged});

  final int activeTab;
  final ValueChanged<int> onChanged;

  static const _tabs = ['Lini Masa', 'Batas Waktu', 'Tugas'];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceBorderSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: List.generate(_tabs.length, (i) {
          final active = activeTab == i;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    color: active ? AppColors.white : AppColors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: active
                        ? const [
                            BoxShadow(
                              color: AppColors.rgbaSlateBlue12,
                              offset: Offset(0, 3),
                              blurRadius: 8,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    _tabs[i],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.chipLabel.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: active
                          ? AppColors.inkSlate
                          : AppColors.slateMuted,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Tab 0: Lini Masa ──────────────────────────────────────────────────────────

class _TimelineTab extends StatelessWidget {
  const _TimelineTab({
    required this.tasks,
    required this.selectedDay,
    required this.isWeekMode,
  });

  final List<Task> tasks;
  final DateTime selectedDay;
  final bool isWeekMode;

  @override
  Widget build(BuildContext context) {
    final scheduled = <Task>[];
    final unscheduled = <Task>[];

    for (final t in tasks) {
      final anchor = (t.scheduledStart ?? t.deadline)?.toLocal();
      if (anchor == null) {
        unscheduled.add(t);
      } else if (!isWeekMode || _sameDay(anchor, selectedDay)) {
        scheduled.add(t);
      }
    }

    scheduled.sort((a, b) {
      final da = (a.scheduledStart ?? a.deadline)!.toLocal();
      final db = (b.scheduledStart ?? b.deadline)!.toLocal();
      return da.compareTo(db);
    });

    if (scheduled.isEmpty && unscheduled.isEmpty) {
      return const _EmptyPlannerCard(
        message: 'Belum ada agenda pada tampilan ini.',
      );
    }

    final grouped = <String, List<Task>>{};
    for (final t in scheduled) {
      final d = (t.scheduledStart ?? t.deadline)!.toLocal();
      final key = DateFormat('yyyy-MM-dd').format(d);
      grouped.putIfAbsent(key, () => []).add(t);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in grouped.entries) ...[
          _DateSectionHeader(date: DateTime.parse(entry.key)),
          const SizedBox(height: 10),
          for (var i = 0; i < entry.value.length; i++) ...[
            _TimelineItemRow(
              task: entry.value[i],
              isLast: i == entry.value.length - 1,
            ),
            if (i < entry.value.length - 1) const SizedBox(height: 12),
          ],
          const SizedBox(height: 16),
        ],
        if (unscheduled.isNotEmpty) ...[
          Text(
            'TANPA TENGGAT',
            style: AppTypography.sectionLabel.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < unscheduled.length; i++) ...[
            _TimelineItemRow(
              task: unscheduled[i],
              isLast: i == unscheduled.length - 1,
            ),
            if (i < unscheduled.length - 1) const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

class _TimelineItemRow extends StatelessWidget {
  const _TimelineItemRow({required this.task, required this.isLast});

  final Task task;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final anchor = (task.scheduledStart ?? task.deadline)?.toLocal();
    final timeStr = anchor != null ? _safeFormat('HH:mm', anchor) : '--:--';
    final isDone = task.status == TaskStatus.completed;
    final isUrgent =
        !isDone &&
        (task.priority == TaskPriority.urgent ||
            task.taskType == TaskType.exam);

    final dotColor = isDone
        ? AppColors.emerald
        : isUrgent
            ? AppColors.alertRed
            : task.taskType == TaskType.lecture
                ? AppColors.skyBlueBright
                : AppColors.violet500;

    final overlineLabel = isDone
        ? 'SELESAI'
        : task.taskType == TaskType.task
            ? 'PENUGASAN'
            : task.taskType.label.toUpperCase();
    final (overlineBg, overlineFg) = isDone
        ? (AppColors.emerald100, AppColors.emeraldDark)
        : isUrgent
            ? (AppColors.alertRed12, AppColors.alertRed)
            : task.taskType == TaskType.exam
                ? (AppColors.amber100, AppColors.amber600)
                : (AppColors.transparent, AppColors.cornflowerBlue);

    final meta = _timelineMeta(task);
    final tags = _timelineTags(task);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 38,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                timeStr,
                textAlign: TextAlign.right,
                style: AppTypography.caption.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slatePeriwinkle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 14,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 1.5,
                        margin: const EdgeInsets.only(top: 4),
                        color: AppColors.rgbaIceBorder60,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () => _openDetail(task),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.rgbaIndigo08,
                      offset: Offset(0, 3),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 11,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      border: Border(
                        left: BorderSide(color: AppColors.violet400, width: 5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: overlineBg == AppColors.transparent
                              ? EdgeInsets.zero
                              : const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                          decoration: overlineBg == AppColors.transparent
                              ? null
                              : BoxDecoration(
                                  color: overlineBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                          child: Text(
                            overlineLabel,
                            style: AppTypography.caption.copyWith(
                              fontSize: 9,
                              fontWeight: isUrgent
                                  ? FontWeight.w800
                                  : FontWeight.w700,
                              letterSpacing: 0.54,
                              color: overlineFg,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          task.title,
                          style: AppTypography.cardTitle.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                            color: isDone
                                ? AppColors.textMuted
                                : AppColors.textPrimary,
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        if (meta != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            meta,
                            style: AppTypography.caption.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                              color: AppColors.slatePeriwinkle,
                            ),
                          ),
                        ],
                        if (tags.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 5,
                            runSpacing: 4,
                            children: [
                              for (final tag in tags)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tag.$2,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    tag.$1,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: tag.$3,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _timelineMeta(Task task) {
    final parts = <String>[];
    final start = task.scheduledStart?.toLocal();
    final end = task.scheduledEnd?.toLocal();
    final dl = task.deadline?.toLocal();

    if (start != null && end != null) {
      parts.add(
        '${_safeFormat('HH:mm', start)}–${_safeFormat('HH:mm', end)}',
      );
    } else if (dl != null) {
      parts.add('Tenggat Waktu');
    } else if (task.courseName != null && task.courseName!.trim().isNotEmpty) {
      parts.add(task.courseName!.trim());
    }

    if (task.locationDetail != null && task.locationDetail!.trim().isNotEmpty) {
      parts.add(task.locationDetail!.trim());
    } else if (task.locationChannel != null) {
      parts.add(task.locationChannel!.label);
    }
    if (task.lecturer != null && task.lecturer!.trim().isNotEmpty) {
      parts.add(task.lecturer!.trim());
    }
    return parts.isEmpty ? null : parts.join(' · ');
  }

  List<(String, Color, Color)> _timelineTags(Task task) {
    final out = <(String, Color, Color)>[];
    if (task.status == TaskStatus.completed) {
      out.add(
        (
          'Berhasil ✓',
          AppColors.emerald100,
          AppColors.emerald800,
        ),
      );
      return out;
    }
    if (task.courseName != null && task.courseName!.trim().isNotEmpty) {
      out.add(
        (
          task.courseName!.trim(),
          AppColors.rgbaSkyBright12,
          AppColors.cornflowerBlue,
        ),
      );
    }
    if (task.priority == TaskPriority.urgent) {
      out.add(
        (
          'Mendesak',
          AppColors.rgbaAlertRed14,
          AppColors.alertRed,
        ),
      );
    } else {
      out.add(
        (
          task.locationChannel?.label ?? task.priority.label,
          AppColors.rgbaViolet400Alpha12,
          AppColors.primaryViolet,
        ),
      );
    }
    return out;
  }
}

class _DateSectionHeader extends StatelessWidget {
  const _DateSectionHeader({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final isToday = _sameDay(date, DateTime.now());
    final label = _safeFormat('EEEE, d MMM', date).toUpperCase();
    return Text(
      isToday ? '$label — HARI INI' : label,
      style: AppTypography.sectionLabel.copyWith(
        fontSize: 11.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
        color: isToday ? AppColors.deepBlue : AppColors.textMuted,
      ),
    );
  }
}

// ── Tab 1: Batas Waktu ────────────────────────────────────────────────────────

class _DeadlinesTab extends StatelessWidget {
  const _DeadlinesTab({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekEnd = todayStart.add(const Duration(days: 7));

    final urgentToday = <Task>[];
    final thisWeek = <Task>[];
    final completed = <Task>[];

    for (final t in tasks) {
      if (t.status == TaskStatus.completed) {
        completed.add(t);
        continue;
      }
      if (t.status == TaskStatus.cancelled) continue;
      final dl = t.deadline?.toLocal();
      if (dl == null) continue;
      final day = DateTime(dl.year, dl.month, dl.day);
      if (!day.isAfter(todayStart)) {
        urgentToday.add(t);
      } else if (day.isBefore(weekEnd)) {
        thisWeek.add(t);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TaskSummaryCard(
          tasks: tasks,
          tipEmoji: '💡',
          tipText: 'Gunakan Pomodoro untuk menyelesaikan tugas mendesak dan '
              'fokus pada 1 tugas per sesi.',
        ),
        const SizedBox(height: 16),
        if (urgentToday.isNotEmpty) ...[
          const _PlannerSectionHeader(
            label: 'Mendesak — Tenggat Malam Ini',
            emoji: '⚠️',
            urgent: true,
          ),
          const SizedBox(height: 10),
          for (final t in urgentToday) ...[
            _PlannerTaskCard(
              task: t,
              variant: _TaskCardVariant.deadlineUrgent,
              primaryLabel: 'Konfirmasi',
              onPrimaryAction: () => Get.toNamed<void>(
                Routes.plannerConfirm.replaceFirst(':id', t.id),
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
        ],
        if (thisWeek.isNotEmpty) ...[
          const _PlannerSectionHeader(label: 'Minggu Ini'),
          const SizedBox(height: 10),
          for (final t in thisWeek) ...[
            _PlannerTaskCard(
              task: t,
              variant: _TaskCardVariant.deadlineWeek,
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
        ],
        if (completed.isNotEmpty) ...[
          const _PlannerSectionHeader(label: 'Selesai'),
          const SizedBox(height: 10),
          for (final t in completed) ...[
            _PlannerTaskCard(
              task: t,
              variant: _TaskCardVariant.completed,
            ),
            const SizedBox(height: 12),
          ],
        ],
        if (urgentToday.isEmpty && thisWeek.isEmpty && completed.isEmpty)
          const _EmptyPlannerCard(
            message: 'Tidak ada tugas dengan batas waktu mendatang.',
          ),
      ],
    );
  }
}

// ── Tab 2: Tugas ──────────────────────────────────────────────────────────────

class _TasksTab extends StatelessWidget {
  const _TasksTab({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final onlyTasks =
        tasks.where((t) => t.taskType != TaskType.lecture).toList();
    final urgent = onlyTasks
        .where(
          (t) =>
              t.status == TaskStatus.pending &&
              (t.priority == TaskPriority.urgent ||
                  t.priority == TaskPriority.high),
        )
        .toList();
    final inProgress = onlyTasks
        .where(
          (t) =>
              t.status == TaskStatus.inProgress ||
              (t.status == TaskStatus.pending &&
                  t.priority != TaskPriority.urgent &&
                  t.priority != TaskPriority.high),
        )
        .toList();
    final completed =
        onlyTasks.where((t) => t.status == TaskStatus.completed).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TaskSummaryCard(
          tasks: onlyTasks,
          tipEmoji: '⏱️',
          tipText: 'Mulai Fokus untuk sesi Pomodoro: 25 menit fokus, '
              '5 menit istirahat.',
        ),
        const SizedBox(height: 16),
        if (urgent.isNotEmpty) ...[
          const _PlannerSectionHeader(
            label: 'Mendesak — Jatuh Tempo Hari Ini',
            urgent: true,
          ),
          const SizedBox(height: 10),
          for (final t in urgent) ...[
            _PlannerTaskCard(
              task: t,
              variant: _TaskCardVariant.taskUrgent,
              secondaryLabel: 'Nanti',
              onSecondaryAction: () => Get.toNamed<void>(
                Routes.plannerSnooze.replaceFirst(':id', t.id),
              ),
              primaryLabel: 'Mulai Fokus',
              onPrimaryAction: () => Get.toNamed<void>(
                Routes.pomodoro,
                arguments: {'task': t},
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
        ],
        if (inProgress.isNotEmpty) ...[
          const _PlannerSectionHeader(label: 'Sedang Berlangsung'),
          const SizedBox(height: 10),
          for (final t in inProgress) ...[
            _PlannerTaskCard(
              task: t,
              variant: _TaskCardVariant.taskOngoing,
              primaryLabel: 'Lanjutkan Fokus',
              onPrimaryAction: () => Get.toNamed<void>(
                Routes.pomodoro,
                arguments: {'task': t},
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
        ],
        if (completed.isNotEmpty) ...[
          const _PlannerSectionHeader(label: 'Selesai'),
          const SizedBox(height: 10),
          for (final t in completed) ...[
            _PlannerTaskCard(
              task: t,
              variant: _TaskCardVariant.completed,
            ),
            const SizedBox(height: 12),
          ],
        ],
        if (urgent.isEmpty && inProgress.isEmpty && completed.isEmpty)
          const _EmptyPlannerCard(
            message: 'Belum ada tugas. Ketuk tombol + untuk menambahkan.',
          ),
      ],
    );
  }
}

// ── Shared Ringkasan Tugas & Section Headers & Task Cards ─────────────────────

class _TaskSummaryCard extends StatelessWidget {
  const _TaskSummaryCard({
    required this.tasks,
    required this.tipEmoji,
    required this.tipText,
  });

  final List<Task> tasks;
  final String tipEmoji;
  final String tipText;

  @override
  Widget build(BuildContext context) {
    final done = tasks.where((t) => t.status == TaskStatus.completed).length;
    final pending = tasks
        .where(
          (t) =>
              t.status != TaskStatus.completed &&
              t.status != TaskStatus.cancelled,
        )
        .length;

    return GestureDetector(
      onTap: () => Get.toNamed<void>(Routes.stats),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.rgbaFrostBorder90,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.rgbaCoolBlue05,
              offset: Offset(0, 4),
              blurRadius: 14,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Ringkasan Tugas',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Dalam daftar ini →',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slatePeriwinkle,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mintWash,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.rgbaEmerald20,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selesai',
                          style: AppTypography.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.emeraldDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$done',
                          style: AppTypography.h2.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            color: AppColors.emerald800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bluePale,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.rgbaPlannerBlue20,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Belum Selesai',
                          style: AppTypography.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$pending',
                          style: AppTypography.h2.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            color: AppColors.blue900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceInput,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tipEmoji,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tipText,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11.5,
                        height: 1.45,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlannerSectionHeader extends StatelessWidget {
  const _PlannerSectionHeader({
    required this.label,
    this.emoji,
    this.urgent = false,
  });

  final String label;
  final String? emoji;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          if (emoji != null) ...[
            Text(emoji!, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              label.toUpperCase(),
              style: AppTypography.sectionLabel.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: urgent
                    ? AppColors.red600
                    : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _TaskCardVariant {
  deadlineUrgent,
  deadlineWeek,
  taskUrgent,
  taskOngoing,
  completed,
}

class _PlannerTaskCard extends StatelessWidget {
  const _PlannerTaskCard({
    required this.task,
    required this.variant,
    this.primaryLabel,
    this.onPrimaryAction,
    this.secondaryLabel,
    this.onSecondaryAction,
  });

  final Task task;
  final _TaskCardVariant variant;
  final String? primaryLabel;
  final VoidCallback? onPrimaryAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final isDone = variant == _TaskCardVariant.completed;
    final leftBorderColor = switch (variant) {
      _TaskCardVariant.deadlineUrgent ||
      _TaskCardVariant.taskUrgent =>
        AppColors.red500,
      _TaskCardVariant.deadlineWeek ||
      _TaskCardVariant.taskOngoing =>
        AppColors.warning,
      _TaskCardVariant.completed => AppColors.emerald,
    };

    final (iconBg, iconFg, iconData) = _iconSpec();
    final (badgeText, badgeBg, badgeFg) = _badgeSpec();
    final courseLabel = _courseLecturerLabel();
    final meta = _metaLine();

    return GestureDetector(
      onTap: () => _openDetail(task),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.rgbaFrostBorder95,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.rgbaCoolBlue05,
              offset: Offset(0, 4),
              blurRadius: 14,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border(
                left: BorderSide(color: leftBorderColor, width: 4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(iconData, size: 15, color: iconFg),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        courseLabel,
                        style: AppTypography.caption.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                          color: AppColors.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badgeText,
                        style: AppTypography.caption.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                          color: badgeFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  task.title,
                  style: AppTypography.cardTitle.copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: isDone
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (meta != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    meta,
                    style: AppTypography.caption.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
                if (primaryLabel != null && onPrimaryAction != null) ...[
                  const SizedBox(height: 10),
                  _buildActions(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions() {
    final isConfirm = variant == _TaskCardVariant.deadlineUrgent;
    final gradient = isConfirm
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.azureBlue, AppColors.violetVivid],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryBlue, AppColors.indigoBright],
          );
    final shadowColor = isConfirm
        ? AppColors.rgbaIrisGlow28
        : AppColors.rgbaHeroBlueAlt30;

    final primaryButton = GestureDetector(
      onTap: onPrimaryAction,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: isConfirm ? 10 : 9,
          horizontal: 12,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              offset: const Offset(0, 4),
              blurRadius: isConfirm ? 12 : 10,
            ),
          ],
        ),
        child: Text(
          primaryLabel!,
          style: AppTypography.button.copyWith(
            fontSize: isConfirm ? 13 : 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
      ),
    );

    if (secondaryLabel == null || onSecondaryAction == null) {
      return SizedBox(width: double.infinity, child: primaryButton);
    }

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onSecondaryAction,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.slate100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                secondaryLabel!,
                style: AppTypography.buttonSecondary.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate600,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: primaryButton),
      ],
    );
  }

  (Color, Color, IconData) _iconSpec() {
    if (variant == _TaskCardVariant.completed) {
      return (
        AppColors.rgbaTeal12,
        AppColors.teal600,
        LucideIcons.check,
      );
    }
    if (task.taskType == TaskType.exam ||
        task.priority == TaskPriority.urgent) {
      return (
        AppColors.rgbaViolet500Alpha12,
        AppColors.violet600,
        LucideIcons.sparkles,
      );
    }
    if (task.taskType == TaskType.project) {
      return (
        AppColors.rgbaTeal12,
        AppColors.teal600,
        LucideIcons.fileText,
      );
    }
    return (
      AppColors.rgbaBlue12,
      AppColors.webLink,
      LucideIcons.database,
    );
  }

  (String, Color, Color) _badgeSpec() {
    switch (variant) {
      case _TaskCardVariant.completed:
        return (
          'Selesai ✓',
          AppColors.emerald100,
          AppColors.emeraldDark,
        );
      case _TaskCardVariant.deadlineUrgent:
        return (
          'Malam ini',
          AppColors.red100,
          AppColors.red600,
        );
      case _TaskCardVariant.taskUrgent:
        return (
          'Mendesak',
          AppColors.red100,
          AppColors.red600,
        );
      case _TaskCardVariant.deadlineWeek:
        final dl = task.deadline?.toLocal();
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final diff = dl != null
            ? DateTime(dl.year, dl.month, dl.day).difference(today).inDays
            : 1;
        final text = diff <= 0 ? 'Hari ini' : '$diff Hari';
        return (
          text,
          AppColors.amber100,
          AppColors.amber700,
        );
      case _TaskCardVariant.taskOngoing:
        return (
          'Sedang',
          AppColors.amber100,
          AppColors.amber700,
        );
    }
  }

  String _courseLecturerLabel() {
    final parts = <String>[
      if (task.courseName != null && task.courseName!.trim().isNotEmpty)
        task.courseName!.trim(),
      if (task.lecturer != null && task.lecturer!.trim().isNotEmpty)
        task.lecturer!.trim(),
    ];
    if (parts.isEmpty) return task.taskType.label.toUpperCase();
    return parts.join(' · ').toUpperCase();
  }

  String? _metaLine() {
    final parts = <String>[];
    final anchor = (task.deadline ?? task.scheduledStart)?.toLocal();
    if (anchor != null) {
      final now = DateTime.now();
      if (_sameDay(anchor, now)) {
        parts.add(
          variant == _TaskCardVariant.deadlineUrgent
              ? 'Tenggat Waktu: ${_safeFormat('HH:mm', anchor)}'
              : 'Hari ini · ${_safeFormat('HH:mm', anchor)}',
        );
      } else {
        parts.add(_safeFormat('EEE, d MMM · HH:mm', anchor));
      }
    }
    if (task.locationDetail != null && task.locationDetail!.trim().isNotEmpty) {
      parts.add(task.locationDetail!.trim());
    } else if (task.locationChannel != null) {
      parts.add(task.locationChannel!.label);
    }
    if (parts.isEmpty &&
        task.lecturer != null &&
        task.lecturer!.trim().isNotEmpty) {
      parts.add('Dosen: ${task.lecturer!.trim()}');
    }
    return parts.isEmpty ? task.taskType.label : parts.join(' · ');
  }
}

class _EmptyPlannerCard extends StatelessWidget {
  const _EmptyPlannerCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        children: [
          const Icon(
            LucideIcons.calendarX2,
            size: 36,
            color: AppColors.textFaint,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.subtitle,
          ),
        ],
      ),
    );
  }
}

DateTime _weekStartFor(DateTime day) {
  final offset = day.weekday % 7;
  return DateTime(day.year, day.month, day.day)
      .subtract(Duration(days: offset));
}

List<Task> _tasksInWeek(List<Task> tasks, DateTime day) {
  final start = _weekStartFor(day);
  final end = start.add(const Duration(days: 6));
  return tasks.where((t) {
    final a = (t.scheduledStart ?? t.deadline)?.toLocal();
    if (a == null) return false;
    final d = DateTime(a.year, a.month, a.day);
    return !d.isBefore(start) && !d.isAfter(end);
  }).toList();
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

void _openDetail(Task task) {
  Get.toNamed<void>(Routes.plannerDetail.replaceFirst(':id', task.id));
}
