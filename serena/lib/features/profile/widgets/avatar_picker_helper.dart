import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:serena/controllers/user_controller.dart';
import 'package:serena/core/widgets/app_ui.dart';

const int _maxAvatarBytes = 5 * 1024 * 1024;

/// Memilih gambar galeri (maks 5 MB) dan mengunggahnya ke Supabase Storage
/// melalui [UserController.uploadAvatar].
Future<void> pickAndUploadAvatar(BuildContext context) async {
  if (!Get.isRegistered<UserController>()) {
    showAppToast(
      context,
      'Layanan profil belum siap.',
      type: AppFeedbackType.warning,
    );
    return;
  }

  final picker = ImagePicker();
  XFile? picked;
  try {
    picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
  } on Object {
    if (context.mounted) {
      showAppToast(
        context,
        'Gagal membuka galeri.',
        type: AppFeedbackType.error,
      );
    }
    return;
  }

  if (picked == null) return;
  final file = File(picked.path);
  final size = await file.length();
  if (size > _maxAvatarBytes) {
    if (context.mounted) {
      showAppToast(
        context,
        'Ukuran foto maksimal 5 MB.',
        type: AppFeedbackType.warning,
      );
    }
    return;
  }

  final url = await Get.find<UserController>().uploadAvatar(file);
  if (!context.mounted) return;
  if (url != null) {
    showAppToast(
      context,
      'Foto profil diperbarui ✓',
      type: AppFeedbackType.success,
    );
  } else {
    showAppToast(
      context,
      'Gagal mengunggah foto profil.',
      type: AppFeedbackType.error,
    );
  }
}
