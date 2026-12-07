// ignore_for_file: public_member_api_docs
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/task.dart';

class TaskDetailPage extends StatefulWidget {
  const TaskDetailPage({super.key});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  double? _pendingSliderValue;

  static const _inkPrimary = AppColors.inkNavy;
  static const _inkMuted = AppColors.slateSteel;
  static const _tileSoft = AppColors.surfaceSoft;

  TextStyle _jakarta(
    double size,
    FontWeight weight, {
    Color color = _inkPrimary,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  Task? _find(TaskController c, String id) {
    for (final t in c.tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<TaskController>();
    final id = Get.parameters['id'] ?? '';

    return SerenaBackground(
      child: Scaffold(
        backgroundColor: AppColors.transparent,
        body: SafeArea(
          child: Obx(() {
            final task = _find(c, id);
            if (task == null) {
              return Column(
                children: [
                  _buildTopBar(context, null),
                  const Expanded(
                    child: Center(child: Text('Tugas tidak ditemukan.')),
                  ),
                ],
              );
            }

            return Column(
              children: [
                _buildTopBar(context, task),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
                    children: [
                      if (task.taskType == TaskType.lecture)
                        _buildLectureDetail(context, c, task)
                      else
                        _buildTaskDetail(context, c, task),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, Task? task) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          _CircleAction(
            icon: LucideIcons.chevronLeft,
            semanticLabel: 'Kembali',
            onTap: () => Get.back<void>(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task?.taskType == TaskType.lecture
                  ? 'Detail Jadwal Kuliah'
                  : 'Detail Tugas',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _jakarta(20, FontWeight.w800, color: AppColors.textPrimary),
            ),
          ),
          if (task != null) ...[
            _CircleAction(
              icon: LucideIcons.pencil,
              semanticLabel: 'Edit tugas',
              onTap: () => Get.toNamed<void>(
                Routes.plannerEdit.replaceFirst(':id', task.id),
              ),
            ),
            const SizedBox(width: 8),
            _CircleAction(
              icon: LucideIcons.trash2,
              iconColor: AppColors.roseCrimson,
              semanticLabel: 'Hapus tugas',
              onTap: () => _confirmDelete(context, task),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCardContainer({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: AppColors.rgbaPeriwinkle18,
            offset: Offset(0, 14),
            blurRadius: 32,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildTaskDetail(
    BuildContext context,
    TaskController c,
    Task task,
  ) {
    final progressValue =
        (_pendingSliderValue ?? task.progress.toDouble()).clamp(0.0, 100.0);
    final dl = task.deadline?.toLocal();
    final isDone = task.status == TaskStatus.completed;
    final headerText = dl == null || isDone
        ? (isDone ? 'TUGAS SELESAI' : task.taskType.label.toUpperCase())
        : 'DEADLINE MENDEKAT';

    final noteLines = <String>[
      if (task.courseName?.trim().isNotEmpty ?? false)
        'Mata kuliah: ${task.courseName!.trim()}'
            '${task.lecturer?.trim().isNotEmpty == true ? ' · ${task.lecturer!.trim()}' : ''}',
      if (task.description?.trim().isNotEmpty ?? false)
        task.description!.trim(),
    ];

    return _buildCardContainer(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                headerText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _jakarta(
                  11,
                  FontWeight.w800,
                  color: isDone
                      ? AppColors.emeraldDark
                      : AppColors.roseCrimson,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isDone
                    ? AppColors.emerald100
                    : AppColors.roseWash,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(
                isDone ? LucideIcons.check : LucideIcons.bellRing,
                size: 18,
                color: isDone
                    ? AppColors.emeraldDark
                    : AppColors.roseCrimson,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          task.title,
          style: _jakarta(23, FontWeight.w800, height: 1.25),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _DetailPill(
              label: task.priority.label,
              bg: task.priority == TaskPriority.urgent ||
                      task.priority == TaskPriority.high
                  ? AppColors.roseTintSoft
                  : AppColors.amber100,
              fg: task.priority == TaskPriority.urgent ||
                      task.priority == TaskPriority.high
                  ? AppColors.redDark
                  : AppColors.amber600,
            ),
            _DetailPill(
              label: task.locationChannel?.label ?? 'LMS',
              bg: AppColors.skySurfaceTint,
              fg: AppColors.oceanBlueDark,
            ),
            _DetailPill(
              label: '${task.status.label} · ${task.progress}%',
              bg: isDone
                  ? AppColors.emerald100
                  : AppColors.primaryTint,
              fg: isDone
                  ? AppColors.emeraldDark
                  : AppColors.purple700,
            ),
          ],
        ),
        if (dl != null && !isDone) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.dangerTint,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.rgbaRoseCrimson15,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sisa waktu',
                        style: _jakarta(
                          10,
                          FontWeight.w600,
                          color: AppColors.crimsonMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _countdownLabel(dl),
                        style: _jakarta(
                          19,
                          FontWeight.w800,
                          color: AppColors.redDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.rgbaRoseCrimson12,
                        offset: Offset(0, 4),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.clock,
                    size: 22,
                    color: AppColors.alertRed,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _DetailInfoTile(
                icon: LucideIcons.calendarDays,
                iconBg: AppColors.roseWash,
                iconColor: AppColors.crimsonBright,
                label: 'Batas waktu',
                value: dl == null
                    ? 'Tanpa tenggat'
                    : '${DateFormat('d MMM', 'id').format(dl)},\n${DateFormat('HH.mm').format(dl)} WIB',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DetailInfoTile(
                icon: LucideIcons.globe,
                iconBg: AppColors.skySurfaceTint,
                iconColor: AppColors.oceanBlue,
                label: 'Pengumpulan',
                value: task.locationDetail?.trim().isNotEmpty == true
                    ? task.locationDetail!.trim()
                    : 'Unggah via ${task.locationChannel?.label ?? 'LMS'}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Progres pengerjaan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _jakarta(13, FontWeight.w800),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${progressValue.round()}%',
              style: _jakarta(
                13,
                FontWeight.w800,
                color: AppColors.violetElectric,
              ),
            ),
          ],
        ),
        Slider(
          value: progressValue,
          min: 0,
          max: 100,
          divisions: 20,
          activeColor: AppColors.violetElectric,
          onChanged: (v) => setState(() => _pendingSliderValue = v),
          onChangeEnd: (v) async {
            setState(() => _pendingSliderValue = null);
            await c.updateProgress(task, v.round());
          },
        ),
        const SizedBox(height: 6),
        Text(
          'Tugas yang harus dikerjakan',
          style: _jakarta(13, FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: _tileSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CATATAN',
                style: _jakarta(
                  10,
                  FontWeight.w800,
                  color: AppColors.oceanBlue,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                noteLines.isNotEmpty
                    ? noteLines.join('\n')
                    : 'Belum ada catatan tambahan untuk tugas ini.',
                style: _jakarta(12, FontWeight.w500, height: 1.5),
              ),
            ],
          ),
        ),
        if (!isDone) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Get.toNamed<void>(
                    Routes.plannerSnooze.replaceFirst(':id', task.id),
                  ),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.slate100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Tunda',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _jakarta(
                        12.5,
                        FontWeight.w700,
                        color: AppColors.slate600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () => Get.toNamed<void>(
                    Routes.plannerConfirm.replaceFirst(':id', task.id),
                  ),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.indigo50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Konfirmasi Pengumpulan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _jakarta(
                        12.5,
                        FontWeight.w700,
                        color: AppColors.indigo600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 10,
              child: GestureDetector(
                onTap: () => Get.back<void>(),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: AppColors.rgbaInk15,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '< Kembali',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _jakarta(13.5, FontWeight.w700),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 14,
              child: GestureDetector(
                onTap: isDone
                    ? () => Get.back<void>()
                    : () => Get.toNamed<void>(
                          Routes.pomodoro,
                          arguments: {'task': task},
                        ),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: isDone
                        ? const LinearGradient(
                            colors: [AppColors.emeraldLight, AppColors.emerald],
                          )
                        : const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.oceanBlue, AppColors.violetMuted],
                          ),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.rgbaPeriwinkleShadow35,
                        offset: Offset(0, 10),
                        blurRadius: 22,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isDone ? LucideIcons.check : LucideIcons.timer,
                        size: 16,
                        color: AppColors.white,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          isDone ? 'Terkonfirmasi ✓' : 'Mulai Fokus',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _jakarta(
                            13.5,
                            FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLectureDetail(
    BuildContext context,
    TaskController c,
    Task lecture,
  ) {
    final start = (lecture.scheduledStart ?? lecture.deadline)?.toLocal();
    final end = lecture.scheduledEnd?.toLocal() ??
        start?.add(const Duration(hours: 2));
    final timeHero = (start != null && end != null)
        ? '${DateFormat('HH:mm').format(start)} – '
            '${DateFormat('HH:mm').format(end)}'
        : 'Jadwal fleksibel';
    final durationHours = (start != null && end != null)
        ? end.difference(start).inMinutes / 60.0
        : 2.0;
    final durationText = durationHours == durationHours.roundToDouble()
        ? 'Durasi ${durationHours.round()} jam'
        : 'Durasi ${durationHours.toStringAsFixed(1)} jam';

    final now = DateTime.now();
    final dayLabel = start == null
        ? 'Terjadwal'
        : (start.year == now.year &&
                start.month == now.month &&
                start.day == now.day)
            ? 'Hari ini'
            : DateFormat('EEEE', 'id').format(start);

    final relatedTasks = c.tasks.where((t) {
      if (t.id == lecture.id || t.taskType == TaskType.lecture) return false;
      final a = lecture.courseName?.trim().toLowerCase();
      final b = t.courseName?.trim().toLowerCase();
      return a != null && a.isNotEmpty && b == a;
    }).toList();

    return _buildCardContainer(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.rgbaSkyBright15,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'KULIAH',
                style: _jakarta(
                  11,
                  FontWeight.w800,
                  color: AppColors.oceanBlue,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            Text(
              dayLabel,
              style: _jakarta(
                11.5,
                FontWeight.w700,
                color: AppColors.emerald,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(lecture.title, style: _jakarta(23, FontWeight.w800, height: 1.25)),
        if (lecture.courseName?.trim().isNotEmpty ?? false) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _DetailPill(
                label: lecture.courseName!.trim(),
                bg: AppColors.skySurfaceTint,
                fg: AppColors.oceanBlue,
              ),
              _DetailPill(
                label: lecture.locationChannel?.label ?? 'Ruang',
                bg: AppColors.primaryTint,
                fg: AppColors.violet600,
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _tileSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.rgbaOceanBlue12,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jadwal kuliah',
                      style: _jakarta(10, FontWeight.w600, color: _inkMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(timeHero, style: _jakarta(19, FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(
                      durationText,
                      style: _jakarta(
                        11,
                        FontWeight.w600,
                        color: AppColors.oceanBlue,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.rgbaOceanBlue15,
                      offset: Offset(0, 4),
                      blurRadius: 12,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.clock,
                  size: 22,
                  color: AppColors.oceanBlue,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _DetailInfoTile(
                icon: LucideIcons.globe,
                iconBg: AppColors.skySurfaceTint,
                iconColor: AppColors.oceanBlue,
                label: 'Ruang',
                value: lecture.locationDetail?.trim().isNotEmpty == true
                    ? lecture.locationDetail!.trim()
                    : '-',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DetailInfoTile(
                icon: LucideIcons.user,
                iconBg: AppColors.skySurfaceTint,
                iconColor: AppColors.oceanBlue,
                label: 'Dosen',
                value: lecture.lecturer?.trim().isNotEmpty == true
                    ? lecture.lecturer!.trim()
                    : '-',
              ),
            ),
          ],
        ),
        if (lecture.reminderAt != null) ...[
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: _tileSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.rgbaViolet15,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.bell,
                    size: 16,
                    color: AppColors.primaryViolet,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pengingat',
                        style: _jakarta(10, FontWeight.w600, color: _inkMuted),
                      ),
                      Text(
                        DateFormat('d MMM, HH:mm')
                            .format(lecture.reminderAt!.toLocal()),
                        style: _jakarta(12, FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text('Tugas terkait', style: _jakarta(13, FontWeight.w800)),
        const SizedBox(height: 8),
        if (relatedTasks.isEmpty)
          Container(
            decoration: BoxDecoration(
              color: _tileSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(14),
            child: Text(
              'Belum ada tugas terkait untuk mata kuliah ini.',
              style: _jakarta(12, FontWeight.w500, color: _inkMuted),
            ),
          )
        else
          for (final t in relatedTasks) ...[
            GestureDetector(
              onTap: () => Get.toNamed<void>(
                Routes.plannerDetail.replaceFirst(':id', t.id),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.roseSurfaceSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.dangerBorder),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.deadline != null
                                ? 'TUGAS · ${DateFormat('HH.mm').format(t.deadline!.toLocal())}'
                                : 'TUGAS',
                            style: _jakarta(
                              9.5,
                              FontWeight.w800,
                              color: AppColors.alertRed,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(t.title, style: _jakarta(13, FontWeight.w700)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _DetailPill(
                      label: t.priority.label,
                      bg: AppColors.roseBorder,
                      fg: AppColors.dangerDark,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => Get.back<void>(),
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: AppColors.rgbaInk15,
              ),
            ),
            alignment: Alignment.center,
            child: Text('< Kembali', style: _jakarta(13.5, FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  String _countdownLabel(DateTime deadline) {
    final diff = deadline.difference(DateTime.now());
    if (diff.isNegative) {
      final overdue = diff.abs();
      if (overdue.inDays > 0) return 'Terlambat ${overdue.inDays} hari';
      return 'Terlambat ${overdue.inHours} jam';
    }
    if (diff.inDays > 0) {
      return '${diff.inDays} hari ${diff.inHours % 24} jam';
    }
    if (diff.inHours > 0) {
      return '${diff.inHours} jam ${diff.inMinutes % 60} menit';
    }
    return '${diff.inMinutes} menit';
  }

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    await showAppSheet(
      context,
      title: 'Hapus Tugas?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '"${task.title}" akan dihapus permanen.',
            textAlign: TextAlign.center,
            style: AppTypography.lead,
          ),
          const SizedBox(height: 18),
          AppFilledButton(
            label: 'Ya, hapus',
            style: AppButtonStyle.danger,
            onTap: () async {
              Navigator.of(context).pop();
              final ok = await Get.find<TaskController>().deleteTask(task.id);
              if (ok) {
                Get.back<void>();
                AppSnackbar.success('Tugas dihapus.', title: 'Terhapus');
              }
            },
          ),
          const SizedBox(height: 10),
          AppFilledButton(
            label: 'Batal',
            style: AppButtonStyle.ghost,
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.iconColor = AppColors.textPrimary,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.rgbaSoftBorder80),
            boxShadow: const [
              BoxShadow(
                color: AppColors.rgbaShadowBlue08,
                offset: Offset(0, 2),
                blurRadius: 6,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 18, color: iconColor),
        ),
      ),
    );
  }
}

class _DetailPill extends StatelessWidget {
  const _DetailPill({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _DetailInfoTile extends StatelessWidget {
  const _DetailInfoTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateSteel,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkNavy,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
