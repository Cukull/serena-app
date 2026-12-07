import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/task.dart';

/// Flow A: Konfirmasi Pengumpulan Tugas → Pengumpulan Terkonfirmasi.
/// Selaras dengan komponen `subViewKonfirmasi` & `subViewPengumpulanTerkonfirmasi`
/// di `serena-web/components/planner-view/planner-view.html`.
class ConfirmSubmissionPage extends StatefulWidget {
  const ConfirmSubmissionPage({super.key});

  @override
  State<ConfirmSubmissionPage> createState() => _ConfirmSubmissionPageState();
}

class _ConfirmSubmissionPageState extends State<ConfirmSubmissionPage> {
  bool _confirmed = false;

  static const _inkPrimary = AppColors.textPrimary;
  static const _inkSecondary = AppColors.textMuted;
  static const _inkMuted = AppColors.slatePeriwinkle;
  static const _surfaceSoft = AppColors.surfaceInput;
  static const _borderSoft = AppColors.rgbaCoolBorder90;
  static const _monthsId = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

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

  Task? _findTask(TaskController c) {
    final id = Get.parameters['id'] ?? '';
    for (final t in c.tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> _submit(TaskController c, Task task) async {
    final ok = await c.confirmSubmission(task);
    if (ok && mounted) {
      setState(() => _confirmed = true);
    }
  }

  String _formatDateLabel(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(local.year, local.month, local.day);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Besok';
    return '${local.day} ${_monthsId[local.month - 1]}';
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _courseOverline(Task task) {
    final parts = <String>[
      if (task.courseName?.trim().isNotEmpty ?? false)
        task.courseName!.trim().toUpperCase(),
      if (task.lecturer?.trim().isNotEmpty ?? false)
        task.lecturer!.trim().toUpperCase(),
    ];
    if (parts.isEmpty) return task.taskType.label.toUpperCase();
    return parts.join(' · ');
  }

  String _metaSummary(Task task) {
    final channel = task.locationChannel?.label ?? 'LMS';
    if (task.deadline == null) return 'Tanpa tenggat · $channel';
    final d = task.deadline!;
    return '${_formatDateLabel(d)} · ${_formatTime(d)} · $channel';
  }

  String _destinationLabel(Task task) {
    final channel = task.locationChannel?.label ?? 'LMS';
    final detail = task.locationDetail?.trim().isNotEmpty == true
        ? task.locationDetail!.trim()
        : (task.courseName?.trim().isNotEmpty == true
            ? task.courseName!.trim()
            : '');
    if (detail.isEmpty) return channel;
    return '$channel - $detail';
  }

  String _checklistDeadlineText(Task task) {
    if (task.deadline == null) return 'Tenggat waktu sudah diperhatikan';
    final d = task.deadline!;
    return 'Tenggat ${_formatDateLabel(d).toLowerCase()}, '
        'pukul ${_formatTime(d)}';
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<TaskController>();
    final task = _findTask(c);

    return Scaffold(
      body: SerenaBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildTopHeader(task),
              Expanded(
                child: task == null
                    ? Center(
                        child: Text(
                          'Tugas tidak ditemukan.',
                          style: _jakarta(14, FontWeight.w500,
                              color: _inkSecondary),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        child: _confirmed
                            ? _buildSuccessCard(task)
                            : _buildConfirmationCard(c, task),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(Task? task) {
    final title =
        _confirmed ? 'Pengumpulan Terkonfirmasi' : 'Konfirmasi Pengumpulan';
    final subtitle = _confirmed
        ? 'Pratinjau hasil konfirmasi tugas'
        : 'Jadwal Mingguan > ${task?.title ?? 'Detail Tugas'}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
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
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.rgbaSoftBorder80,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.rgbaShadowBlue08,
                      offset: Offset(0, 2),
                      blurRadius: 6,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.chevronLeft,
                  size: 18,
                  color: _inkPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: _jakarta(20, FontWeight.w800, height: 1.2),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _jakarta(12, FontWeight.w500, color: _inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKonfirmasiCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: AppColors.rgbaCobalt08,
            offset: Offset(0, 8),
            blurRadius: 24,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildConfirmationCard(TaskController c, Task task) {
    final lecturer = task.lecturer?.trim().isNotEmpty == true
        ? task.lecturer!.trim()
        : 'Belum ditentukan';
    final channelLabel = task.locationChannel?.label ?? 'LMS';
    final checklistItems = [
      'Berkas tugas yang benar dan versi terbaru',
      'Nama serta identitas pada berkas',
      _checklistDeadlineText(task),
    ];

    return _buildKonfirmasiCard(
      children: [
        Text(
          'Periksa sebelum konfirmasi',
          style: _jakarta(20, FontWeight.w800, height: 1.25),
        ),
        const SizedBox(height: 2),
        Text(
          'Pastikan tugas dan tujuan pengumpulan sudah sesuai',
          style: _jakarta(13, FontWeight.w400, color: _inkSecondary),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: _surfaceSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _borderSoft),
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _taskIconBox(task, size: 36, iconSize: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _courseOverline(task),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _jakarta(
                        10.5,
                        FontWeight.w800,
                        color: _inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.title,
                      style: _jakarta(16, FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _metaSummary(task),
                      style: _jakarta(12, FontWeight.w400, color: _inkMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'TUJUAN PENGUMPULAN',
          style: _jakarta(
            11,
            FontWeight.w800,
            color: _inkMuted,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        _buildDestinationTile(
          icon: LucideIcons.globe,
          iconColor: AppColors.deepBlue,
          prefix: 'Kumpulkan melalui: ',
          value: _destinationLabel(task),
        ),
        const SizedBox(height: 8),
        _buildDestinationTile(
          icon: LucideIcons.user,
          iconColor: AppColors.indigo500,
          prefix: 'Dosen pengampu: ',
          value: lecturer,
        ),
        const SizedBox(height: 16),
        Text(
          'YANG PERLU DIPERIKSA',
          style: _jakarta(
            11,
            FontWeight.w800,
            color: _inkMuted,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < checklistItems.length; i++) ...[
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: AppColors.indigo50,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.check,
                  size: 13,
                  color: AppColors.indigo500,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  checklistItems[i],
                  style: _jakarta(13, FontWeight.w500),
                ),
              ),
            ],
          ),
          if (i < checklistItems.length - 1) const SizedBox(height: 10),
        ],
        const SizedBox(height: 16),
        _buildInfoCallout(
          'Konfirmasi hanya untuk status di perencana. Berkas tetap perlu '
          'dikumpulkan melalui $channelLabel.',
        ),
        const SizedBox(height: 22),
        Obx(
          () => _buildGradientSubmitButton(
            label: c.isLoading.value
                ? 'Menyimpan...'
                : '✓ Konfirmasi Pengumpulan',
            onTap: c.isLoading.value ? null : () => _submit(c, task),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Get.back<void>(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: Text(
                'Kembali',
                style: _jakarta(13.5, FontWeight.w600, color: _inkSecondary),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessCard(Task task) {
    final channelLabel = task.locationChannel?.label ?? 'LMS';
    return _buildKonfirmasiCard(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.azureBlue, AppColors.violet500],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.rgbaIrisGlow35,
                      offset: Offset(0, 10),
                      blurRadius: 24,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.check,
                  size: 34,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Pengumpulan terkonfirmasi',
                textAlign: TextAlign.center,
                style: _jakarta(21, FontWeight.w800),
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 290),
                child: Text(
                  'Status tugas telah terkonfirmasi di perencanamu',
                  textAlign: TextAlign.center,
                  style: _jakarta(
                    13,
                    FontWeight.w400,
                    color: _inkSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: _surfaceSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _borderSoft),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _taskIconBox(task, size: 28, iconSize: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _courseOverline(task),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _jakarta(
                            10.5,
                            FontWeight.w800,
                            color: _inkSecondary,
                          ),
                        ),
                        Text(
                          task.title,
                          style: _jakarta(15, FontWeight.w800),
                        ),
                        Text(
                          _metaSummary(task),
                          style: _jakarta(
                            11.5,
                            FontWeight.w400,
                            color: _inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.rgbaSoftBorder90,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    LucideIcons.globe,
                    size: 15,
                    color: AppColors.deepBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: _jakarta(12.5, FontWeight.w400),
                        children: [
                          const TextSpan(text: 'Tujuan pengumpulan: '),
                          TextSpan(
                            text: _destinationLabel(task),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    LucideIcons.check,
                    size: 15,
                    color: AppColors.emerald,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Status pada perencana:',
                          style: _jakarta(12.5, FontWeight.w400),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emerald100,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Terkonfirmasi',
                            style: _jakarta(
                              10.5,
                              FontWeight.w700,
                              color: AppColors.emeraldDark,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildInfoCallout(
          'Ini adalah status pada perencana, bukan bukti pengiriman. Periksa '
          'bukti pengumpulan langsung di $channelLabel; tidak ada berkas '
          'yang dikirim dari halaman ini.',
        ),
        const SizedBox(height: 24),
        _buildGradientSubmitButton(
          label: 'Kembali ke Jadwal',
          onTap: () => Get.back<void>(),
        ),
      ],
    );
  }

  Widget _buildDestinationTile({
    required IconData icon,
    required Color iconColor,
    required String prefix,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _surfaceSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: _jakarta(12.5, FontWeight.w400),
                children: [
                  TextSpan(text: prefix),
                  TextSpan(
                    text: value,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskIconBox(
    Task task, {
    required double size,
    required double iconSize,
  }) {
    final (Color bg, Color fg, IconData icon) = switch (task.taskType) {
      TaskType.task || TaskType.lecture => (
          AppColors.rgbaBlue12,
          AppColors.webLink,
          LucideIcons.database,
        ),
      TaskType.project || TaskType.exam => (
          AppColors.rgbaViolet500Alpha12,
          AppColors.violet600,
          LucideIcons.bookOpen,
        ),
      TaskType.other => (
          AppColors.rgbaTeal12,
          AppColors.teal600,
          LucideIcons.fileText,
        ),
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: iconSize, color: fg),
    );
  }

  Widget _buildInfoCallout(String text) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.blueSoftSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.rgbaIndigo500Alpha15,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              LucideIcons.info,
              size: 15,
              color: AppColors.deepBlue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: _jakarta(
                11.5,
                FontWeight.w400,
                color: AppColors.slate600,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientSubmitButton({
    required String label,
    required VoidCallback? onTap,
  }) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.65,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.royalBlue, AppColors.violetBright],
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.rgbaVioletGlow30,
                offset: Offset(0, 8),
                blurRadius: 20,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: _jakarta(15, FontWeight.w700, color: AppColors.white),
          ),
        ),
      ),
    );
  }
}
