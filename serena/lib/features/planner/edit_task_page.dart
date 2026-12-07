import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/features/planner/widgets/serena_calendar_sheet.dart';
import 'package:serena/features/planner/widgets/task_form_card.dart';
import 'package:serena/models/task.dart';

class EditTaskPage extends StatefulWidget {
  const EditTaskPage({super.key});

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _course;
  late final TextEditingController _lecturer;
  late final TextEditingController _locationDetail;
  late final TextEditingController _description;

  late TaskType _taskType;
  late TaskPriority _priority;
  late LocationChannel _locationChannel;
  late TaskStatus _status;
  late int _progress;
  String? _categoryId;
  DateTime? _deadlineDate;
  TimeOfDay? _deadlineTime;
  bool _reminderEnabled = false;
  int _reminderMinutesBefore = 60;
  bool _dirty = false;
  Task? _task;

  @override
  void initState() {
    super.initState();
    _task = _find(Get.parameters['id'] ?? '');
    final t = _task;
    _title = TextEditingController(text: t?.title ?? '');
    _course = TextEditingController(text: t?.courseName ?? '');
    _lecturer = TextEditingController(text: t?.lecturer ?? '');
    _locationDetail = TextEditingController(text: t?.locationDetail ?? '');
    _description = TextEditingController(text: t?.description ?? '');

    _taskType = t?.taskType ?? TaskType.task;
    _priority = t?.priority ?? TaskPriority.medium;
    _locationChannel = t?.locationChannel ?? LocationChannel.lms;
    _status = t?.status ?? TaskStatus.pending;
    _progress = t?.progress ?? 0;
    _categoryId = t?.categoryId;

    final anchor = (t?.deadline ?? t?.scheduledStart)?.toLocal();
    if (anchor != null) {
      _deadlineDate = DateTime(anchor.year, anchor.month, anchor.day);
      _deadlineTime = TimeOfDay(hour: anchor.hour, minute: anchor.minute);
    } else {
      _deadlineTime = const TimeOfDay(hour: 23, minute: 59);
    }
    _reminderEnabled = t?.reminderAt != null;
  }

  @override
  void dispose() {
    _title.dispose();
    _course.dispose();
    _lecturer.dispose();
    _locationDetail.dispose();
    _description.dispose();
    super.dispose();
  }

  Task? _find(String id) {
    final tasks = Get.find<TaskController>().tasks;
    for (final t in tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> _pickDate() async {
    final tasks = Get.find<TaskController>().tasks.toList();
    final picked = await showSerenaDatePicker(
      context,
      initialDate: _deadlineDate ?? DateTime.now(),
      existingTasks: tasks,
    );
    if (picked != null) {
      setState(() {
        _deadlineDate = picked;
        _dirty = true;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showSerenaTimePicker(
      context,
      initialTime: _deadlineTime ?? const TimeOfDay(hour: 23, minute: 59),
    );
    if (picked != null) {
      setState(() {
        _deadlineTime = picked;
        _dirty = true;
      });
    }
  }

  DateTime? get _combinedDeadline {
    if (_deadlineDate == null) return null;
    final t = _deadlineTime ?? const TimeOfDay(hour: 23, minute: 59);
    return DateTime(
      _deadlineDate!.year,
      _deadlineDate!.month,
      _deadlineDate!.day,
      t.hour,
      t.minute,
    );
  }

  Future<void> _addCategorySheet() async {
    final catCtrl = TextEditingController();
    await showAppSheet(
      context,
      title: 'Kategori Baru',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppField(
            label: 'Nama Kategori',
            controller: catCtrl,
            hint: 'Contoh: Kuliah Semester 7',
          ),
          AppFilledButton(
            label: 'Simpan Kategori',
            onTap: () async {
              final created = await Get.find<TaskController>()
                  .createCategory(catCtrl.text);
              if (created != null && mounted) {
                setState(() {
                  _categoryId = created.id;
                  _dirty = true;
                });
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
    catCtrl.dispose();
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    return showAppConfirmDialog(
      context,
      title: 'Perubahan belum disimpan',
      message: 'Perubahan belum disimpan, keluar?',
      cancelLabel: 'Batal',
      confirmLabel: 'Keluar',
      isDestructive: true,
    );
  }

  Future<void> _submit() async {
    final task = _task;
    if (task == null) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final dl = _combinedDeadline;
    final reminderAt = (_reminderEnabled && dl != null)
        ? dl.subtract(Duration(minutes: _reminderMinutesBefore))
        : null;

    final updated = task.copyWith(
      title: _title.text.trim(),
      description: _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      taskType: _taskType,
      categoryId: _categoryId,
      clearCategoryId: _categoryId == null,
      courseName: _course.text.trim().isEmpty ? null : _course.text.trim(),
      lecturer: _lecturer.text.trim().isEmpty ? null : _lecturer.text.trim(),
      locationChannel: _locationChannel,
      locationDetail: _locationDetail.text.trim().isEmpty
          ? null
          : _locationDetail.text.trim(),
      scheduledStart:
          _taskType == TaskType.lecture ? dl : task.scheduledStart,
      deadline: dl,
      priority: _priority,
      status: _status,
      progress: _status == TaskStatus.completed ? 100 : _progress,
      reminderAt: reminderAt,
      completedAt: _status == TaskStatus.completed
          ? (task.completedAt ?? DateTime.now().toUtc())
          : null,
      clearCompletedAt: _status != TaskStatus.completed,
    );

    final ok = await Get.find<TaskController>().updateTask(updated);
    if (ok) {
      _dirty = false;
      Get.back<void>();
      AppSnackbar.success('Agenda diperbarui.', title: 'Berhasil');
    } else {
      AppSnackbar.error(
        'Agenda tidak tersimpan.',
        title: 'Gagal',
        context: mounted ? context : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<TaskController>();
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          Get.back<void>();
        }
      },
      child: Scaffold(
        body: SerenaBackground(
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    children: [
                      Semantics(
                        button: true,
                        label: 'Kembali',
                        child: GestureDetector(
                          onTap: () async {
                            if (await _confirmDiscard()) {
                              Get.back<void>();
                            }
                          },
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
                              Icons.chevron_left_rounded,
                              size: 20,
                              color: AppColors.textPrimary,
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
                              'Ubah Tugas',
                              style: AppTypography.h2.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Perbarui detail tugas di perencanamu',
                              style: AppTypography.subtitle.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.slatePeriwinkle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _task == null
                      ? const Center(child: Text('Tugas tidak ditemukan.'))
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                          child: Form(
                            key: _formKey,
                            child: TaskFormCard(
                              titleController: _title,
                              courseController: _course,
                              lecturerController: _lecturer,
                              locationDetailController: _locationDetail,
                              descriptionController: _description,
                              taskType: _taskType,
                              onTaskTypeChanged: (v) =>
                                  setState(() => _taskType = v),
                              priority: _priority,
                              onPriorityChanged: (v) =>
                                  setState(() => _priority = v),
                              locationChannel: _locationChannel,
                              onLocationChannelChanged: (v) =>
                                  setState(() => _locationChannel = v),
                              selectedCategoryId: _categoryId,
                              onCategoryChanged: (v) =>
                                  setState(() => _categoryId = v),
                              deadlineDate: _deadlineDate,
                              deadlineTime: _deadlineTime,
                              onPickDate: _pickDate,
                              onPickTime: _pickTime,
                              onClearDeadline: () => setState(() {
                                _deadlineDate = null;
                                _dirty = true;
                              }),
                              reminderEnabled: _reminderEnabled,
                              onReminderChanged: (v) =>
                                  setState(() => _reminderEnabled = v),
                              reminderMinutesBefore: _reminderMinutesBefore,
                              onReminderPresetChanged: (v) => setState(
                                () => _reminderMinutesBefore = v,
                              ),
                              onAddCategory: _addCategorySheet,
                              onDirty: () => _dirty = true,
                              isEdit: true,
                              status: _status,
                              onStatusChanged: (v) => setState(() {
                                _status = v;
                                if (v == TaskStatus.completed) {
                                  _progress = 100;
                                }
                              }),
                              progress: _progress,
                              onProgressChanged: (v) =>
                                  setState(() => _progress = v),
                              bottomActions: Obx(
                                () => TaskFormSubmitActions(
                                  submitLabel: c.isLoading.value
                                      ? 'Menyimpan...'
                                      : 'Simpan Perubahan',
                                  onSubmit: c.isLoading.value ? null : _submit,
                                  onCancel: () async {
                                    if (await _confirmDiscard()) {
                                      Get.back<void>();
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
