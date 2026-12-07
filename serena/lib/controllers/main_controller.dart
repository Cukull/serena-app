import 'package:get/get.dart';

import 'package:serena/app/app_routes.dart';

/// Index bottom-tab + navigasi lintas tab.
/// Tab: 0 home · 1 planner · 2 focus · 3 profile.
class MainController extends GetxController {
  static MainController get to => Get.find();

  final tabIndex = 0.obs;

  // ignore: use_setters_to_change_properties
  void switchTab(int i) => tabIndex.value = i;

  /// Pindah tab dari mana saja (termasuk dari halaman detail).
  void goTab(int i) {
    if (Get.currentRoute != Routes.main) {
      // ignore: inference_failure_on_function_invocation
      Get.offAllNamed(Routes.main);
    }
    switchTab(i);
  }
}
