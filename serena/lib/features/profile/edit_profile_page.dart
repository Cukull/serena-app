import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/controllers/user_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/utils/streak_calculator.dart';
import 'package:serena/core/validators/validators.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/features/planner/widgets/serena_calendar_sheet.dart';
import 'package:serena/features/profile/widgets/avatar_picker_helper.dart';
import 'package:serena/models/focus_session.dart';
import 'package:serena/models/task.dart';

String _formatIndonesianDate(DateTime date) {
  try {
    return DateFormat('d MMMM yyyy', 'id').format(date);
  } catch (_) {
    try {
      return DateFormat('d MMMM yyyy', 'id_ID').format(date);
    } catch (_) {
      return DateFormat('d MMM yyyy').format(date);
    }
  }
}

/// Info Pribadi — terhubung ke UserController & Supabase (`profiles`).
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  static const int _maxChips = 12;
  static const int _maxChipLength = 20;

  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _dob;
  late final TextEditingController _uni;
  late final TextEditingController _major;
  late final TextEditingController _nim;
  final _newChip = TextEditingController();

  late List<String> _chips;
  DateTime? _selectedDob;
  String? _initialEmail;

  final _errors = <String, String?>{};
  final _saved = <TextEditingController, String>{};
  DateTime? _savedDob;
  bool _editing = false;
  bool _addingChip = false;

  List<TextEditingController> get _controllers => [
        _name,
        _email,
        _phone,
        _dob,
        _uni,
        _major,
        _nim,
      ];

  @override
  void initState() {
    super.initState();
    final profile = Get.isRegistered<UserController>()
        ? Get.find<UserController>().profile
        : (Get.isRegistered<AuthController>()
            ? Get.find<AuthController>().user.value
            : null);

    _initialEmail = profile?.email;
    _selectedDob = profile?.dateOfBirth;
    _name = TextEditingController(text: profile?.fullName ?? '');
    _email = TextEditingController(text: profile?.email ?? '');
    _phone = TextEditingController(text: profile?.phone ?? '');
    _dob = TextEditingController(
      text: _selectedDob == null ? '' : _formatIndonesianDate(_selectedDob!),
    );
    _uni = TextEditingController(text: profile?.university ?? '');
    _major = TextEditingController(text: profile?.major ?? '');
    _nim = TextEditingController(text: profile?.nim ?? '');
    _chips = List<String>.from(profile?.interests ?? const []);
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    _newChip.dispose();
    super.dispose();
  }

  void _startEditing() {
    _saved.clear();
    for (final controller in _controllers) {
      _saved[controller] = controller.text;
    }
    _savedDob = _selectedDob;
    setState(() {
      _editing = true;
      _errors.clear();
    });
  }

  void _cancelEditing() {
    _saved.forEach((controller, text) => controller.text = text);
    _selectedDob = _savedDob;
    setState(() {
      _editing = false;
      _errors.clear();
      _addingChip = false;
    });
  }

  Future<void> _pickDob() async {
    final picked = await showSerenaDatePicker(
      context,
      initialDate: _selectedDob ?? DateTime(2003, 1, 1),
    );
    if (picked != null) {
      setState(() {
        _selectedDob = picked;
        _dob.text = _formatIndonesianDate(picked);
      });
    }
  }

  Future<void> _save() async {
    final errors = <String, String?>{};
    final nameErr = AppValidators.required(_name.text, 'Nama wajib diisi.');
    if (nameErr != null) errors['name'] = nameErr;

    final emailErr = AppValidators.email(_email.text);
    if (emailErr != null) errors['email'] = emailErr;

    final phoneErr = AppValidators.phone(_phone.text);
    if (phoneErr != null) errors['phone'] = phoneErr;

    if (errors.isNotEmpty) {
      setState(() => _errors..clear()..addAll(errors));
      return;
    }

    final newEmail = _email.text.trim();
    final emailChanged =
        _initialEmail != null && _initialEmail!.trim() != newEmail;

    var ok = true;
    if (Get.isRegistered<UserController>()) {
      ok = await Get.find<UserController>().updateProfile(
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        dateOfBirth: _selectedDob,
        university: _uni.text.trim(),
        major: _major.text.trim(),
        nim: _nim.text.trim(),
        interests: _chips,
      );
    }

    if (ok && emailChanged && Get.isRegistered<AuthController>()) {
      try {
        await Get.find<AuthController>().authRepo.updateEmail(newEmail);
        if (mounted) {
          showAppToast(
            context,
            'Cek inbox $newEmail untuk mengonfirmasi perubahan email.',
            type: AppFeedbackType.info,
          );
        }
      } on Object catch (e) {
        if (mounted) {
          showAppToast(
            context,
            'Profil disimpan, namun email gagal diubah: $e',
            type: AppFeedbackType.warning,
          );
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _editing = false;
      _errors.clear();
      _addingChip = false;
    });
    showAppToast(
      context,
      ok ? 'Perubahan tersimpan ✓' : 'Gagal menyimpan perubahan ke server.',
      type: ok ? AppFeedbackType.success : AppFeedbackType.error,
    );
  }

  Future<void> _addChip() async {
    final value = _newChip.text.trim();
    if (value.isEmpty) return;
    if (value.length > _maxChipLength) {
      showAppToast(
        context,
        'Maksimal $_maxChipLength karakter per minat.',
        type: AppFeedbackType.warning,
      );
      return;
    }
    if (_chips.length >= _maxChips) {
      showAppToast(
        context,
        'Maksimal $_maxChips minat.',
        type: AppFeedbackType.warning,
      );
      return;
    }
    if (_chips.any((c) => c.toLowerCase() == value.toLowerCase())) {
      showAppToast(
        context,
        'Minat itu sudah ada.',
        type: AppFeedbackType.warning,
      );
      return;
    }
    setState(() {
      _chips.add(value);
      _newChip.clear();
    });
    if (!_editing && Get.isRegistered<UserController>()) {
      await Get.find<UserController>().updateProfile(interests: _chips);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userCtrl =
        Get.isRegistered<UserController>() ? Get.find<UserController>() : null;

    return Scaffold(
      body: SerenaBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(),
                _identity(),
                _stats(),
                AppSectionHeader(
                  label: 'INFO DASAR',
                  action: _editing ? null : 'Ubah',
                  onAction: _startEditing,
                ),
                _fieldList(_basicFields),
                AppSectionHeader(
                  label: 'INFO AKADEMIK',
                  action: _editing ? null : 'Ubah',
                  onAction: _startEditing,
                ),
                _fieldList(_academicFields),
                AppSectionHeader(
                  label: 'MINAT & VIBES',
                  action: '+ Tambah',
                  onAction: () => setState(() => _addingChip = !_addingChip),
                ),
                _chipsCard(),
                if (_editing) ...[
                  const SizedBox(height: 22),
                  Obx(() {
                    final loading = userCtrl?.isLoading.value ?? false;
                    return AppFilledButton(
                      label: loading ? 'Menyimpan...' : 'Simpan perubahan',
                      onTap: loading ? null : _save,
                    );
                  }),
                  const SizedBox(height: 10),
                  AppFilledButton(
                    label: 'Batal',
                    style: AppButtonStyle.ghost,
                    onTap: _cancelEditing,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        AppCircleButton(
          icon: Icons.arrow_back_ios_new_rounded,
          iconSize: 18,
          semanticLabel: 'Kembali',
          onTap: () => Get.back<void>(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text('Info Pribadi', style: AppTypography.pageTitle),
        ),
        AppPillButton(
          label: _editing ? 'Batal' : 'Edit',
          onTap: _editing ? _cancelEditing : _startEditing,
        ),
      ],
    );
  }

  Widget _identity() {
    final hasAuth = Get.isRegistered<AuthController>();
    final hasUser = Get.isRegistered<UserController>();

    return Obx(() {
      final profile = hasAuth ? Get.find<AuthController>().user.value : null;
      final avatarUrl = profile?.avatarUrl;
      final uploading =
          hasUser ? Get.find<UserController>().isLoading.value : false;
      final hasPhoto = avatarUrl != null && avatarUrl.trim().isNotEmpty;
      final subtitleParts = <String>[
        'Mahasiswa',
        if (_major.text.trim().isNotEmpty) _major.text.trim(),
      ];

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 22),
        child: Column(
          children: [
            SizedBox(
              width: 104,
              height: 104,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 104,
                    height: 104,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.avatarRingGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.rgbaPowderBlue30,
                          offset: Offset(0, 8),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.skyBorderLight,
                        shape: BoxShape.circle,
                        image: hasPhoto
                            ? DecorationImage(
                                image: NetworkImage(avatarUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: uploading
                          ? const CircularProgressIndicator(strokeWidth: 2.5)
                          : hasPhoto
                              ? null
                              : const ClipOval(
                                  child: CustomPaint(
                                    size: Size.square(96),
                                    painter: _DefaultAvatarPainter(),
                                  ),
                                ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: 2,
                    child: GestureDetector(
                      onTap: () => pickAndUploadAvatar(context),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.white, width: 3),
                        ),
                        child: const Icon(
                          LucideIcons.camera,
                          size: 14,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _name.text.trim().isEmpty
                  ? (profile?.displayName ?? 'Pengguna Serena')
                  : _name.text.trim(),
              style: AppTypography.fieldValue.copyWith(
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitleParts.join(' · '),
              style: AppTypography.subtitle,
            ),
            InkWell(
              onTap: () => pickAndUploadAvatar(context),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Text('Ganti foto', style: AppTypography.actionLink),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _stats() {
    final hasTasks = Get.isRegistered<TaskController>();
    final hasFocus = Get.isRegistered<FocusController>();

    return Obx(() {
      final taskList =
          hasTasks ? Get.find<TaskController>().tasks.toList() : <Task>[];
      final sessionList = hasFocus
          ? Get.find<FocusController>().sessions.toList()
          : <FocusSession>[];

      final completedTasks =
          taskList.where((t) => t.status == TaskStatus.completed).length;
      final focusLabel =
          formatFocusMinutes(totalCompletedFocusMinutes(sessionList));
      final streak = calculateStreakDays(taskList, sessionList);

      return Row(
        children: [
          _stat('✅', '$completedTasks', 'Tugas selesai'),
          const SizedBox(width: 10),
          _stat('⏳', focusLabel, 'Waktu fokus'),
          const SizedBox(width: 10),
          _stat('🔥', '$streak', 'Hari beruntun'),
        ],
      );
    });
  }

  Widget _stat(String emoji, String value, String label) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        radius: 18,
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 4),
            Text(value, style: AppTypography.statBig),
            Text(label, style: AppTypography.subtitle.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  List<_FieldSpec> get _basicFields => [
        _FieldSpec('name', 'Nama lengkap', '👤', AppColors.tileBlue, _name),
        _FieldSpec('email', 'Email', '✉️', AppColors.tileViolet, _email),
        _FieldSpec('phone', 'Telepon', '📞', AppColors.tilePeach, _phone),
        _FieldSpec(
          'dob',
          'Tanggal lahir',
          '📅',
          AppColors.tileGreen,
          _dob,
          onTapEdit: _pickDob,
        ),
      ];

  List<_FieldSpec> get _academicFields => [
        _FieldSpec('uni', 'Universitas', '🏫', AppColors.tileBlue, _uni),
        _FieldSpec('major', 'Jurusan', '📘', AppColors.tileViolet, _major),
        _FieldSpec('nim', 'NIM', '🪪', AppColors.tilePeach, _nim),
      ];

  Widget _fieldList(List<_FieldSpec> fields) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Column(
        children: [
          for (var i = 0; i < fields.length; i++)
            _fieldRow(fields[i], last: i == fields.length - 1),
        ],
      ),
    );
  }

  Widget _fieldRow(_FieldSpec spec, {required bool last}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIconTile(
                background: spec.tint,
                child: Text(spec.emoji, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(spec.label, style: AppTypography.fieldLabel),
                    const SizedBox(height: 2),
                    if (_editing)
                      TextField(
                        controller: spec.controller,
                        readOnly: spec.onTapEdit != null,
                        onTap: spec.onTapEdit,
                        style: AppTypography.fieldValue.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: AppColors.glassInput,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          hintText: '-',
                          errorText: _errors[spec.key],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.divider,
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.divider,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      )
                    else
                      Text(
                        spec.controller.text.trim().isEmpty
                            ? 'Belum diisi'
                            : spec.controller.text,
                        style: AppTypography.fieldValue.copyWith(
                          color: spec.controller.text.trim().isEmpty
                              ? AppColors.textFaint
                              : AppColors.textPrimary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!last) const Divider(height: 1),
      ],
    );
  }

  Widget _chipsCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(14),
          child: _chips.isEmpty
              ? Text(
                  'Belum ada minat ditambahkan. Ketuk "+ Tambah" untuk menambahkan.',
                  style: AppTypography.subtitle,
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _chips.length; i++)
                      _chip(_chips[i], i % 4),
                  ],
                ),
        ),
        if (_addingChip) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: TextField(
                    controller: _newChip,
                    maxLength: _maxChipLength,
                    onSubmitted: (_) => _addChip(),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      hintText: 'Contoh: Fotografi',
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.divider,
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.divider,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _addChip,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryTint,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: AppColors.logoRing),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Tambah',
                    style: AppTypography.label.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _chip(String label, int variant) {
    final (background, border, text) = switch (variant) {
      0 => (
          AppColors.chipBlueBg,
          AppColors.chipBlueBorder,
          AppColors.chipBlueText,
        ),
      1 => (
          AppColors.chipVioletBg,
          AppColors.chipBorderSecondary,
          AppColors.chipVioletText,
        ),
      2 => (
          AppColors.chipGreenBg,
          AppColors.inputSuccessBorder,
          AppColors.chipGreenText,
        ),
      _ => (
          AppColors.chipPeachBg,
          AppColors.chipPeachBorder,
          AppColors.chipPeachText,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.chipLabel.copyWith(color: text),
            ),
          ),
          if (_editing) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => setState(() => _chips.remove(label)),
              child: Text(
                '✕',
                style: AppTypography.chipLabel.copyWith(color: text),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FieldSpec {
  const _FieldSpec(
    this.key,
    this.label,
    this.emoji,
    this.tint,
    this.controller, {
    this.onTapEdit,
  });

  final String key;
  final String label;
  final String emoji;
  final Color tint;
  final TextEditingController controller;
  final VoidCallback? onTapEdit;
}

class _DefaultAvatarPainter extends CustomPainter {
  const _DefaultAvatarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final headPaint = Paint()..color = AppColors.illusSkin;
    final shoulderPaint = Paint()..color = AppColors.heroBlue;

    canvas.drawCircle(Offset(w * 0.5, h * 0.37), w * 0.185, headPaint);
    final path = Path()
      ..moveTo(w * 0.11, h)
      ..quadraticBezierTo(w * 0.17, h * 0.66, w * 0.5, h * 0.66)
      ..quadraticBezierTo(w * 0.83, h * 0.66, w * 0.89, h)
      ..close();
    canvas.drawPath(path, shoulderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
