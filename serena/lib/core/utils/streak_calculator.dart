import 'package:serena/models/focus_session.dart';
import 'package:serena/models/task.dart';

/// Menghitung jumlah hari beruntun (streak) hingga hari ini di mana user
/// menyelesaikan minimal 1 tugas atau 1 sesi fokus.
int calculateStreakDays(List<Task> tasks, List<FocusSession> sessions) {
  final activeDays = <DateTime>{};

  for (final t in tasks) {
    if (t.status == TaskStatus.completed && t.completedAt != null) {
      final local = t.completedAt!.toLocal();
      activeDays.add(DateTime(local.year, local.month, local.day));
    }
  }

  for (final s in sessions) {
    if (s.status == FocusStatus.completed) {
      final local = s.startedAt.toLocal();
      activeDays.add(DateTime(local.year, local.month, local.day));
    }
  }

  if (activeDays.isEmpty) return 0;

  final now = DateTime.now();
  var cursor = DateTime(now.year, now.month, now.day);
  if (!activeDays.contains(cursor)) {
    final yesterday = cursor.subtract(const Duration(days: 1));
    if (!activeDays.contains(yesterday)) return 0;
    cursor = yesterday;
  }

  var streak = 0;
  while (activeDays.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

/// Memformat total menit fokus menjadi ringkas, mis. `0m`, `45m`, `14j`, `2j 15m`.
String formatFocusMinutes(int totalMinutes) {
  if (totalMinutes <= 0) return '0m';
  if (totalMinutes < 60) return '${totalMinutes}m';
  final hours = totalMinutes ~/ 60;
  final mins = totalMinutes % 60;
  if (mins == 0) return '${hours}j';
  return '${hours}j ${mins}m';
}

/// Menghitung total menit fokus selesai dari daftar sesi.
int totalCompletedFocusMinutes(List<FocusSession> sessions) => sessions
    .where((s) => s.status == FocusStatus.completed)
    .fold<int>(0, (sum, s) => sum + (s.actualMinutes ?? s.plannedMinutes));
