import 'package:get/get.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/app/bindings/main_binding.dart';
import 'package:serena/app/main_shell.dart';
import 'package:serena/app/middlewares/auth_middleware.dart';
import 'package:serena/features/auth/bindings/landing_binding.dart';
import 'package:serena/features/auth/bindings/login_binding.dart';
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
import 'package:serena/features/focus/pomodoro_page.dart';
import 'package:serena/features/notifications/notifications_page.dart';
import 'package:serena/features/planner/confirm_submission_page.dart';
import 'package:serena/features/planner/create_task_page.dart';
import 'package:serena/features/planner/edit_task_page.dart';
import 'package:serena/features/planner/snooze_task_page.dart';
import 'package:serena/features/planner/task_detail_page.dart';
import 'package:serena/features/profile/achievements_page.dart';
import 'package:serena/features/profile/edit_profile_page.dart';
import 'package:serena/features/profile/settings_page.dart';
import 'package:serena/features/profile/stats_page.dart';

/// Daftar GetPage. AuthMiddleware menjaga route protected.
/// Jangan pecah list ini per fitur untuk MVP.
abstract class AppPages {
  static final routes = <GetPage<dynamic>>[
    GetPage(
      name: Routes.landing,
      page: () => const LandingPage(),
      binding: LandingBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginPage(),
      binding: LoginBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(name: Routes.register, page: () => const RegisterPage()),
    GetPage(
      name: Routes.forgotPassword,
      page: () => const ForgotPasswordPage(),
    ),
    GetPage(
      name: Routes.resetPassword,
      page: () => const ResetPasswordPage(),
    ),
    GetPage(name: Routes.verify, page: () => const VerifyPage()),
    GetPage(
      name: Routes.onboarding,
      page: () => const OnboardingPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.main,
      page: () => const MainShell(),
      binding: MainBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: Routes.notifications,
      page: () => const NotificationsPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.plannerCreate,
      page: () => const CreateTaskPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.plannerDetail,
      page: () => const TaskDetailPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.plannerEdit,
      page: () => const EditTaskPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.plannerConfirm,
      page: () => const ConfirmSubmissionPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.plannerSnooze,
      page: () => const SnoozeTaskPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.pomodoro,
      page: () => const PomodoroPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.deepFocus,
      page: () => const DeepFocusPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.examMode,
      page: () => const ExamModePage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.focusHistory,
      page: () => const FocusHistoryPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.editProfile,
      page: () => const EditProfilePage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.achievements,
      page: () => const AchievementsPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.stats,
      page: () => const StatsPage(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
