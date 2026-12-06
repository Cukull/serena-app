/// Jenis notifikasi (enum `notification_type`).
enum AppNotificationType { task, deadline, focusBreak }

extension AppNotificationTypeX on AppNotificationType {
  String get dbValue => switch (this) {
        AppNotificationType.task => 'task',
        AppNotificationType.deadline => 'deadline',
        AppNotificationType.focusBreak => 'focus_break',
      };

  String get label => switch (this) {
        AppNotificationType.task => 'Tugas',
        AppNotificationType.deadline => 'Tenggat',
        AppNotificationType.focusBreak => 'Fokus',
      };
}

AppNotificationType appNotificationTypeFromDb(String? value) => switch (value) {
      'deadline' => AppNotificationType.deadline,
      'focus_break' => AppNotificationType.focusBreak,
      _ => AppNotificationType.task,
    };

/// Notifikasi pengguna (tabel `notifications`).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    this.body,
    this.scheduledFor,
    this.isRead = false,
    this.relatedId,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        type: appNotificationTypeFromDb(json['type'] as String?),
        title: json['title'] as String,
        body: json['body'] as String?,
        scheduledFor: json['scheduled_for'] == null
            ? null
            : DateTime.tryParse(json['scheduled_for'] as String)?.toLocal(),
        isRead: json['is_read'] as bool? ?? false,
        relatedId: json['related_id'] as String?,
        createdAt: json['created_at'] == null
            ? null
            : DateTime.tryParse(json['created_at'] as String)?.toLocal(),
      );

  final String id;
  final String userId;
  final AppNotificationType type;
  final String title;
  final String? body;
  final DateTime? scheduledFor;
  final bool isRead;
  final String? relatedId;
  final DateTime? createdAt;

  AppNotification copyWith({
    String? id,
    String? userId,
    AppNotificationType? type,
    String? title,
    String? body,
    DateTime? scheduledFor,
    bool? isRead,
    String? relatedId,
    DateTime? createdAt,
  }) =>
      AppNotification(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        type: type ?? this.type,
        title: title ?? this.title,
        body: body ?? this.body,
        scheduledFor: scheduledFor ?? this.scheduledFor,
        isRead: isRead ?? this.isRead,
        relatedId: relatedId ?? this.relatedId,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'type': type.dbValue,
        'title': title,
        'body': body,
        'scheduled_for': scheduledFor?.toUtc().toIso8601String(),
        'is_read': isRead,
        'related_id': relatedId,
        'created_at': createdAt?.toUtc().toIso8601String(),
      };
}
