import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:serena/models/focus_session.dart';
import 'package:serena/models/task.dart';
import 'package:serena/widgets/focus_timer_view.dart';

class ExamModePage extends StatelessWidget {
  const ExamModePage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    final task = args is Map ? args['task'] as Task? : null;
    return FocusTimerView(
      mode: FocusMode.examMode,
      initialMinutes: 90,
      initialTask: task,
      defaultFocusShield: true,
    );
  }
}
