// ignore_for_file: public_member_api_docs
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/utils/streak_calculator.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/focus_session.dart';
import 'package:serena/models/task.dart';

/// Halaman Statistik Belajar — tab Harian/Mingguan/Bulanan, filter metrik,
/// `fl_chart` `BarChart`, highlights, dan insight dinamis (`statistik-view`).
class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  _Period _period = _Period.daily;
  int _filter = 0; // 0=tersisa, 1=fokus, 2=selesai

  static const _filters = [
    (label: 'Tugas tersisa', icon: LucideIcons.checkSquare),
    (label: 'Waktu fokus', icon: LucideIcons.clock),
    (label: 'Selesai', icon: LucideIcons.checkCircle2),
  ];

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is Map) {
      if (args['metric'] is String) {
        _filter = switch (args['metric']) {
          'focus' => 1,
          'done' => 2,
          _ => 0,
        };
      }
      if (args['period'] is String) {
        _period = switch (args['period']) {
          'mingguan' => _Period.weekly,
          'bulanan' => _Period.monthly,
          _ => _Period.daily,
        };
      }
    }
    _fetchData();
  }

  Future<void> _fetchData() async {
    final sixMonthsAgo = DateTime.now().subtract(const Duration(days: 185));
    await Future.wait([
      if (Get.isRegistered<FocusController>())
        Get.find<FocusController>().fetchSessions(
          limit: null,
          from: sixMonthsAgo,
        ),
      if (Get.isRegistered<TaskController>())
        Get.find<TaskController>().fetchTasks(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final hasTasks = Get.isRegistered<TaskController>();
    final hasFocus = Get.isRegistered<FocusController>();

    return SerenaBackground(
      child: Scaffold(
        backgroundColor: AppColors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: Obx(() {
                  final tasks = hasTasks
                      ? Get.find<TaskController>().tasks.toList()
                      : <Task>[];
                  final sessions = hasFocus
                      ? Get.find<FocusController>().sessions.toList()
                      : <FocusSession>[];

                  return RefreshIndicator(
                    onRefresh: _fetchData,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                      children: [
                        _buildPeriodTabs(),
                        const SizedBox(height: 16),
                        _buildFilterRow(),
                        const SizedBox(height: 16),
                        _StatsContent(
                          period: _period,
                          filter: _filter,
                          tasks: tasks,
                          sessions: sessions,
                        ),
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

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Kembali',
            child: GestureDetector(
              onTap: () => Get.back<void>(),
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowBlue06,
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  LucideIcons.arrowLeft,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Statistik Belajar',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodTabs() {
    const periods = [
      (_Period.daily, 'Harian'),
      (_Period.weekly, 'Mingguan'),
      (_Period.monthly, 'Bulanan'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          for (var i = 0; i < periods.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _period = periods[i].$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: _period == periods[i].$1
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primaryBlue, AppColors.primaryPurple],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: _period == periods[i].$1
                        ? const [
                            BoxShadow(
                              color: AppColors.primary30,
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    periods[i].$2,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _period == periods[i].$1
                          ? AppColors.white
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    return Row(
      children: [
        for (var i = 0; i < _filters.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _filter = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 6,
                ),
                decoration: BoxDecoration(
                  color: _filter == i
                      ? AppColors.lavenderLight
                      : AppColors.white.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _filter == i
                        ? AppColors.primaryViolet
                        : AppColors.violet15,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Center(
                        child: Icon(
                          _filters[i].icon,
                          size: 18,
                          color: AppColors.primaryViolet,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _filters[i].label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _filter == i
                            ? AppColors.violetElectric
                            : AppColors.inkNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

enum _Period { daily, weekly, monthly }

class _StatsContent extends StatelessWidget {
  const _StatsContent({
    required this.period,
    required this.filter,
    required this.tasks,
    required this.sessions,
  });

  final _Period period;
  final int filter;
  final List<Task> tasks;
  final List<FocusSession> sessions;

  static const _monthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agt',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const _daysShort = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  List<_BarData> _buildBars() {
    final now = DateTime.now();
    return switch (period) {
      _Period.daily => List.generate(7, (i) {
          final d = now.subtract(Duration(days: 6 - i));
          return _BarData(
            label: _daysShort[(d.weekday - 1) % 7],
            value: _valueFor(d, d),
          );
        }),
      _Period.weekly => List.generate(6, (i) {
          final weekStart =
              now.subtract(Duration(days: now.weekday - 1 + (5 - i) * 7));
          final weekEnd = weekStart.add(const Duration(days: 6));
          final label =
              '${weekStart.day} ${_monthsShort[(weekStart.month - 1) % 12]}';
          return _BarData(
            label: label,
            value: _valueFor(weekStart, weekEnd),
          );
        }),
      _Period.monthly => List.generate(6, (i) {
          final m = DateTime(now.year, now.month - (5 - i));
          final start = DateTime(m.year, m.month);
          final end =
              DateTime(m.year, m.month + 1).subtract(const Duration(seconds: 1));
          return _BarData(
            label: _monthsShort[(m.month - 1) % 12],
            value: _valueFor(start, end),
          );
        }),
    };
  }

  double _valueFor(DateTime start, DateTime end) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day, 23, 59, 59);
    switch (filter) {
      case 0:
        return tasks
            .where((t) {
              final d = t.deadline?.toLocal();
              if (d == null) return false;
              return !d.isBefore(s) &&
                  !d.isAfter(e) &&
                  t.status != TaskStatus.completed &&
                  t.status != TaskStatus.cancelled;
            })
            .length
            .toDouble();
      case 1:
        return sessions
            .where((s2) {
              final d = s2.startedAt.toLocal();
              return !d.isBefore(s) && !d.isAfter(e);
            })
            .fold<double>(
              0,
              (sum, s2) => sum + (s2.actualMinutes ?? 0),
            );
      case 2:
        return tasks
            .where((t) {
              final d = t.completedAt?.toLocal();
              if (d == null) return false;
              return !d.isBefore(s) && !d.isAfter(e);
            })
            .length
            .toDouble();
      default:
        return 0;
    }
  }

  String _formatMetricValue(double v) {
    if (filter == 1) return formatFocusMinutes(v.round());
    return '${v.toInt()} tugas';
  }

  String _formatAvgValue(double avg) {
    final unitSuffix = switch (period) {
      _Period.daily => '/ hari',
      _Period.weekly => '/ minggu',
      _Period.monthly => '/ bulan',
    };
    if (filter == 1) {
      return '${formatFocusMinutes(avg.round())} $unitSuffix';
    }
    final formatted = avg == avg.roundToDouble()
        ? '${avg.toInt()}'
        : avg.toStringAsFixed(1).replaceAll('.', ',');
    return '$formatted tugas $unitSuffix';
  }

  @override
  Widget build(BuildContext context) {
    final bars = _buildBars();
    final maxVal = bars.fold<double>(0, (m, b) => b.value > m ? b.value : m);
    final total = bars.fold<double>(0, (s, b) => s + b.value);
    final avg = bars.isEmpty ? 0.0 : total / bars.length;

    final curr = bars.isNotEmpty ? bars.last.value : 0.0;
    final prev = bars.length >= 2 ? bars[bars.length - 2].value : 0.0;

    final metricName = switch (filter) {
      1 => 'Waktu fokus',
      2 => 'Tugas selesai',
      _ => 'Tugas tersisa',
    };
    final periodNowLabel = switch (period) {
      _Period.daily => 'Hari ini',
      _Period.weekly => 'Minggu ini',
      _Period.monthly => 'Bulan ini',
    };
    final prevLabel = switch (period) {
      _Period.daily => 'hari sebelumnya',
      _Period.weekly => 'minggu sebelumnya',
      _Period.monthly => 'bulan sebelumnya',
    };

    final (trendLabel, isNeutral) = _trendInfo(curr, prev, prevLabel);
    final insightText = _insightText(curr, prev, prevLabel);

    // 4-step Y-axis scale (0, step, 2*step, 3*step)
    final rawTop = maxVal <= 0 ? 6.0 : maxVal;
    final step = ((rawTop / 3).ceil()).clamp(1, 1000000);
    final chartMaxY = (step * 3).toDouble();
    final zeroStub = chartMaxY * 0.04;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$metricName · $periodNowLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatMetricValue(curr),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.56,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isNeutral
                              ? AppColors.slate100
                              : AppColors.green50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          trendLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isNeutral
                                ? AppColors.slate600
                                : AppColors.green700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    minY: 0,
                    maxY: chartMaxY,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(
                      show: true,
                      border: const Border(
                        bottom: BorderSide(
                          color: AppColors.shadowBlack06,
                          width: 1,
                        ),
                      ),
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final realVal = bars[groupIndex].value;
                          final valStr = filter == 1
                              ? '${realVal.toInt()} mnt'
                              : '${realVal.toInt()} tugas';
                          return BarTooltipItem(
                            '${bars[groupIndex].label}\n$valStr',
                            AppTypography.caption.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          interval: step.toDouble(),
                          getTitlesWidget: (val, meta) {
                            final rounded = val.round();
                            if ((val - rounded).abs() > 0.05 ||
                                rounded % step != 0 ||
                                rounded > chartMaxY) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              space: 4,
                              child: Text(
                                '$rounded',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.slate400,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24,
                          getTitlesWidget: (val, meta) {
                            final idx = val.toInt();
                            if (idx < 0 || idx >= bars.length) {
                              return const SizedBox.shrink();
                            }
                            final isLatest = idx == bars.length - 1;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                bars[idx].label,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: isLatest
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isLatest
                                      ? AppColors.violetElectric
                                      : AppColors.slate400,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(bars.length, (i) {
                      final isLatest = i == bars.length - 1;
                      final val = bars[i].value;
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: val <= 0 ? zeroStub : val,
                            width: 14,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                              bottom: Radius.circular(3),
                            ),
                            gradient: isLatest
                                ? const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.primaryBlue,
                                      AppColors.primaryPurple,
                                    ],
                                  )
                                : const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      AppColors.violet400,
                                      AppColors.violet300,
                                    ],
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
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _HighlightTile(
                label: 'Tertinggi',
                value: _formatMetricValue(maxVal),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _HighlightTile(
                label: 'Rata-rata',
                value: _formatAvgValue(avg),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.white95, AppColors.skyGlass95],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.cyan30),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('💡', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  insightText,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkNavy,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  (String, bool) _trendInfo(double curr, double prev, String prevLabel) {
    if (curr == prev) {
      return ('0% vs $prevLabel', true);
    }
    if (prev == 0) {
      final delta = filter == 1
          ? formatFocusMinutes(curr.round())
          : '${curr.toInt()}';
      return ('▲ +$delta vs $prevLabel', false);
    }
    final pct = (((curr - prev) / prev) * 100).round();
    if (pct > 0) {
      return ('▲ $pct% vs $prevLabel', false);
    }
    if (pct < 0) {
      return ('▼ ${pct.abs()}% vs $prevLabel', false);
    }
    return ('0% vs $prevLabel', true);
  }

  String _insightText(double curr, double prev, String prevLabel) {
    final unit = filter == 1
        ? 'Waktu fokusmu'
        : filter == 2
            ? 'Tugas selesaimu'
            : 'Tugas tersisamu';

    if (curr == 0 && prev == 0) {
      final noun = filter == 1 ? 'menit fokus' : 'tugas';
      return 'Belum ada data $noun pada dua periode terakhir. Mulai catat aktivitasmu hari ini!';
    }
    if (curr == prev) {
      return '$unit sama seperti $prevLabel. Pertahankan ritme ini!';
    }
    if (prev == 0) {
      return '$unit meningkat menjadi ${_formatMetricValue(curr)} dibanding $prevLabel. Pertahankan ritme ini!';
    }
    final pct = (((curr - prev) / prev) * 100).round();
    if (pct > 0) {
      return '$unit naik $pct% dibanding $prevLabel. Terus jaga momentum belajarmu!';
    }
    if (filter == 0) {
      return '$unit berkurang ${pct.abs()}% dibanding $prevLabel. Pertahankan ritme ini!';
    }
    return '$unit turun ${pct.abs()}% dibanding $prevLabel. Yuk, luangkan sesi fokus singkat hari ini!';
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.shadowNavy08),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowIndigo04,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.inkNavy,
            ),
          ),
        ],
      ),
    );
  }
}

class _BarData {
  const _BarData({required this.label, required this.value});

  final String label;
  final double value;
}
