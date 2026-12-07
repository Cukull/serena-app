import 'package:get/get.dart';

import 'package:serena/controllers/achievement_controller.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/controllers/focus_controller.dart';
import 'package:serena/controllers/main_controller.dart';
import 'package:serena/controllers/notification_controller.dart';
import 'package:serena/controllers/task_controller.dart';
import 'package:serena/controllers/user_controller.dart';
import 'package:serena/repositories/achievement_repository.dart';
import 'package:serena/repositories/auth_repository.dart';
import 'package:serena/repositories/category_repository.dart';
import 'package:serena/repositories/focus_repository.dart';
import 'package:serena/repositories/notification_repository.dart';
import 'package:serena/repositories/profile_repository.dart';
import 'package:serena/repositories/task_repository.dart';

/// Binding awal aplikasi. Satu-satunya tempat Get.put/lazyPut global.
/// Repositori didaftarkan lebih dulu, lalu controller meng-inject repo.
class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut<AuthRepository>(AuthRepository.new, fenix: true)
      ..lazyPut<ProfileRepository>(ProfileRepository.new, fenix: true)
      ..lazyPut<TaskRepository>(TaskRepository.new, fenix: true)
      ..lazyPut<FocusRepository>(FocusRepository.new, fenix: true)
      ..lazyPut<CategoryRepository>(CategoryRepository.new, fenix: true)
      ..lazyPut<NotificationRepository>(
        NotificationRepository.new,
        fenix: true,
      )
      ..lazyPut<AchievementRepository>(
        AchievementRepository.new,
        fenix: true,
      )
      ..put<AuthController>(
        AuthController(
          authRepo: Get.find(),
          profileRepo: Get.find(),
        ),
        permanent: true,
      )
      ..put<UserController>(
        UserController(repo: Get.find()),
        permanent: true,
      )
      ..put<TaskController>(
        TaskController(repo: Get.find()),
        permanent: true,
      )
      ..put<FocusController>(
        FocusController(repo: Get.find()),
        permanent: true,
      )
      ..put<NotificationController>(
        NotificationController(repo: Get.find()),
        permanent: true,
      )
      ..put<AchievementController>(
        AchievementController(repo: Get.find()),
        permanent: true,
      )
      ..put<MainController>(
        MainController(),
        permanent: true,
      );
  }
}
