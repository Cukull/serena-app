import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/task.dart';

String _safeFormatMonth(DateTime date) {
  try {
    return DateFormat('MMMM yyyy', 'id').format(date);
  } catch (_) {
    try {
      return DateFormat('MMMM yyyy', 'id_ID').format(date);
    } catch (_) {
      return DateFormat('MMMM yyyy').format(date);
    }
  }
}

/// Bottom sheet pemilih tanggal bergaya kalender Serena (`PlannerPage`).
Future<DateTime?> showSerenaDatePicker(
  BuildContext context, {
  DateTime? initialDate,
  List<Task> existingTasks = const [],
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    barrierColor: AppColors.ink45,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    builder: (sheetContext) => _SerenaCalendarSheet(
      initialDate: initialDate ?? DateTime.now(),
      existingTasks: existingTasks,
    ),
  );
}

/// TimePicker bertema palet warna Serena (`AppColors.primary`, `primaryTint`,
/// `surfaceSoft`, dan `textPrimary`) agar konsisten dengan kalender Serena.
Future<TimeOfDay?> showSerenaTimePicker(
  BuildContext context, {
  required TimeOfDay initialTime,
}) {
  return showTimePicker(
    context: context,
    initialTime: initialTime,
    helpText: 'PILIH JAM',
    cancelText: 'Batal',
    confirmText: 'Pilih',
    builder: (ctx, child) {
      final base = Theme.of(ctx);
      return Theme(
        data: base.copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            secondary: AppColors.secondary,
            onSecondary: AppColors.white,
            onSurface: AppColors.textPrimary,
          ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            dialBackgroundColor: AppColors.surfaceSoft,
            dialHandColor: AppColors.primary,
            dialTextColor: WidgetStateColor.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? AppColors.white
                  : AppColors.textPrimary,
            ),
            hourMinuteColor: WidgetStateColor.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? AppColors.primaryTint
                  : AppColors.surfaceSoft,
            ),
            hourMinuteTextColor: WidgetStateColor.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? AppColors.primaryDark
                  : AppColors.textPrimary,
            ),
            hourMinuteShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            dayPeriodColor: WidgetStateColor.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? AppColors.primaryTint
                  : AppColors.surfaceSoft,
            ),
            dayPeriodTextColor: WidgetStateColor.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? AppColors.primaryDark
                  : AppColors.textMuted,
            ),
            dayPeriodBorderSide: const BorderSide(color: AppColors.divider),
            entryModeIconColor: AppColors.primary,
            helpTextStyle: AppTypography.sectionLabel,
            cancelButtonStyle: TextButton.styleFrom(
              foregroundColor: AppColors.textMuted,
              textStyle: AppTypography.buttonSecondary,
            ),
            confirmButtonStyle: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: AppTypography.buttonSecondary,
            ),
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
  );
}

class _SerenaCalendarSheet extends StatefulWidget {
  const _SerenaCalendarSheet({
    required this.initialDate,
    required this.existingTasks,
  });

  final DateTime initialDate;
  final List<Task> existingTasks;

  @override
  State<_SerenaCalendarSheet> createState() => _SerenaCalendarSheetState();
}

class _SerenaCalendarSheetState extends State<_SerenaCalendarSheet> {
  static const _weekdays = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

  late DateTime _focusedMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final d = widget.initialDate;
    _selectedDay = DateTime(d.year, d.month, d.day);
    _focusedMonth = DateTime(d.year, d.month);
  }

  void _selectQuick(DateTime target) {
    final normalized = DateTime(target.year, target.month, target.day);
    setState(() {
      _selectedDay = normalized;
      _focusedMonth = DateTime(normalized.year, normalized.month);
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pilih Tanggal',
                    style: AppTypography.h3.copyWith(fontSize: 20),
                  ),
                ),
                AppCircleButton(
                  icon: Icons.close_rounded,
                  size: 40,
                  iconSize: 18,
                  background: AppColors.glassBadge,
                  semanticLabel: 'Tutup',
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickChip(
                  label: 'Hari ini',
                  selected: _sameDay(_selectedDay, today),
                  onTap: () => _selectQuick(today),
                ),
                _QuickChip(
                  label: 'Besok',
                  selected: _sameDay(_selectedDay, tomorrow),
                  onTap: () => _selectQuick(tomorrow),
                ),
                _QuickChip(
                  label: '+7 Hari',
                  selected: _sameDay(_selectedDay, nextWeek),
                  onTap: () => _selectQuick(nextWeek),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      AppCircleButton(
                        icon: Icons.chevron_left_rounded,
                        size: 36,
                        onTap: () => setState(() {
                          _focusedMonth = DateTime(
                            _focusedMonth.year,
                            _focusedMonth.month - 1,
                          );
                        }),
                        semanticLabel: 'Bulan sebelumnya',
                      ),
                      Expanded(
                        child: Text(
                          _safeFormatMonth(_focusedMonth),
                          textAlign: TextAlign.center,
                          style: AppTypography.label.copyWith(fontSize: 15),
                        ),
                      ),
                      AppCircleButton(
                        icon: Icons.chevron_right_rounded,
                        size: 36,
                        onTap: () => setState(() {
                          _focusedMonth = DateTime(
                            _focusedMonth.year,
                            _focusedMonth.month + 1,
                          );
                        }),
                        semanticLabel: 'Bulan berikutnya',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: _weekdays
                        .map(
                          (d) => Expanded(
                            child: Text(
                              d,
                              textAlign: TextAlign.center,
                              style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  _buildGrid(today),
                ],
              ),
            ),
            const SizedBox(height: 18),
            AppFilledButton(
              label: 'Pilih Tanggal',
              onTap: () => Navigator.of(context).pop(_selectedDay),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(DateTime today) {
    final firstDay = DateTime(_focusedMonth.year, _focusedMonth.month);
    final lastDay = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0);
    final startOffset = firstDay.weekday % 7;
    final totalCells = startOffset + lastDay.day;
    final rows = (totalCells / 7).ceil();

    final dayDots = <int, List<Color>>{};
    for (final t in widget.existingTasks) {
      final anchor = (t.scheduledStart ?? t.deadline)?.toLocal();
      if (anchor != null &&
          anchor.year == _focusedMonth.year &&
          anchor.month == _focusedMonth.month) {
        final c = t.status == TaskStatus.completed
            ? AppColors.success
            : t.taskType == TaskType.lecture
                ? AppColors.secondary
                : (t.priority == TaskPriority.urgent ||
                        t.taskType == TaskType.exam)
                    ? AppColors.danger
                    : AppColors.warning;
        dayDots.putIfAbsent(anchor.day, () => []);
        if (!dayDots[anchor.day]!.contains(c) &&
            dayDots[anchor.day]!.length < 3) {
          dayDots[anchor.day]!.add(c);
        }
      }
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: rows * 7,
      itemBuilder: (context, i) {
        final dayNum = i - startOffset + 1;
        if (dayNum < 1 || dayNum > lastDay.day) return const SizedBox();
        final date = DateTime(_focusedMonth.year, _focusedMonth.month, dayNum);
        final isSelected = _sameDay(date, _selectedDay);
        final isToday = _sameDay(date, today);
        final dots = dayDots[dayNum] ?? const [];

        return GestureDetector(
          onTap: () => setState(() => _selectedDay = date),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: isSelected ? AppColors.primaryGradient : null,
              color: isToday && !isSelected ? AppColors.primaryTint : null,
              shape: BoxShape.circle,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$dayNum',
                  style: AppTypography.label.copyWith(
                    fontSize: 13,
                    color: isSelected
                        ? AppColors.white
                        : isToday
                            ? AppColors.primary
                            : AppColors.textPrimary,
                    fontWeight: isSelected || isToday
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                if (dots.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final c in dots)
                        Container(
                          width: 4,
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.white : c,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTint : AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.chipLabel.copyWith(
            fontSize: 12.5,
            color: selected ? AppColors.primaryDark : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
