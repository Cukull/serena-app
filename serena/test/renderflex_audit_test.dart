import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/app/main_shell.dart';
import 'package:serena/controllers/achievement_controller.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/main_controller.dart';
import 'package:serena/controllers/notification_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/controllers/user_controller.dart';
import 'package:serena/core/theme/app_theme.dart';
import 'package:serena/features/auth/forgot_password_page.dart';
import 'package:serena/features/auth/landing_page.dart';
import 'package:serena/features/auth/login_page.dart';
import 'package:serena/features/auth/onboarding_page.dart';
import 'package:serena/features/auth/register_page.dart';
import 'package:serena/features/auth/reset_password_page.dart';
import 'package:serena/features/auth/verify_page.dart';
import 'package:serena/features/focus/deep_focus_page.dart';
import 'package:serena/features/focus/exam_mode_page.dart';
import 'package:serena/features/focus/focus_history_page.dart';
import 'package:serena/features/focus/focus_page.dart';
import 'package:serena/features/focus/pomodoro_page.dart';
import 'package:serena/features/home/home_page.dart';
import 'package:serena/features/notifications/notifications_page.dart';
import 'package:serena/features/planner/confirm_submission_page.dart';
import 'package:serena/features/planner/create_task_page.dart';
import 'package:serena/features/planner/edit_task_page.dart';
import 'package:serena/features/planner/planner_page.dart';
import 'package:serena/features/planner/snooze_task_page.dart';
import 'package:serena/features/planner/task_detail_page.dart';
import 'package:serena/features/profile/achievements_page.dart';
import 'package:serena/features/profile/edit_profile_page.dart';
import 'package:serena/features/profile/profile_page.dart';
import 'package:serena/features/profile/settings_page.dart';
import 'package:serena/features/profile/stats_page.dart';
import 'package:serena/models/achievement.dart';
import 'package:serena/models/app_notification.dart';
import 'package:serena/models/focus_session.dart';
import 'package:serena/models/profile.dart';
import 'package:serena/models/task.dart';
import 'package:serena/models/task_category.dart';
import 'package:serena/models/user_preferences.dart';
import 'package:serena/repositories/achievement_repository.dart';
import 'package:serena/repositories/auth_repository.dart';
import 'package:serena/repositories/category_repository.dart';
import 'package:serena/repositories/focus_repository.dart';
import 'package:serena/repositories/notification_repository.dart';
import 'package:serena/repositories/profile_repository.dart';
import 'package:serena/repositories/task_repository.dart';
import 'package:serena/services/focus_shield_service.dart';
import 'package:serena/services/soundscape_service.dart';
import 'package:serena/widgets/focus_timer_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _AuditAuthRepo extends AuthRepository {
  @override
  Stream<AuthState> get authStateChanges => const Stream.empty();
  @override
  String? get currentUserId => 'audit_user';
  @override
  Session? get currentSession => null;
}

class _AuditProfileRepo extends ProfileRepository {
  final Profile profile = const Profile(
    id: 'audit_user',
    email: 'mahasiswa.produktif.capstone@student.ac.id',
    fullName: 'Muhammad Abdurrahman Al-Farabi Ramadhan',
    university: 'Universitas Sangga Buana YPKP Bandung',
    major: 'Teknik Informatika & Rekayasa Perangkat Lunak',
    interests: ['UI/UX Design', 'Flutter Mobile', 'Backend Architecture'],
    onboardingCompleted: true,
  );

  @override
  Future<Profile?> fetchProfile(String userId) async => profile;

  @override
  Future<UserPreferences> fetchPreferences(String userId) async =>
      const UserPreferences(userId: 'audit_user', biometricEnabled: true);
}

class _AuditTaskRepo extends TaskRepository {
  _AuditTaskRepo(this.items);
  final List<Task> items;

  @override
  List<Task> getLocalTasks(String userId) => List<Task>.from(items);
  @override
  void saveLocalTasks(String userId, List<Task> tasks) {}
  @override
  Future<List<Task>> fetchTasks(String userId) async => List<Task>.from(items);
}

class _AuditCategoryRepo extends CategoryRepository {
  @override
  Future<List<TaskCategory>> fetchCategories(String userId) async => const [
        TaskCategory(
          id: 'c1',
          userId: 'audit_user',
          name: 'Praktikum Mobile',
          color: '#5B8DEF',
        ),
      ];
}

class _AuditFocusRepo extends FocusRepository {
  _AuditFocusRepo(this.items);
  final List<FocusSession> items;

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

class _AuditNotificationRepo extends NotificationRepository {
  @override
  Future<List<AppNotification>> fetchNotifications(String userId) async => [
        AppNotification(
          id: 'n1',
          userId: 'audit_user',
          type: AppNotificationType.deadline,
          title: 'Tenggat Mendesak: Presentasi Capstone Kelompok 3',
          body:
              'Pastikan seluruh dokumen dan demo aplikasi siap sebelum pukul 14.00.',
          createdAt: DateTime(2026, 12, 6, 9),
        ),
      ];
}

class _AuditAchievementRepo extends AchievementRepository {
  @override
  Future<List<Achievement>> fetchAchievements() async => const [
        Achievement(
          id: 'a1',
          code: 'first_task',
          title: 'Langkah Pertama Menuju Produktivitas Konsisten',
          description: 'Selesaikan tugas pertama dengan tepat waktu',
          icon: 'check-circle',
          criteria: {'type': 'task_completed', 'target': 1},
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

List<Task> _buildAuditTasks() {
  final now = DateTime.now();
  final todayAfternoon = DateTime(now.year, now.month, now.day, 16, 30);
  return [
    Task(
      id: 't_urgent',
      userId: 'audit_user',
      title: 'Laporan Akhir Proyek Perangkat Lunak Terintegrasi Semester Ganjil',
      courseName: 'Rekayasa Perangkat Lunak Lanjut',
      lecturer: 'Dr. Ir. Rahmat Hidayatullah, M.T.',
      taskType: TaskType.project,
      priority: TaskPriority.urgent,
      status: TaskStatus.pending,
      locationChannel: LocationChannel.room,
      locationDetail: 'Ruang Sidang Gedung C Lantai 3',
      deadline: todayAfternoon,
      progress: 65,
      scheduledStart: DateTime(now.year, now.month, now.day, 10),
      scheduledEnd: DateTime(now.year, now.month, now.day, 12),
    ),
    Task(
      id: 't_done',
      userId: 'audit_user',
      title: 'Kuis Mingguan Basis Data Relasional & Normalisasi',
      courseName: 'Sistem Basis Data',
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
      deadline: todayAfternoon.subtract(const Duration(days: 1)),
      completedAt: todayAfternoon.subtract(const Duration(hours: 20)),
      progress: 100,
    ),
    const Task(
      id: 't_nodl',
      userId: 'audit_user',
      title: 'Review Artikel Jurnal Nasional Terakreditasi Sinta',
      courseName: 'Metodologi Penelitian Informatika',
      status: TaskStatus.pending,
      priority: TaskPriority.low,
    ),
  ];
}

void _registerControllers() {
  final profileRepo = _AuditProfileRepo();
  final taskRepo = _AuditTaskRepo(_buildAuditTasks());
  final focusRepo = _AuditFocusRepo([
    FocusSession(
      id: 'fs_1',
      userId: 'audit_user',
      taskId: 't_urgent',
      mode: FocusMode.pomodoro,
      plannedMinutes: 25,
      actualMinutes: 25,
      startedAt: DateTime.now().subtract(const Duration(hours: 1)),
      status: FocusStatus.completed,
    ),
  ]);
  final notifRepo = _AuditNotificationRepo();

  Get
    ..put<AuthRepository>(_AuditAuthRepo())
    ..put<ProfileRepository>(profileRepo)
    ..put<TaskRepository>(taskRepo)
    ..put<FocusRepository>(focusRepo)
    ..put<NotificationRepository>(notifRepo);

  final auth = Get.put(
    AuthController(authRepo: _AuditAuthRepo(), profileRepo: profileRepo),
  )..user.value = profileRepo.profile;

  Get
    ..put(MainController())
    ..put(UserController(repo: profileRepo))
    ..put(TaskController(repo: taskRepo, categoryRepo: _AuditCategoryRepo()))
    ..put(
      FocusController(
        repo: focusRepo,
        soundscapeService: _NoopSoundscapeService(),
        shieldService: _NoopShieldService(),
        enablePersistence: false,
      ),
    )
    ..put(NotificationController(repo: notifRepo))
    ..put(AchievementController(repo: _AuditAchievementRepo()));

  auth.user.value = profileRepo.profile;
}

Widget _wrapApp({
  Widget? home,
  String? initialRoute,
  List<GetPage<dynamic>>? getPages,
}) {
  return GetMaterialApp(
    theme: AppTheme.light,
    locale: const Locale('en', 'US'),
    localizationsDelegates: const [
      DefaultMaterialLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    home: home,
    initialRoute: initialRoute,
    getPages: getPages,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    await initializeDateFormatting('id');
  });
  tearDown(Get.reset);

  Future<void> runScreenAudit(
    WidgetTester tester,
    Size viewport,
    String label,
    Future<void> Function() pumpTarget, {
    Future<void> Function()? afterPump,
  }) async {
    _registerControllers();

    final errors = <FlutterErrorDetails>[];
    final prevOnError = FlutterError.onError;
    FlutterError.onError = errors.add;

    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1.0;

    try {
      await pumpTarget();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      if (afterPump != null) {
        await afterPump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
      }
    } finally {
      FlutterError.onError = prevOnError;
      tester.view.reset();
    }

    final tag = '${viewport.width.toInt()}x${viewport.height.toInt()}';
    expect(
      errors,
      isEmpty,
      reason:
          'Layout/runtime error on $label ($tag):\n'
          '${errors.map((e) => e.exceptionAsString()).join('\n---\n')}',
    );
  }

  for (final size in const [Size(360, 800), Size(320, 640)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('Audit MainShell ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'MainShell', () async {
        await tester.pumpWidget(_wrapApp(home: const MainShell()));
      });
    });

    testWidgets('Audit HomePage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'HomePage', () async {
        await tester.pumpWidget(
          _wrapApp(home: const Scaffold(body: HomePage())),
        );
      });
    });

    testWidgets('Audit NotificationsPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'NotificationsPage', () async {
        await tester.pumpWidget(_wrapApp(home: const NotificationsPage()));
      });
    });

    testWidgets('Audit PlannerPage Mingguan, Bulanan, and tabs ($tag)',
        (tester) async {
      await runScreenAudit(
        tester,
        size,
        'PlannerPage',
        () async {
          await tester.pumpWidget(
            _wrapApp(home: const Scaffold(body: PlannerPage())),
          );
        },
        afterPump: () async {
          await tester.tap(find.text('Bulanan'));
          await tester.pump(const Duration(milliseconds: 250));
          await tester.tap(find.text('Mingguan'));
          await tester.pump(const Duration(milliseconds: 250));
          await tester.scrollUntilVisible(
            find.text('Batas Waktu'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(find.text('Batas Waktu'));
          await tester.pump(const Duration(milliseconds: 250));
          await tester.tap(find.text('Tugas').last);
        },
      );
    });

    testWidgets('Audit CreateTaskPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'CreateTaskPage', () async {
        await tester.pumpWidget(_wrapApp(home: const CreateTaskPage()));
      });
    });

    testWidgets('Audit EditTaskPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'EditTaskPage', () async {
        await tester.pumpWidget(
          _wrapApp(
            initialRoute: Routes.plannerEdit.replaceFirst(':id', 't_urgent'),
            getPages: [
              GetPage(
                name: Routes.plannerEdit,
                page: () => const EditTaskPage(),
              ),
            ],
          ),
        );
      });
    });

    testWidgets('Audit TaskDetailPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'TaskDetailPage', () async {
        await tester.pumpWidget(
          _wrapApp(
            initialRoute: Routes.plannerDetail.replaceFirst(':id', 't_urgent'),
            getPages: [
              GetPage(
                name: Routes.plannerDetail,
                page: () => const TaskDetailPage(),
              ),
            ],
          ),
        );
      });
    });

    testWidgets('Audit ConfirmSubmissionPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'ConfirmSubmissionPage', () async {
        await tester.pumpWidget(
          _wrapApp(
            initialRoute: Routes.plannerConfirm.replaceFirst(':id', 't_urgent'),
            getPages: [
              GetPage(
                name: Routes.plannerConfirm,
                page: () => const ConfirmSubmissionPage(),
              ),
            ],
          ),
        );
      });
    });

    testWidgets('Audit SnoozeTaskPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'SnoozeTaskPage', () async {
        await tester.pumpWidget(
          _wrapApp(
            initialRoute: Routes.plannerSnooze.replaceFirst(':id', 't_urgent'),
            getPages: [
              GetPage(
                name: Routes.plannerSnooze,
                page: () => const SnoozeTaskPage(),
              ),
            ],
          ),
        );
      });
    });

    testWidgets('Audit FocusPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'FocusPage', () async {
        await tester.pumpWidget(
          _wrapApp(home: const Scaffold(body: FocusPage())),
        );
      });
    });

    testWidgets('Audit PomodoroPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'PomodoroPage', () async {
        await tester.pumpWidget(_wrapApp(home: const PomodoroPage()));
      });
    });

    testWidgets('Audit DeepFocusPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'DeepFocusPage', () async {
        await tester.pumpWidget(_wrapApp(home: const DeepFocusPage()));
      });
    });

    testWidgets('Audit ExamModePage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'ExamModePage', () async {
        await tester.pumpWidget(_wrapApp(home: const ExamModePage()));
      });
    });

    testWidgets('Audit FocusTimerView ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'FocusTimerView', () async {
        await tester.pumpWidget(
          _wrapApp(
            home: const FocusTimerView(
              mode: FocusMode.pomodoro,
              initialMinutes: 25,
            ),
          ),
        );
      });
    });

    testWidgets('Audit FocusHistoryPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'FocusHistoryPage', () async {
        await tester.pumpWidget(_wrapApp(home: const FocusHistoryPage()));
      });
    });

    testWidgets('Audit ProfilePage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'ProfilePage', () async {
        await tester.pumpWidget(
          _wrapApp(home: const Scaffold(body: ProfilePage())),
        );
      });
    });

    testWidgets('Audit EditProfilePage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'EditProfilePage', () async {
        await tester.pumpWidget(_wrapApp(home: const EditProfilePage()));
      });
    });

    testWidgets('Audit SettingsPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'SettingsPage', () async {
        await tester.pumpWidget(_wrapApp(home: const SettingsPage()));
      });
    });

    testWidgets('Audit StatsPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'StatsPage', () async {
        await tester.pumpWidget(_wrapApp(home: const StatsPage()));
      });
    });

    testWidgets('Audit AchievementsPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'AchievementsPage', () async {
        await tester.pumpWidget(_wrapApp(home: const AchievementsPage()));
      });
    });

    testWidgets('Audit LandingPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'LandingPage', () async {
        await tester.pumpWidget(_wrapApp(home: const LandingPage()));
      });
    });

    testWidgets('Audit LoginPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'LoginPage', () async {
        await tester.pumpWidget(_wrapApp(home: const LoginPage()));
      });
    });

    testWidgets('Audit RegisterPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'RegisterPage', () async {
        await tester.pumpWidget(_wrapApp(home: const RegisterPage()));
      });
    });

    testWidgets('Audit VerifyPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'VerifyPage', () async {
        await tester.pumpWidget(_wrapApp(home: const VerifyPage()));
      });
    });

    testWidgets('Audit ForgotPasswordPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'ForgotPasswordPage', () async {
        await tester.pumpWidget(_wrapApp(home: const ForgotPasswordPage()));
      });
    });

    testWidgets('Audit ResetPasswordPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'ResetPasswordPage', () async {
        await tester.pumpWidget(_wrapApp(home: const ResetPasswordPage()));
      });
    });

    testWidgets('Audit OnboardingPage ($tag)', (tester) async {
      await runScreenAudit(tester, size, 'OnboardingPage', () async {
        await tester.pumpWidget(_wrapApp(home: const OnboardingPage()));
      });
    });
  }
}
