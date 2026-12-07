import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Layanan Focus Shield (menjaga layar tetap menyala selama sesi fokus).
class FocusShieldService {
  Future<void> enable() async {
    try {
      await WakelockPlus.enable();
    } on Object catch (e) {
      debugPrint('FocusShieldService.enable ignored: $e');
    }
  }

  Future<void> disable() async {
    try {
      await WakelockPlus.disable();
    } on Object catch (e) {
      debugPrint('FocusShieldService.disable ignored: $e');
    }
  }
}
