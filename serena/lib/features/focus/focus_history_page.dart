// ignore_for_file: public_member_api_docs
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/focus_session.dart';

/// Laporan Fokus: ringkasan metrik, grafik fl_chart (Harian/Mingguan/Bulanan),
/// serta daftar riwayat sesi lengkap dengan aksi hapus.
class FocusHistoryPage extends StatefulWidget {
  const FocusHistoryPage({super.key});

  @override
  State<FocusHistoryPage> createState() => _FocusHistoryPageState();
}

class _FocusHistoryPageState extends State<FocusHistoryPage> {
  int _period = 0; // 0=Harian, 1=Mingguan, 2=Bulanan

  static const _periods = ['Harian', 'Mingguan', 'Bulanan'];

  @override
  void initState() {
    super.initState();
    Get.find<FocusController>().fetchSessions(limit: null);
  }

  String? _taskTitleFor(String? taskId) {
    if (taskId == null || !Get.isRegistered<TaskController>()) return null;
    for (final t in Get.find<TaskController>().tasks) {
      if (t.id == taskId) return t.title;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FocusController>();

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
                        'Laporan Fokus',
                        style: AppTypography.h2.copyWith(fontSize: 20),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (c.isLoading.value && c.sessions.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final sessions = c.sessions.toList();
                  final completed = sessions
                      .where((s) => s.status == FocusStatus.completed)
                      .toList();
                  final totalMinutes = completed.fold<int>(
                    0,
                    (sum, s) => sum + (s.actualMinutes ?? s.plannedMinutes),
                  );
                  final avgMinutes = completed.isEmpty
                      ? 0
                      : (totalMinutes / completed.length).round();

                  return RefreshIndicator(
                    onRefresh: () => c.fetchSessions(limit: null),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _SummaryBox(
                                label: 'Total Fokus',
                                value: _formatMinutes(totalMinutes),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SummaryBox(
                                label: 'Sesi Selesai',
                                value: '${completed.length}',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SummaryBox(
                                label: 'Rata-rata',
                                value: '${avgMinutes}m',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildChartCard(sessions),
                        const SizedBox(height: 18),
                        Text('RIWAYAT SESI', style: AppTypography.sectionLabel),
                        const SizedBox(height: 10),
                        if (sessions.isEmpty)
                          AppCard(
                            padding: const EdgeInsets.symmetric(
                              vertical: 28,
                              horizontal: 16,
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  LucideIcons.timer,
                                  size: 34,
                                  color: AppColors.textFaint,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Belum ada sesi fokus tercatat.',
                                  style: AppTypography.subtitle,
                                ),
                              ],
                            ),
                          )
                        else
                          for (final s in sessions) ...[
                            _SessionReportCard(
                              session: s,
                              taskTitle: _taskTitleFor(s.taskId),
                              onDelete: () => c.deleteSession(s.id),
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

  Widget _buildChartCard(List<FocusSession> sessions) {
    final buckets = _buildBuckets(sessions);
    final maxY = buckets.fold<double>(
      10,
      (m, b) => b.minutes > m ? b.minutes.toDouble() : m,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Tren Durasi Fokus', style: AppTypography.cardTitle),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_periods.length, (i) {
              final active = _period == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _period = i),
                  child: Container(
                    margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: active ? AppColors.primaryGradient : null,
                      color: active ? null : AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _periods[i],
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: active ? AppColors.white : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 170,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY * 1.2,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= buckets.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            buckets[idx].label,
                            style: AppTypography.caption.copyWith(fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(buckets.length, (i) {
                  final isLatest = i == buckets.length - 1;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: buckets[i].minutes.toDouble(),
                        width: 18,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        gradient: isLatest
                            ? AppColors.primaryGradient
                            : const LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [AppColors.violet300, AppColors.violet400],
                              ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<({String label, int minutes})> _buildBuckets(
    List<FocusSession> sessions,
  ) {
    final now = DateTime.now();
    if (_period == 0) {
      return List.generate(7, (i) {
        final day = DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: 6 - i));
        final mins = sessions
            .where((s) {
              final d = s.startedAt.toLocal();
              return d.year == day.year &&
                  d.month == day.month &&
                  d.day == day.day;
            })
            .fold<int>(0, (sum, s) => sum + (s.actualMinutes ?? 0));
        return (label: DateFormat('E').format(day), minutes: mins);
      });
    }
    if (_period == 1) {
      return List.generate(4, (i) {
        final end = DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: (3 - i) * 7));
        final start = end.subtract(const Duration(days: 6));
        final mins = sessions.where((s) {
          final d = s.startedAt.toLocal();
          final dd = DateTime(d.year, d.month, d.day);
          return !dd.isBefore(start) && !dd.isAfter(end);
        }).fold<int>(0, (sum, s) => sum + (s.actualMinutes ?? 0));
        return (label: 'M${i + 1}', minutes: mins);
      });
    }
    return List.generate(6, (i) {
      final monthDate = DateTime(now.year, now.month - (5 - i));
      final mins = sessions.where((s) {
        final d = s.startedAt.toLocal();
        return d.year == monthDate.year && d.month == monthDate.month;
      }).fold<int>(0, (sum, s) => sum + (s.actualMinutes ?? 0));
      return (label: DateFormat('MMM').format(monthDate), minutes: mins);
    });
  }

  String _formatMinutes(int mins) {
    if (mins >= 60) {
      return '${mins ~/ 60}j ${mins % 60}m';
    }
    return '${mins}m';
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTypography.statBig.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _SessionReportCard extends StatelessWidget {
  const _SessionReportCard({
    required this.session,
    required this.taskTitle,
    required this.onDelete,
  });

  final FocusSession session;
  final String? taskTitle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isCompleted = session.status == FocusStatus.completed;
    final mins = session.actualMinutes ?? session.plannedMinutes;

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconTile(
            background: isCompleted ? AppColors.tileGreen : AppColors.tileRed,
            child: Icon(
              isCompleted ? LucideIcons.checkCircle2 : LucideIcons.xCircle,
              size: 20,
              color: isCompleted ? AppColors.accentDark : AppColors.danger,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        session.mode.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.fieldValue.copyWith(fontSize: 14.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? AppColors.okPill
                            : AppColors.dangerTint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isCompleted ? 'Selesai' : 'Dibatalkan',
                        style: AppTypography.caption.copyWith(
                          color: isCompleted
                              ? AppColors.okPillText
                              : AppColors.dangerDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (taskTitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    taskTitle!,
                    style: AppTypography.label.copyWith(
                      fontSize: 12.5,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  '${DateFormat('dd MMM yyyy, HH:mm').format(session.startedAt)} · '
                  '$mins/${session.plannedMinutes} mnt',
                  style: AppTypography.subtitle.copyWith(fontSize: 12),
                ),
                if (session.soundscape != null ||
                    session.focusShieldEnabled) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    children: [
                      if (session.soundscape != null)
                        Text(
                          '🎧 ${session.soundscape}',
                          style: AppTypography.caption,
                        ),
                      if (session.focusShieldEnabled)
                        Text('🛡️ Focus Shield', style: AppTypography.caption),
                    ],
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              LucideIcons.trash2,
              size: 18,
              color: AppColors.textMuted,
            ),
            tooltip: 'Hapus sesi',
          ),
        ],
      ),
    );
  }
}
