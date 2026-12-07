import 'package:flutter_test/flutter_test.dart';
import 'package:serena/core/validators/validators.dart';
import 'package:serena/models/achievement.dart';
import 'package:serena/models/app_notification.dart';
import 'package:serena/models/focus_session.dart';
import 'package:serena/models/profile.dart';
import 'package:serena/models/task.dart';
import 'package:serena/models/user_goal.dart';
import 'package:serena/models/user_preferences.dart';

void main() {
  group('AppValidators', () {
    test('required trims whitespace', () {
      expect(AppValidators.required(null), isNotNull);
      expect(AppValidators.required('   '), isNotNull);
      expect(AppValidators.required('Serena'), isNull);
    });

    test('email validates format', () {
      expect(AppValidators.email(''), isNotNull);
      expect(AppValidators.email('bukan-email'), isNotNull);
      expect(AppValidators.email('yusup@student.ac.id'), isNull);
    });

    test('password enforces minimum 8 characters', () {
      expect(AppValidators.password('1234567'), isNotNull);
      expect(AppValidators.password('12345678'), isNull);
      expect(AppValidators.loginPassword('123456'), isNull);
    });

    test('confirmPassword checks match', () {
      final validator = AppValidators.confirmPassword(() => 'Secret123!');
      expect(validator(''), isNotNull);
      expect(validator('Other123!'), isNotNull);
      expect(validator('Secret123!'), isNull);
    });

    test('phone allows empty or valid Indonesian mobile number', () {
      expect(AppValidators.phone(''), isNull);
      expect(AppValidators.phone('081234567890'), isNull);
      expect(AppValidators.phone('+62 812-3456-7890'), isNull);
      expect(AppValidators.phone('12345'), isNotNull);
    });
  });

  group('Models serialization & timezone conversion', () {
    test('Profile round-trip and helpers', () {
      final profile = Profile.fromJson({
        'id': 'u1',
        'email': 'yusup@usbypkp.ac.id',
        'full_name': 'Yusup Arief Fauzi',
        'date_of_birth': '2003-05-14',
        'university': 'USB YPKP',
        'major': 'Informatika',
        'nim': '2113221001',
        'interests': ['UI/UX', 'Flutter'],
        'onboarding_completed': true,
      });

      expect(profile.firstName, 'Yusup');
      expect(profile.initials, 'YA');
      expect(profile.dateOfBirth, DateTime(2003, 5, 14));
      final json = profile.toJson();
      expect(json['date_of_birth'], '2003-05-14');
      expect(json['interests'], ['UI/UX', 'Flutter']);
    });

    test('Task converts UTC timestamps to local and supports v2 fields', () {
      const utcIso = '2026-12-06T12:00:00.000Z';
      final task = Task.fromJson({
        'id': 't1',
        'user_id': 'u1',
        'title': 'Sidang Capstone',
        'task_type': 'exam',
        'course_name': 'Capstone Project',
        'lecturer': 'Dr. Budi',
        'location_channel': 'room',
        'location_detail': 'Ruang E12',
        'deadline': utcIso,
        'scheduled_start': utcIso,
        'scheduled_end': utcIso,
        'reminder_at': utcIso,
        'snoozed_until': utcIso,
        'submitted_at': utcIso,
        'completed_at': utcIso,
        'priority': 'urgent',
        'status': 'in_progress',
        'progress': 60,
      });

      expect(task.taskType, TaskType.exam);
      expect(task.locationChannel, LocationChannel.room);
      expect(task.status.label, 'Berlangsung');
      expect(task.deadline!.isUtc, isFalse);
      expect(task.reminderAt!.isUtc, isFalse);
      expect(task.completedAt!.isUtc, isFalse);
      expect(task.scheduledStart!.isUtc, isFalse);
      expect(task.snoozedUntil!.isUtc, isFalse);
      expect(task.submittedAt!.isUtc, isFalse);

      final out = task.toJson();
      expect(out['task_type'], 'exam');
      expect(out['location_channel'], 'room');
      expect(out['deadline'], utcIso);
    });

    test('FocusSession supports task link, breakMinutes, soundscape, shield',
        () {
      final session = FocusSession.fromJson({
        'id': 'f1',
        'user_id': 'u1',
        'task_id': 't1',
        'mode': 'exam_mode',
        'planned_minutes': 45,
        'actual_minutes': 45,
        'break_minutes': 10,
        'soundscape': 'rain',
        'focus_shield_enabled': true,
        'started_at': '2026-12-06T08:00:00.000Z',
        'ended_at': '2026-12-06T08:45:00.000Z',
        'status': 'completed',
      });

      expect(session.taskId, 't1');
      expect(session.breakMinutes, 10);
      expect(session.soundscape, 'rain');
      expect(session.focusShieldEnabled, isTrue);
      expect(session.startedAt.isUtc, isFalse);
      expect(session.toJson()['focus_shield_enabled'], isTrue);
    });

    test('UserGoal formats target_date as YYYY-MM-DD', () {
      final goal = UserGoal(
        id: 'g1',
        userId: 'u1',
        title: 'Lulus tepat waktu',
        targetDate: DateTime(2027, 7, 1),
      );
      expect(goal.toJson()['target_date'], '2027-07-01');
    });

    test('UserPreferences, AppNotification, and Achievement parse cleanly', () {
      final prefs = UserPreferences.fromJson({
        'user_id': 'u1',
        'biometric_enabled': true,
        'default_focus_minutes': 30,
      });
      expect(prefs.biometricEnabled, isTrue);
      expect(prefs.defaultFocusMinutes, 30);

      final notif = AppNotification.fromJson({
        'id': 'n1',
        'user_id': 'u1',
        'type': 'deadline',
        'title': 'Tugas mendekati tenggat',
        'is_read': false,
        'related_id': 't1',
      });
      expect(notif.type, AppNotificationType.deadline);
      expect(notif.isRead, isFalse);

      final ua = UserAchievement.fromJson({
        'user_id': 'u1',
        'achievement_id': 'a1',
        'progress': 1,
        'unlocked_at': '2026-12-06T10:00:00Z',
        'achievements': {
          'id': 'a1',
          'code': 'first_task',
          'title': 'Langkah Pertama',
          'criteria': {'type': 'task_completed', 'target': 1},
        },
      });
      expect(ua.isUnlocked, isTrue);
      expect(ua.achievement?.target, 1);
    });
  });
}
