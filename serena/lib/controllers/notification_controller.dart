import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/models/app_notification.dart';
import 'package:serena/repositories/notification_repository.dart';

/// Mengelola daftar notifikasi & badge unread untuk Notification Center dan
/// Header.
class NotificationController extends GetxController {
  NotificationController({required this.repo});

  final NotificationRepository repo;

  final notifications = <AppNotification>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  Worker? _authWorker;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  String? get _uid {
    if (!Get.isRegistered<AuthController>()) return null;
    final auth = Get.find<AuthController>();
    return auth.user.value?.id ?? auth.authRepo.currentUserId;
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<AuthController>()) {
      final auth = Get.find<AuthController>();
      _authWorker = ever(auth.user, (profile) {
        final uid = profile?.id ?? auth.authRepo.currentUserId;
        if (uid == null) {
          clear();
        } else {
          fetchNotifications();
        }
      });
    }

    if (_uid != null) {
      fetchNotifications();
    }
  }

  @override
  void onClose() {
    _authWorker?.dispose();
    super.onClose();
  }

  void clear() {
    notifications.clear();
    errorMessage.value = null;
    isLoading.value = false;
  }

  Future<void> fetchNotifications() async {
    final uid = _uid;
    if (uid == null) {
      notifications.clear();
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      notifications.value = await repo.fetchNotifications(uid);
    } on Object catch (e) {
      debugPrint('fetchNotifications error: $e');
      errorMessage.value = 'Gagal memuat notifikasi.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(String id) async {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1 && !notifications[idx].isRead) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
    }
    try {
      await repo.markAsRead(id);
    } on Object catch (e) {
      debugPrint('markAsRead error: $e');
    }
  }

  Future<void> markAllAsRead() async {
    final uid = _uid;
    if (uid == null) return;
    notifications.value = [
      for (final n in notifications)
        if (n.isRead) n else n.copyWith(isRead: true),
    ];
    try {
      await repo.markAllAsRead(uid);
    } on Object catch (e) {
      debugPrint('markAllAsRead error: $e');
    }
  }
}
