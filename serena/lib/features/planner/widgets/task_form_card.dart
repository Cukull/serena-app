// ignore_for_file: public_member_api_docs
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/validators/validators.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/task.dart';

String _safeFormatDate(DateTime date) {
  try {
    return DateFormat('d MMM yyyy', 'id').format(date);
  } catch (_) {
    try {
      return DateFormat('d MMM yyyy', 'id_ID').format(date);
    } catch (_) {
      return DateFormat('d MMM yyyy').format(date);
    }
  }
}

/// Tombol aksi form tugas (`Simpan Tugas` + `Batal`) sesuai `serena-web`.
class TaskFormSubmitActions extends StatelessWidget {
  const TaskFormSubmitActions({
    required this.submitLabel,
    required this.onSubmit,
    required this.onCancel,
    super.key,
  });

  final String submitLabel;
  final VoidCallback? onSubmit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final enabled = onSubmit != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Opacity(
          opacity: enabled ? 1 : 0.65,
          child: GestureDetector(
            onTap: onSubmit,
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
                submitLabel,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onCancel,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: Text(
                'Batal',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Form 7-grup Serena untuk Tambah Tugas & Edit Tugas selaras `serena-web`.
class TaskFormCard extends StatelessWidget {
  const TaskFormCard({
    required this.titleController,
    required this.courseController,
    required this.lecturerController,
    required this.locationDetailController,
    required this.descriptionController,
    required this.taskType,
    required this.onTaskTypeChanged,
    required this.priority,
    required this.onPriorityChanged,
    required this.locationChannel,
    required this.onLocationChannelChanged,
    required this.selectedCategoryId,
    required this.onCategoryChanged,
    required this.deadlineDate,
    required this.deadlineTime,
    required this.onPickDate,
    required this.onPickTime,
    required this.onClearDeadline,
    required this.reminderEnabled,
    required this.onReminderChanged,
    required this.reminderMinutesBefore,
    required this.onReminderPresetChanged,
    required this.onAddCategory,
    required this.onDirty,
    this.isEdit = false,
    this.status = TaskStatus.pending,
    this.onStatusChanged,
    this.progress = 0,
    this.onProgressChanged,
    this.bottomActions,
    super.key,
  });

  final TextEditingController titleController;
  final TextEditingController courseController;
  final TextEditingController lecturerController;
  final TextEditingController locationDetailController;
  final TextEditingController descriptionController;

  final TaskType taskType;
  final ValueChanged<TaskType> onTaskTypeChanged;
  final TaskPriority priority;
  final ValueChanged<TaskPriority> onPriorityChanged;
  final LocationChannel locationChannel;
  final ValueChanged<LocationChannel> onLocationChannelChanged;
  final String? selectedCategoryId;
  final ValueChanged<String?> onCategoryChanged;

  final DateTime? deadlineDate;
  final TimeOfDay? deadlineTime;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final VoidCallback onClearDeadline;

  final bool reminderEnabled;
  final ValueChanged<bool> onReminderChanged;
  final int reminderMinutesBefore;
  final ValueChanged<int> onReminderPresetChanged;

  final VoidCallback onAddCategory;
  final VoidCallback onDirty;

  final bool isEdit;
  final TaskStatus status;
  final ValueChanged<TaskStatus>? onStatusChanged;
  final int progress;
  final ValueChanged<int>? onProgressChanged;
  final Widget? bottomActions;

  static const _reminderOptions = [
    (minutes: 30, label: '30 mnt'),
    (minutes: 60, label: '1 jam'),
    (minutes: 1440, label: '1 hari'),
  ];

  InputDecoration _inputDecoration(String hint) {
    const borderSide = BorderSide(color: AppColors.rgbaCoolBorder90);
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        color: AppColors.slatePeriwinkle,
      ),
      filled: true,
      fillColor: AppColors.surfaceInput,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: borderSide,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: borderSide,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.indigo500, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<TaskController>();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: AppColors.rgbaCobalt12,
            offset: Offset(0, 8),
            blurRadius: 30,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _FieldLabel('NAMA TUGAS'),
          const SizedBox(height: 6),
          TextFormField(
            controller: titleController,
            onChanged: (_) => onDirty(),
            validator: (v) =>
                AppValidators.required(v, 'Nama tugas wajib diisi'),
            decoration: _inputDecoration('Contoh: Tugas Akhir UI/UX'),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('JENIS TUGAS'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in TaskType.values)
                _ChoicePill(
                  label: t.label,
                  selected: taskType == t,
                  onTap: () {
                    onDirty();
                    onTaskTypeChanged(t);
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          const _FieldLabel('PRIORITAS'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in TaskPriority.values)
                _PriorityPill(
                  priority: p,
                  selected: priority == p,
                  onTap: () {
                    onDirty();
                    onPriorityChanged(p);
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _FieldLabel('MATA KULIAH'),
              GestureDetector(
                onTap: onAddCategory,
                child: Text(
                  '+ Kategori',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          const _FieldSubtitle(
            'Opsional: tambahkan mata kuliah seperti pada jadwal',
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: courseController,
                  onChanged: (_) => onDirty(),
                  decoration: _inputDecoration('Mata kuliah'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: lecturerController,
                  onChanged: (_) => onDirty(),
                  decoration: _inputDecoration('Nama dosen'),
                ),
              ),
            ],
          ),
          Obx(() {
            if (c.categories.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cat in c.categories)
                    _ChoicePill(
                      label: cat.name,
                      selected: selectedCategoryId == cat.id,
                      onTap: () {
                        onDirty();
                        onCategoryChanged(
                          selectedCategoryId == cat.id ? null : cat.id,
                        );
                      },
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          const _FieldLabel('DETAIL TUGAS'),
          const SizedBox(height: 2),
          const _FieldSubtitle(
            'Tambahkan tugas tanpa harus membuat mata kuliah terlebih dahulu',
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _PickerTile(
                  icon: LucideIcons.calendarDays,
                  label: deadlineDate == null
                      ? 'Pilih tanggal'
                      : _safeFormatDate(deadlineDate!),
                  onTap: onPickDate,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PickerTile(
                  icon: LucideIcons.clock,
                  label: deadlineTime == null
                      ? 'Pilih jam'
                      : '${deadlineTime!.hour.toString().padLeft(2, '0')}:'
                          '${deadlineTime!.minute.toString().padLeft(2, '0')}',
                  onTap: onPickTime,
                ),
              ),
              if (deadlineDate != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onClearDeadline,
                  icon: const Icon(LucideIcons.x, size: 18),
                  tooltip: 'Hapus tanggal',
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: _FieldLabel('PENGINGAT')),
              AppSwitch(
                value: reminderEnabled,
                semanticLabel: 'Aktifkan pengingat',
                onChanged: (v) {
                  onDirty();
                  onReminderChanged(v);
                },
              ),
            ],
          ),
          if (reminderEnabled) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final opt in _reminderOptions)
                  _ChoicePill(
                    label: '${opt.label} sebelum',
                    selected: reminderMinutesBefore == opt.minutes,
                    onTap: () {
                      onDirty();
                      onReminderPresetChanged(opt.minutes);
                    },
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          const _FieldLabel('LOKASI / PENGIRIMAN'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final ch in LocationChannel.values)
                _ChoicePill(
                  label: ch.label,
                  selected: locationChannel == ch,
                  onTap: () {
                    onDirty();
                    onLocationChannelChanged(ch);
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: locationDetailController,
            onChanged: (_) => onDirty(),
            decoration: _inputDecoration(
              locationChannel == LocationChannel.room
                  ? 'Contoh: Ruang E12'
                  : 'Contoh: Ruang E12 / lms.university.ac.id',
            ),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('CATATAN (OPSIONAL)'),
          const SizedBox(height: 6),
          TextFormField(
            controller: descriptionController,
            onChanged: (_) => onDirty(),
            maxLines: 3,
            decoration: _inputDecoration(
              'Tambahkan catatan, pengingat, atau tautan tambahan...',
            ),
          ),
          if (isEdit && onStatusChanged != null && onProgressChanged != null) ...[
            const SizedBox(height: 16),
            const _FieldLabel('STATUS & PROGRES'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in TaskStatus.values)
                  _ChoicePill(
                    label: s.label,
                    selected: status == s,
                    onTap: () {
                      onDirty();
                      onStatusChanged!(s);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Progres', style: AppTypography.label),
                Text(
                  '$progress%',
                  style: AppTypography.label.copyWith(color: AppColors.primary),
                ),
              ],
            ),
            Slider(
              value: progress.toDouble(),
              min: 0,
              max: 100,
              divisions: 20,
              activeColor: AppColors.primary,
              onChanged: (v) {
                onDirty();
                onProgressChanged!(v.round());
              },
            ),
          ],
          if (bottomActions != null) ...[
            const SizedBox(height: 20),
            bottomActions!,
          ],
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: AppColors.slatePeriwinkle,
        letterSpacing: 0.4,
      ),
    );
  }
}

class _FieldSubtitle extends StatelessWidget {
  const _FieldSubtitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 10,
        color: AppColors.textMuted,
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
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
          color: selected ? AppColors.deepBlue : AppColors.slate100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.deepBlue
                : AppColors.rgbaSoftBorder60,
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: AppColors.rgbaBlue25,
                    offset: Offset(0, 4),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.slate600,
          ),
        ),
      ),
    );
  }
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({
    required this.priority,
    required this.selected,
    required this.onTap,
  });

  final TaskPriority priority;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (activeColor, shadowColor) = switch (priority) {
      TaskPriority.urgent => (
          AppColors.red500,
          AppColors.rgbaRed500Alpha25,
        ),
      TaskPriority.high || TaskPriority.medium => (
          AppColors.warning,
          AppColors.rgbaWarning25,
        ),
      TaskPriority.low => (
          AppColors.emerald,
          AppColors.rgbaEmerald25,
        ),
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? activeColor : AppColors.slate100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? activeColor
                : AppColors.rgbaSoftBorder60,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: shadowColor,
                    offset: const Offset(0, 4),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: selected ? AppColors.white : activeColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              priority.label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.white : AppColors.slate600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.rgbaCoolBorder90,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.deepBlue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
