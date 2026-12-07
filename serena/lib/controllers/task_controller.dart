import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/models/task.dart';
import 'package:serena/models/task_category.dart';
import 'package:serena/repositories/category_repository.dart';
import 'package:serena/repositories/task_repository.dart';

/// CRUD task + kategori + filter status & planner tab state.
class TaskController extends GetxController {
  TaskController({required this.repo, CategoryRepository? categoryRepo})
      : _categoryRepo = categoryRepo;

  final TaskRepository repo;
  final CategoryRepository? _categoryRepo;

  final tasks = <Task>[].obs;
  final categories = <TaskCategory>[].obs;
  final selectedCategoryId = RxnString();
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final filter = Rxn<TaskStatus>();
  final plannerTab = 0.obs;

  Worker? _authWorker;

  CategoryRepository? get _catRepo {
    if (_categoryRepo != null) return _categoryRepo;
    if (Get.isRegistered<CategoryRepository>()) {
      return Get.find<CategoryRepository>();
    }
    return null;
  }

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
          _loadForUser(uid);
        }
      });
    }

    final uid = _uid;
    if (uid != null) {
      _loadForUser(uid);
    }
  }

  @override
  void onClose() {
    _authWorker?.dispose();
    super.onClose();
  }

  void _loadForUser(String uid) {
    final local = repo.getLocalTasks(uid);
    if (local.isNotEmpty) {
      tasks.value = local;
    }
    fetchTasks();
    fetchCategories();
  }

  void clear() {
    tasks.clear();
    categories.clear();
    selectedCategoryId.value = null;
    filter.value = null;
    plannerTab.value = 0;
    errorMessage.value = null;
    isLoading.value = false;
  }

  List<Task> get visibleTasks {
    final f = filter.value;
    final cat = selectedCategoryId.value;
    return tasks.where((t) {
      if (f != null && t.status != f) return false;
      if (cat != null && t.categoryId != cat) return false;
      return true;
    }).toList();
  }

  Future<void> fetchTasks() async {
    final uid = _uid;
    if (uid == null) {
      tasks.clear();
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      tasks.value = await repo.fetchTasks(uid);
    } on Object {
      final cached = repo.getLocalTasks(uid);
      if (cached.isNotEmpty) {
        tasks.value = cached;
      } else {
        errorMessage.value = 'Gagal memuat task.';
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCategories() async {
    final uid = _uid;
    final catRepo = _catRepo;
    if (uid == null || catRepo == null) return;
    try {
      categories.value = await catRepo.fetchCategories(uid);
    } on Object catch (e) {
      debugPrint('fetchCategories error: $e');
    }
  }

  Future<TaskCategory?> createCategory(String name) async {
    final uid = _uid;
    final catRepo = _catRepo;
    final clean = name.trim();
    if (uid == null || catRepo == null || clean.isEmpty) return null;
    try {
      final created = await catRepo.createCategory(userId: uid, name: clean);
      categories.add(created);
      return created;
    } on Object catch (e) {
      debugPrint('createCategory error: $e');
      return null;
    }
  }

  Future<bool> createTask({
    required String title,
    String? description,
    DateTime? deadline,
    TaskPriority priority = TaskPriority.medium,
    TaskType taskType = TaskType.task,
    String? categoryId,
    String? courseName,
    String? lecturer,
    LocationChannel? locationChannel,
    String? locationDetail,
    DateTime? scheduledStart,
    DateTime? scheduledEnd,
    DateTime? reminderAt,
  }) async {
    final uid = _uid;
    if (uid == null) return false;
    isLoading.value = true;
    try {
      final task = Task(
        id: '',
        userId: uid,
        categoryId: categoryId,
        title: title,
        description: description,
        taskType: taskType,
        courseName: courseName,
        lecturer: lecturer,
        locationChannel: locationChannel,
        locationDetail: locationDetail,
        scheduledStart: scheduledStart,
        scheduledEnd: scheduledEnd,
        deadline: deadline,
        priority: priority,
        reminderAt: reminderAt,
      );
      final created = await repo.createTask(task);
      final idx = tasks.indexWhere((t) => t.id == created.id);
      if (idx == -1) {
        tasks.insert(0, created);
      } else {
        tasks[idx] = created;
      }
      return true;
    } on Object {
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateTask(Task task) async {
    isLoading.value = true;
    try {
      final updated = await repo.updateTask(task);
      final idx = tasks.indexWhere((t) => t.id == updated.id);
      if (idx != -1) {
        tasks[idx] = updated;
      } else {
        await fetchTasks();
      }
      return true;
    } on Object {
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> setStatus(Task task, TaskStatus status) async {
    final isCompleting = status == TaskStatus.completed;
    final leavingCompleted =
        task.status == TaskStatus.completed && !isCompleting;
    final nextProgress = isCompleting
        ? 100
        : (leavingCompleted && task.progress >= 100 ? 0 : task.progress);

    final updated = task.copyWith(
      status: status,
      progress: nextProgress,
      completedAt: isCompleting ? DateTime.now().toUtc() : null,
      clearCompletedAt: !isCompleting,
    );
    return updateTask(updated);
  }

  Future<bool> updateProgress(Task task, int progress) async {
    final clamped = progress.clamp(0, 100);
    final nextStatus = clamped >= 100
        ? TaskStatus.completed
        : (clamped > 0 && task.status == TaskStatus.pending
            ? TaskStatus.inProgress
            : task.status);
    final updated = task.copyWith(
      progress: clamped,
      status: nextStatus,
      completedAt: nextStatus == TaskStatus.completed
          ? (task.completedAt ?? DateTime.now().toUtc())
          : null,
      clearCompletedAt: nextStatus != TaskStatus.completed,
    );
    return updateTask(updated);
  }

  Future<bool> snoozeTask(Task task, DateTime until) async {
    final updated = task.copyWith(
      snoozedUntil: until,
      reminderAt: until,
    );
    return updateTask(updated);
  }

  Future<bool> confirmSubmission(Task task) async {
    final now = DateTime.now().toUtc();
    final updated = task.copyWith(
      status: TaskStatus.completed,
      progress: 100,
      submittedAt: now,
      completedAt: now,
    );
    return updateTask(updated);
  }

  Future<bool> deleteTask(String id) async {
    final uid = _uid;
    isLoading.value = true;
    try {
      await repo.deleteTask(id, userId: uid);
      tasks.removeWhere((t) => t.id == id);
      return true;
    } on Object {
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
