import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/features/planner/widgets/serena_calendar_sheet.dart';
import 'package:serena/models/task.dart';

/// Flow B: Tunda Tugas (Snooze) -> Penundaan Tersimpan.
/// Selaras dengan `#subViewTundaTugas` & `#subViewPenundaanTersimpan`
/// di `serena-web/components/planner-view/planner-view.html`.
class SnoozeTaskPage extends StatefulWidget {
  const SnoozeTaskPage({super.key});

  @override
  State<SnoozeTaskPage> createState() => _SnoozeTaskPageState();
}

class _SnoozeTaskPageState extends State<SnoozeTaskPage> {
  int _selectedOption = 0; // 0=30m, 1=1j, 2=Malam ini, 3=Atur sendiri
  late DateTime _targetTime = DateTime.now().add(const Duration(minutes: 30));
  bool _saved = false;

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

  static const _presetLabels = [
    '30 menit lagi',
    '1 jam lagi',
    'Malam ini',
    'Atur sendiri',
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

  void _selectPreset(int idx) {
    final now = DateTime.now();
    setState(() {
      _selectedOption = idx;
      if (idx == 0) {
        _targetTime = now.add(const Duration(minutes: 30));
      } else if (idx == 1) {
        _targetTime = now.add(const Duration(hours: 1));
      } else if (idx == 2) {
        var tonight = DateTime(now.year, now.month, now.day, 20);
        if (tonight.isBefore(now)) {
          tonight = tonight.add(const Duration(days: 1));
        }
        _targetTime = tonight;
      }
    });
  }

  Future<void> _pickCustomTime() async {
    final now = DateTime.now();
    final picked = await showSerenaTimePicker(
      context,
      initialTime: TimeOfDay.fromDateTime(_targetTime),
    );
    if (picked == null) return;
    var chosen = DateTime(
      now.year,
      now.month,
      now.day,
      picked.hour,
      picked.minute,
    );
    if (chosen.isBefore(now)) chosen = chosen.add(const Duration(days: 1));
    setState(() {
      _selectedOption = 3;
      _targetTime = chosen;
    });
  }

  Future<void> _save(TaskController c, Task task) async {
    final ok = await c.snoozeTask(task, _targetTime);
    if (ok && mounted) {
      setState(() => _saved = true);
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

  String _deadlineCalloutText(Task task) {
    final channel = task.locationChannel?.label ?? 'LMS';
    if (task.deadline == null) {
      return 'Tugas ini belum memiliki tenggat ($channel). Sisihkan waktu '
          'untuk menyelesaikan tugas.';
    }
    final d = task.deadline!;
    return 'Tenggat tetap ${_formatDateLabel(d).toLowerCase()} pukul '
        '${_formatTime(d)} ($channel). Sisihkan waktu untuk menyelesaikan tugas.';
  }

  String _heroSubtext(Task task) {
    if (task.deadline == null) return 'Tenggat tidak berubah: tanpa tenggat';
    final d = task.deadline!;
    return 'Tenggat tidak berubah: ${_formatDateLabel(d).toLowerCase()} · '
        '${_formatTime(d)}';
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
              _buildTopHeader(),
              Expanded(
                child: task == null
                    ? Center(
                        child: Text(
                          'Tugas tidak ditemukan.',
                          style: _jakarta(
                            14,
                            FontWeight.w500,
                            color: _inkSecondary,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        child: _saved
                            ? _buildSuccessCard(task)
                            : _buildFormCard(c, task),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    final title = _saved ? 'Penundaan Tersimpan' : 'Tunda Tugas';
    final subtitle = _saved
        ? 'Pratinjau hasil pengingat baru'
        : 'Atur pengingat untuk melanjutkan';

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

  Widget _buildFormCard(TaskController c, Task task) {
    final presetLabel = _presetLabels[_selectedOption];
    final reminderClock =
        '${_formatDateLabel(_targetTime)} · ${_formatTime(_targetTime)}';

    return _buildKonfirmasiCard(
      children: [
        Text(
          'Mau lanjut kapan?',
          style: _jakarta(20, FontWeight.w800, height: 1.25),
        ),
        const SizedBox(height: 2),
        Text(
          'Pilih waktu untuk mengingatkanmu kembali.',
          style: _jakarta(13, FontWeight.w400, color: _inkSecondary),
        ),
        const SizedBox(height: 16),
        _buildTaskSummaryBox(task),
        const SizedBox(height: 16),
        Text(
          'INGATKAN SAYA',
          style: _jakarta(
            11,
            FontWeight.w800,
            color: _inkMuted,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildOptionCard(
                label: _presetLabels[0],
                selected: _selectedOption == 0,
                onTap: () => _selectPreset(0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildOptionCard(
                label: _presetLabels[1],
                selected: _selectedOption == 1,
                onTap: () => _selectPreset(1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildOptionCard(
                label: _presetLabels[2],
                selected: _selectedOption == 2,
                onTap: () => _selectPreset(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildOptionCard(
                label: _presetLabels[3],
                selected: _selectedOption == 3,
                onTap: _pickCustomTime,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.violet50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.rgbaPurple500Alpha20,
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🔔', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengingat baru · $presetLabel',
                      style: _jakarta(
                        11,
                        FontWeight.w700,
                        color: AppColors.purple600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      reminderClock,
                      style: _jakarta(15, FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Hanya pengingat yang berubah, bukan tenggat tugas.',
                      style: _jakarta(
                        11,
                        FontWeight.w400,
                        color: _inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildInfoCallout(_deadlineCalloutText(task)),
        const SizedBox(height: 22),
        Obx(
          () => _buildGradientSubmitButton(
            label: c.isLoading.value ? 'Menyimpan...' : '🔔 Simpan Pengingat',
            onTap: c.isLoading.value ? null : () => _save(c, task),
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
                'Batal',
                style: _jakarta(13.5, FontWeight.w600, color: _inkSecondary),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessCard(Task task) {
    final presetLabel = _presetLabels[_selectedOption];
    final reminderClock =
        '${_formatDateLabel(_targetTime)} · ${_formatTime(_targetTime)}';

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
                    colors: [AppColors.deepBlue, AppColors.indigo500],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.rgbaBlue35,
                      offset: Offset(0, 10),
                      blurRadius: 24,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.bell,
                  size: 34,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Penundaan tersimpan',
                textAlign: TextAlign.center,
                style: _jakarta(21, FontWeight.w800),
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 290),
                child: Text(
                  'Pengingat barumu telah dijadwalkan di perencana',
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
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.rgbaFrostBorder90,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.rgbaCobalt06,
                offset: Offset(0, 4),
                blurRadius: 16,
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.rgbaIndigo500Alpha12,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  presetLabel,
                  style: _jakarta(
                    11.5,
                    FontWeight.w700,
                    color: AppColors.indigo600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                reminderClock,
                style: _jakarta(24, FontWeight.w800, height: 1.1),
              ),
              const SizedBox(height: 8),
              Text(
                _heroSubtext(task),
                style: _jakarta(12, FontWeight.w400, color: _inkSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildTaskSummaryBox(task),
        const SizedBox(height: 16),
        _buildInfoCallout(
          'Pengingat untuk "${task.title}" telah disimpan di perencana. '
          'Tenggat asli tugas tetap tidak berubah.',
        ),
        const SizedBox(height: 24),
        _buildGradientSubmitButton(
          label: 'Kembali ke Daftar Tugas',
          onTap: () => Get.back<void>(),
        ),
      ],
    );
  }

  Widget _buildTaskSummaryBox(Task task) {
    return Container(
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
    );
  }

  Widget _buildOptionCard({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceIndigoTint : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.indigo500
                : AppColors.rgbaSoftBorder90,
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: _jakarta(
                  13,
                  FontWeight.w700,
                  color: selected ? AppColors.indigo600 : _inkPrimary,
                ),
              ),
            ),
            if (selected)
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(
                  LucideIcons.check,
                  size: 16,
                  color: AppColors.indigo500,
                ),
              ),
          ],
        ),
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
