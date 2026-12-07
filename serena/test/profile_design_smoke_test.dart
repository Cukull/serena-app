import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:serena/controllers/achievement_controller.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/controllers/user_controller.dart';
import 'package:serena/core/theme/app_theme.dart';
import 'package:serena/core/utils/streak_calculator.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/features/profile/achievements_page.dart';
import 'package:serena/features/profile/edit_profile_page.dart';
import 'package:serena/features/profile/profile_page.dart';
import 'package:serena/features/profile/settings_page.dart';
import 'package:serena/features/profile/stats_page.dart';
import 'package:serena/models/achievement.dart';
import 'package:serena/models/focus_session.dart';
import 'package:serena/models/profile.dart';
import 'package:serena/models/task.dart';
import 'package:serena/models/task_category.dart';
import 'package:serena/models/user_preferences.dart';
import 'package:serena/repositories/achievement_repository.dart';
import 'package:serena/repositories/auth_repository.dart';
import 'package:serena/repositories/category_repository.dart';
import 'package:serena/repositories/focus_repository.dart';
import 'package:serena/repositories/profile_repository.dart';
import 'package:serena/repositories/task_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepo extends AuthRepository {
  @override
  Stream<AuthState> get authStateChanges => const Stream.empty();
  @override
  String? get currentUserId => 'u_test';
  @override
  Session? get currentSession => null;
}

class _FakeProfileRepo extends ProfileRepository {
  Profile stored = const Profile(
    id: 'u_test',
    email: 'nabila@student.ac.id',
    fullName: 'Nabila Putri',
    university: 'USB YPKP',
    major: 'Informatika',
    interests: ['UI/UX', 'Coding'],
  );

  UserPreferences prefs = const UserPreferences(userId: 'u_test');

  @override
  Future<Profile?> fetchProfile(String userId) async => stored;

  @override
  Future<Profile> updateProfile(
    String userId, {
    String? email,
    String? fullName,
    String? avatarUrl,
    String? phone,
    DateTime? dateOfBirth,
    String? university,
    String? major,
    String? nim,
    List<String>? interests,
    bool? isActive,
    DateTime? deactivatedAt,
    DateTime? passwordUpdatedAt,
  }) async {
    stored = stored.copyWith(
      fullName: fullName,
      phone: phone,
      dateOfBirth: dateOfBirth,
      university: university,
      major: major,
      nim: nim,
      interests: interests,
    );
    return stored;
  }

  @override
  Future<UserPreferences> fetchPreferences(String userId) async => prefs;

  @override
  Future<UserPreferences> upsertPreferences(UserPreferences next) async {
    prefs = next;
    return prefs;
  }
}

class _FakeTaskRepo extends TaskRepository {
  final List<Task> items = [];

  @override
  List<Task> getLocalTasks(String userId) => List<Task>.from(items);

  @override
  void saveLocalTasks(String userId, List<Task> tasks) {}

  @override
  Future<List<Task>> fetchTasks(String userId) async => List<Task>.from(items);
}

class _FakeCategoryRepo extends CategoryRepository {
  @override
  Future<List<TaskCategory>> fetchCategories(String userId) async => [];
}

class _FakeFocusRepo extends FocusRepository {
  final List<FocusSession> items = [];

  @override
  List<FocusSession> getLocalSessions(String userId) =>
      List<FocusSession>.from(items);

  @override
  Future<List<FocusSession>> fetchSessions(
    String userId, {
    int? limit = 30,
    DateTime? from,
    DateTime? to,
  }) async =>
      List<FocusSession>.from(items);
}

class _FakeAchievementRepo extends AchievementRepository {
  @override
  Future<List<Achievement>> fetchAchievements() async => const [
        Achievement(
          id: 'a1',
          code: 'first_task',
          title: 'Langkah Pertama',
          description: 'Selesaikan 1 tugas',
          icon: 'check-circle',
          criteria: {'type': 'task_completed', 'target': 1},
        ),
        Achievement(
          id: 'a2',
          code: 'focus_3',
          title: 'Fokus 3x',
          description: 'Selesaikan 3 sesi fokus',
          icon: 'flame',
          criteria: {'type': 'focus_completed', 'target': 3},
        ),
      ];

  @override
  Future<List<UserAchievement>> fetchUserAchievements(String userId) async => [
        UserAchievement(
          userId: userId,
          achievementId: 'a1',
          progress: 1,
          unlockedAt: DateTime(2026, 12, 6),
        ),
      ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(Get.reset);

  void registerControllers({
    List<Task> tasks = const [],
    List<FocusSession> sessions = const [],
    UserPreferences? prefs,
  }) {
    final profileRepo = _FakeProfileRepo();
    if (prefs != null) profileRepo.prefs = prefs;
    final taskRepo = _FakeTaskRepo()..items.addAll(tasks);
    final focusRepo = _FakeFocusRepo()..items.addAll(sessions);

    final auth = Get.put(
      AuthController(
        authRepo: _FakeAuthRepo(),
        profileRepo: profileRepo,
      ),
    )..user.value = profileRepo.stored;

    Get
      ..put(UserController(repo: profileRepo))
      ..put(TaskController(repo: taskRepo, categoryRepo: _FakeCategoryRepo()))
      ..put(
        FocusController(
          repo: focusRepo,
          enablePersistence: false,
        ),
      )
      ..put(AchievementController(repo: _FakeAchievementRepo()));

    auth.user.value = profileRepo.stored;
  }

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      GetMaterialApp(theme: AppTheme.light, home: page),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  test('streak calculator & focus formatter compute accurately', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 10);
    final yesterday = today.subtract(const Duration(days: 1));
    final tasks = [
      Task(
        id: 't1',
        userId: 'u1',
        title: 'Task 1',
        status: TaskStatus.completed,
        completedAt: today,
      ),
    ];
    final sessions = [
      FocusSession(
        id: 'f1',
        userId: 'u1',
        mode: FocusMode.pomodoro,
        plannedMinutes: 25,
        actualMinutes: 25,
        startedAt: yesterday,
        status: FocusStatus.completed,
      ),
    ];

    expect(calculateStreakDays(tasks, sessions), 2);
    expect(formatFocusMinutes(0), '0m');
    expect(formatFocusMinutes(45), '45m');
    expect(formatFocusMinutes(120), '2j');
    expect(formatFocusMinutes(135), '2j 15m');
  });

  testWidgets('ProfilePage menampilkan data nyata tanpa dummy Yusup',
      (tester) async {
    registerControllers(
      tasks: [
        Task(
          id: 't1',
          userId: 'u_test',
          title: 'Tugas Real',
          status: TaskStatus.completed,
          completedAt: DateTime.now(),
        ),
      ],
      sessions: [
        FocusSession(
          id: 'f1',
          userId: 'u_test',
          mode: FocusMode.pomodoro,
          plannedMinutes: 25,
          actualMinutes: 25,
          startedAt: DateTime.now(),
          status: FocusStatus.completed,
        ),
      ],
    );

    await pumpPage(tester, const ProfilePage());

    expect(find.text('Nabila Putri'), findsOneWidget);
    expect(find.text('nabila@student.ac.id'), findsOneWidget);
    expect(find.text('25m'), findsOneWidget);
    expect(find.text('Statistik produktivitas'), findsOneWidget);
    expect(find.text('Pencapaian & Badge'), findsOneWidget);
    expect(find.text('Yusup Arief Fauzi'), findsNothing);
    expect(find.text('14j'), findsNothing);
  });

  testWidgets('EditProfilePage membaca profil nyata & masuk mode edit',
      (tester) async {
    registerControllers();
    await pumpPage(tester, const EditProfilePage());

    expect(find.text('Info Pribadi'), findsOneWidget);
    expect(find.text('Nabila Putri'), findsWidgets);
    expect(find.text('USB YPKP'), findsOneWidget);
    expect(find.text('Yusup Arief Fauzi'), findsNothing);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan perubahan'), findsOneWidget);
  });

  testWidgets('SettingsPage skor keamanan 30+25+30+15 & konfirmasi HAPUS',
      (tester) async {
    registerControllers(
      prefs: const UserPreferences(userId: 'u_test', biometricEnabled: true),
    );
    await pumpPage(tester, const SettingsPage());

    expect(find.text('Skor keamanan: 85/100'), findsOneWidget);

    final biometricSwitch = find.byType(AppSwitch).first;
    await tester.ensureVisible(biometricSwitch);
    await tester.pumpAndSettle();
    await tester.tap(biometricSwitch);
    await tester.pumpAndSettle();

    expect(find.text('Skor keamanan: 55/100'), findsOneWidget);

    final deleteRow = find.text('Hapus akun');
    await tester.ensureVisible(deleteRow);
    await tester.tap(deleteRow);
    await tester.pumpAndSettle();

    expect(find.text('Ketik HAPUS untuk melanjutkan'), findsOneWidget);
  });

  testWidgets('StatsPage menampilkan BarChart fl_chart dan Statistik Belajar',
      (tester) async {
    registerControllers();
    await pumpPage(tester, const StatsPage());

    expect(find.text('Statistik Belajar'), findsOneWidget);
    expect(find.text('Tugas tersisa'), findsOneWidget);
    expect(find.text('Tertinggi'), findsOneWidget);
    expect(find.text('Rata-rata'), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
  });

  testWidgets('AchievementsPage menampilkan ringkasan dan badge F7',
      (tester) async {
    registerControllers();
    await pumpPage(tester, const AchievementsPage());
    await tester.pumpAndSettle();

    expect(find.text('Pencapaian & Badge'), findsOneWidget);
    expect(find.text('1 dari 2 Pencapaian Terbuka'), findsOneWidget);
    expect(find.text('Langkah Pertama'), findsOneWidget);
    expect(find.text('Fokus 3x'), findsOneWidget);
  });
}
