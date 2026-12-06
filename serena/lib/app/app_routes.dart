/// Konstanta named route GetX. Satu sumber kebenaran untuk navigasi.
abstract class Routes {
  static const landing = '/landing';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const verify = '/verify';
  static const onboarding = '/onboarding';

  /// Shell bottom-tab (IndexedStack): home | planner | focus | profile
  static const main = '/main';

  static const notifications = '/notifications';

  static const plannerCreate = '/planner/create';
  static const plannerDetail = '/planner/detail/:id';
  static const plannerEdit = '/planner/edit/:id';
  static const plannerConfirm = '/planner/confirm/:id';
  static const plannerSnooze = '/planner/snooze/:id';

  static const pomodoro = '/focus/pomodoro';
  static const deepFocus = '/focus/deep';
  static const examMode = '/focus/exam';
  static const focusHistory = '/focus/history';

  static const editProfile = '/profile/edit';
  static const settings = '/profile/settings';
  static const achievements = '/profile/achievements';
  static const stats = '/profile/stats';
}
