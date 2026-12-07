import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/features/planner/confirm_submission_page.dart';
import 'package:serena/features/planner/create_task_page.dart';
import 'package:serena/features/planner/edit_task_page.dart';
import 'package:serena/features/planner/planner_page.dart';
import 'package:serena/features/planner/snooze_task_page.dart';
import 'package:serena/features/planner/task_detail_page.dart';
import 'package:serena/models/focus_session.dart';
import 'package:serena/models/profile.dart';
import 'package:serena/models/task.dart';
import 'package:serena/models/task_category.dart';
import 'package:serena/repositories/auth_repository.dart';
import 'package:serena/repositories/category_repository.dart';
import 'package:serena/repositories/focus_repository.dart';
import 'package:serena/repositories/profile_repository.dart';
import 'package:serena/repositories/task_repository.dart';
import 'package:serena/services/focus_shield_service.dart';
import 'package:serena/services/soundscape_service.dart';
import 'package:serena/widgets/focus_timer_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepo extends AuthRepository {
  @override
  Stream<AuthState> get authStateChanges => const Stream.empty();
  @override
  String? get currentUserId => 'test_user';
  @override
  Session? get currentSession => null;
}

class _FakeProfileRepo extends ProfileRepository {
  @override
  Future<Profile?> fetchProfile(String userId) async => const Profile(
        id: 'test_user',
        fullName: 'Test User',
      );
}

class _FakeTaskRepo extends TaskRepository {
  final List<Task> items = [];

  @override
  List<Task> getLocalTasks(String userId) => List<Task>.from(items);

  @override
  void saveLocalTasks(String userId, List<Task> tasks) {
    items
      ..clear()
      ..addAll(tasks);
  }

  @override
  Future<List<Task>> fetchTasks(String userId) async => List<Task>.from(items);

  @override
  Future<Task> updateTask(Task task) async {
    final idx = items.indexWhere((t) => t.id == task.id);
    if (idx != -1) items[idx] = task;
    return task;
  }
}

class _FakeCategoryRepo extends CategoryRepository {
  @override
  Future<List<TaskCategory>> fetchCategories(String userId) async => [];
}

class _FakeFocusRepo extends FocusRepository {
  final List<FocusSession> saved = [];

  @override
  List<FocusSession> getLocalSessions(String userId) =>
      List<FocusSession>.from(saved);

  @override
  Future<List<FocusSession>> fetchSessions(
    String userId, {
    int? limit = 30,
    DateTime? from,
    DateTime? to,
  }) async =>
      List<FocusSession>.from(saved);

  @override
  Future<FocusSession> insertSession(FocusSession session) async {
    final created = session.copyWith(id: 'fs_${saved.length + 1}');
    saved.insert(0, created);
    return created;
  }
}

class _NoopSoundscapeService extends SoundscapeService {
  @override
  Future<void> play(SoundscapeTrack track) async {}
  @override
  Future<void> setVolume(double volume) async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

class _NoopShieldService extends FocusShieldService {
  @override
  Future<void> enable() async {}
  @override
  Future<void> disable() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(Get.reset);

  testWidgets(
      'PlannerPage supports Month/Week switch, 3 tabs, and shows tasks without deadline',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final taskRepo = _FakeTaskRepo()
      ..items.add(
        const Task(
          id: 't_no_dl',
          userId: 'test_user',
          title: 'Baca Jurnal Referensi',
          courseName: 'Metodologi Riset',
        ),
      );

    Get.put(
      AuthController(
        authRepo: _FakeAuthRepo(),
        profileRepo: _FakeProfileRepo(),
      ),
    );
    Get.put(TaskController(repo: taskRepo, categoryRepo: _FakeCategoryRepo()));

    await tester.pumpWidget(const GetMaterialApp(home: PlannerPage()));
    await tester.pumpAndSettle();

    // Starts in Mingguan mode with toggle button to Bulanan
    expect(find.text('Atur Alur Belajarmu'), findsOneWidget);
    expect(find.text('Bulanan'), findsOneWidget);
    expect(find.text('TANPA TENGGAT'), findsOneWidget);
    expect(find.text('Baca Jurnal Referensi'), findsOneWidget);

    // Switch to Bulanan using the same header toggle button
    await tester.tap(find.text('Bulanan'));
    await tester.pumpAndSettle();
    expect(find.text('Atur Alur Belajarmu'), findsNothing);
    expect(find.text('Mingguan'), findsOneWidget);

    // Switch back to Mingguan using the same toggle button
    await tester.tap(find.text('Mingguan'));
    await tester.pumpAndSettle();
    expect(find.text('Atur Alur Belajarmu'), findsOneWidget);

    await tester.tap(find.text('Batas Waktu'));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan Tugas'), findsOneWidget);

    await tester.tap(find.text('Tugas').last);
    await tester.pumpAndSettle();
    expect(find.text('Baca Jurnal Referensi'), findsOneWidget);
  });

  testWidgets('EditTaskPage opens task with past deadline without crashing',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final taskRepo = _FakeTaskRepo()
      ..items.add(
        Task(
          id: 't_past',
          userId: 'test_user',
          title: 'Tugas Lampau',
          deadline: DateTime(2023, 1, 15, 23, 59),
        ),
      );

    Get.put(
      AuthController(
        authRepo: _FakeAuthRepo(),
        profileRepo: _FakeProfileRepo(),
      ),
    );
    Get.put(TaskController(repo: taskRepo, categoryRepo: _FakeCategoryRepo()));

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: Routes.plannerEdit.replaceFirst(':id', 't_past'),
        getPages: [
          GetPage(
            name: Routes.plannerEdit,
            page: () => const EditTaskPage(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ubah Tugas'), findsOneWidget);
    expect(find.text('Tugas Lampau'), findsOneWidget);
  });

  testWidgets('TaskDetailPage updates reactively when TaskController changes',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final taskRepo = _FakeTaskRepo()
      ..items.add(
        const Task(
          id: 't_1',
          userId: 'test_user',
          title: 'Judul Awal',
        ),
      );

    Get.put(
      AuthController(
        authRepo: _FakeAuthRepo(),
        profileRepo: _FakeProfileRepo(),
      ),
    );
    final taskCtrl = Get.put(
      TaskController(repo: taskRepo, categoryRepo: _FakeCategoryRepo()),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: Routes.plannerDetail.replaceFirst(':id', 't_1'),
        getPages: [
          GetPage(
            name: Routes.plannerDetail,
            page: () => const TaskDetailPage(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Judul Awal'), findsOneWidget);

    taskCtrl.tasks[0] = taskCtrl.tasks[0].copyWith(title: 'Judul Terbaru');
    await tester.pump();
    expect(find.text('Judul Terbaru'), findsOneWidget);
  });

  test('FocusController transitions, tracks Focus Shield distractions, and saves session',
      () async {
    Get.put(
      AuthController(
        authRepo: _FakeAuthRepo(),
        profileRepo: _FakeProfileRepo(),
      ),
    )..user.value = const Profile(id: 'test_user', fullName: 'Test User');

    final focusRepo = _FakeFocusRepo();
    final focusCtrl = Get.put(
      FocusController(
        repo: focusRepo,
        soundscapeService: _NoopSoundscapeService(),
        shieldService: _NoopShieldService(),
        enablePersistence: false,
      ),
    );

    const linkedTask = Task(
      id: 't_focus',
      userId: 'test_user',
      title: 'Kerjakan Laporan Bab 4',
    );

    focusCtrl.start(
      FocusMode.pomodoro,
      25,
      breakMins: 5,
      task: linkedTask,
      shield: true,
    );
    expect(focusCtrl.phase.value, FocusPhase.running);
    expect(focusCtrl.activeTask.value?.id, 't_focus');

    focusCtrl.didChangeAppLifecycleState(AppLifecycleState.paused);
    expect(focusCtrl.distractionCount.value, 1);

    focusCtrl.pause();
    expect(focusCtrl.phase.value, FocusPhase.paused);

    focusCtrl.resume();
    expect(focusCtrl.phase.value, FocusPhase.running);

    await focusCtrl.finish();
    expect(focusCtrl.phase.value, FocusPhase.completed);
    expect(focusRepo.saved.length, 1);
    expect(focusRepo.saved.first.taskId, 't_focus');
    expect(focusRepo.saved.first.focusShieldEnabled, isTrue);

    focusCtrl.startBreak();
    expect(focusCtrl.phase.value, FocusPhase.breakTime);

    focusCtrl.skipBreak();
    expect(focusCtrl.phase.value, FocusPhase.idle);
  });

  testWidgets('FocusTimerView renders real task picker without dummy task text',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    Get.put(
      AuthController(
        authRepo: _FakeAuthRepo(),
        profileRepo: _FakeProfileRepo(),
      ),
    );
    Get.put(
      TaskController(
        repo: _FakeTaskRepo(),
        categoryRepo: _FakeCategoryRepo(),
      ),
    );
    Get.put(
      FocusController(
        repo: _FakeFocusRepo(),
        soundscapeService: _NoopSoundscapeService(),
        shieldService: _NoopShieldService(),
        enablePersistence: false,
      ),
    );

    await tester.pumpWidget(
      const GetMaterialApp(
        home: FocusTimerView(
          mode: FocusMode.pomodoro,
          initialMinutes: 25,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fokus Umum (tanpa tugas)'), findsOneWidget);
    expect(find.text('SISTEM BASIS DATA · DR. LIA'), findsNothing);
    expect(find.text('Tugas Database'), findsNothing);
    expect(find.text('SOUNDSCAPE AMBIENT'), findsOneWidget);
    expect(find.text('Focus Shield'), findsOneWidget);
  });

  testWidgets('CreateTaskPage opens Serena calendar sheet matching PlannerPage',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    Get.put(
      AuthController(
        authRepo: _FakeAuthRepo(),
        profileRepo: _FakeProfileRepo(),
      ),
    );
    Get.put(
      TaskController(
        repo: _FakeTaskRepo(),
        categoryRepo: _FakeCategoryRepo(),
      ),
    );

    await tester.pumpWidget(const GetMaterialApp(home: CreateTaskPage()));
    await tester.pumpAndSettle();

    final dateBtn = find.text('Pilih tanggal');
    await tester.ensureVisible(dateBtn);
    await tester.tap(dateBtn);
    await tester.pumpAndSettle();

    // Serena calendar sheet headers & quick chips appear
    expect(find.text('Hari ini'), findsOneWidget);
    expect(find.text('Besok'), findsOneWidget);
    expect(find.text('Min'), findsOneWidget);
    expect(find.text('Sen'), findsOneWidget);

    await tester.tap(find.text('Besok'));
    await tester.pumpAndSettle();

    final confirmBtn = find.text('Pilih Tanggal').last;
    await tester.ensureVisible(confirmBtn);
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    // Date pill updated from placeholder 'Pilih tanggal'
    expect(find.text('Pilih tanggal'), findsNothing);

    // Tap 'Pilih jam' to verify Serena-themed TimePicker opens cleanly
    final timeBtn = find.text('23:59');
    await tester.ensureVisible(timeBtn);
    await tester.tap(timeBtn);
    await tester.pumpAndSettle();

    expect(find.text('PILIH JAM'), findsOneWidget);
    expect(find.text('Pilih'), findsOneWidget);
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'ConfirmSubmissionPage matches serena-web layout and confirms task',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    final repo = _FakeTaskRepo()
      ..items.add(
        Task(
          id: 'task-confirm-1',
          userId: 'test_user',
          title: 'Tugas Database',
          courseName: 'Sistem Basis Data',
          lecturer: 'Dr. Lia',
          locationChannel: LocationChannel.lms,
          locationDetail: 'Sistem Basis Data',
          deadline: DateTime(now.year, now.month, now.day, 23, 59),
          progress: 60,
        ),
      );
    Get.put(
      AuthController(
        authRepo: _FakeAuthRepo(),
        profileRepo: _FakeProfileRepo(),
      ),
    );
    final taskController = Get.put(
      TaskController(
        repo: repo,
        categoryRepo: _FakeCategoryRepo(),
      ),
    );
    taskController.tasks.assignAll(repo.items);

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/planner/confirm/task-confirm-1',
        getPages: [
          GetPage(
            name: Routes.plannerConfirm,
            page: () => const ConfirmSubmissionPage(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Pengumpulan'), findsOneWidget);
    expect(find.text('Jadwal Mingguan > Tugas Database'), findsOneWidget);
    expect(find.text('Periksa sebelum konfirmasi'), findsOneWidget);
    expect(find.text('SISTEM BASIS DATA · DR. LIA'), findsOneWidget);
    expect(find.text('Tugas Database'), findsOneWidget);
    expect(find.text('Hari ini · 23:59 · LMS'), findsOneWidget);
    expect(find.text('TUJUAN PENGUMPULAN'), findsOneWidget);
    expect(find.textContaining('LMS - Sistem Basis Data'), findsOneWidget);
    expect(find.textContaining('Dr. Lia'), findsOneWidget);
    expect(find.text('YANG PERLU DIPERIKSA'), findsOneWidget);
    expect(
      find.text('Berkas tugas yang benar dan versi terbaru'),
      findsOneWidget,
    );
    expect(find.text('Nama serta identitas pada berkas'), findsOneWidget);
    expect(find.text('Tenggat hari ini, pukul 23:59'), findsOneWidget);
    expect(find.text('Kembali'), findsOneWidget);

    final submitBtn = find.text('✓ Konfirmasi Pengumpulan');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Pengumpulan Terkonfirmasi'), findsOneWidget);
    expect(find.text('Pengumpulan terkonfirmasi'), findsOneWidget);
    expect(find.text('Terkonfirmasi'), findsOneWidget);
    expect(find.text('Kembali ke Jadwal'), findsOneWidget);
    expect(taskController.tasks.first.progress, 100);
  });

  testWidgets('SnoozeTaskPage matches serena-web layout and saves reminder',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    final repo = _FakeTaskRepo()
      ..items.add(
        Task(
          id: 'task-snooze-1',
          userId: 'test_user',
          title: 'Tugas Database',
          courseName: 'Sistem Basis Data',
          lecturer: 'Dr. Lia',
          locationChannel: LocationChannel.lms,
          deadline: DateTime(now.year, now.month, now.day, 23, 59),
          progress: 20,
        ),
      );
    Get.put(
      AuthController(
        authRepo: _FakeAuthRepo(),
        profileRepo: _FakeProfileRepo(),
      ),
    );
    final taskController = Get.put(
      TaskController(
        repo: repo,
        categoryRepo: _FakeCategoryRepo(),
      ),
    );
    taskController.tasks.assignAll(repo.items);

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/planner/snooze/task-snooze-1',
        getPages: [
          GetPage(
            name: Routes.plannerSnooze,
            page: () => const SnoozeTaskPage(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tunda Tugas'), findsOneWidget);
    expect(find.text('Mau lanjut kapan?'), findsOneWidget);
    expect(find.text('INGATKAN SAYA'), findsOneWidget);
    expect(find.text('30 menit lagi'), findsOneWidget);

    final saveBtn = find.text('🔔 Simpan Pengingat');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(find.text('Penundaan Tersimpan'), findsOneWidget);
    expect(find.text('Penundaan tersimpan'), findsOneWidget);
  });
}
