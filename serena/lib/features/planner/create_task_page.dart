import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/features/planner/widgets/serena_calendar_sheet.dart';
import 'package:serena/features/planner/widgets/task_form_card.dart';
import 'package:serena/models/task.dart';

class CreateTaskPage extends StatefulWidget {
  const CreateTaskPage({super.key});

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _course = TextEditingController();
  final _lecturer = TextEditingController();
  final _locationDetail = TextEditingController();
  final _description = TextEditingController();

  TaskType _taskType = TaskType.task;
  TaskPriority _priority = TaskPriority.medium;
  LocationChannel _locationChannel = LocationChannel.lms;
  String? _categoryId;
  DateTime? _deadlineDate;
  TimeOfDay? _deadlineTime = const TimeOfDay(hour: 23, minute: 59);
  bool _reminderEnabled = false;
  int _reminderMinutesBefore = 60;
  bool _dirty = false;

  @override
  void dispose() {
    _title.dispose();
    _course.dispose();
    _lecturer.dispose();
    _locationDetail.dispose();
    _description.dispose();
    super.dispose();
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
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final dl = _combinedDeadline;
    final reminderAt = (_reminderEnabled && dl != null)
        ? dl.subtract(Duration(minutes: _reminderMinutesBefore))
        : null;

    final ok = await Get.find<TaskController>().createTask(
      title: _title.text.trim(),
      description: _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      taskType: _taskType,
      categoryId: _categoryId,
      courseName: _course.text.trim().isEmpty ? null : _course.text.trim(),
      lecturer: _lecturer.text.trim().isEmpty ? null : _lecturer.text.trim(),
      locationChannel: _locationChannel,
      locationDetail: _locationDetail.text.trim().isEmpty
          ? null
          : _locationDetail.text.trim(),
      scheduledStart: _taskType == TaskType.lecture ? dl : null,
      deadline: dl,
      priority: _priority,
      reminderAt: reminderAt,
    );
    if (ok) {
      _dirty = false;
      Get.back<void>();
      AppSnackbar.success(
        'Agenda berhasil ditambahkan.',
        title: 'Berhasil',
      );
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
                              'Tambahkan Tugas Baru',
                              style: AppTypography.h2.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Isi detail untuk menambahkan tugas ke perencanamu',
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
                  child: SingleChildScrollView(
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
                        onReminderPresetChanged: (v) =>
                            setState(() => _reminderMinutesBefore = v),
                        onAddCategory: _addCategorySheet,
                        onDirty: () => _dirty = true,
                        bottomActions: Obx(
                          () => TaskFormSubmitActions(
                            submitLabel: c.isLoading.value
                                ? 'Menyimpan...'
                                : 'Simpan Tugas',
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
