/// Prioritas task (enum `task_priority`).
enum TaskPriority { low, medium, high, urgent }

/// Status task (enum `task_status`).
enum TaskStatus { pending, inProgress, completed, cancelled }

/// Jenis agenda/task (enum `task_type`).
enum TaskType { lecture, task, exam, project, other }

/// Kanal lokasi / pengumpulan (enum `location_channel`).
enum LocationChannel { room, lms, email, other }

extension TaskPriorityX on TaskPriority {
  String get dbValue => switch (this) {
        TaskPriority.low => 'low',
        TaskPriority.medium => 'medium',
        TaskPriority.high => 'high',
        TaskPriority.urgent => 'urgent',
      };

  String get label => switch (this) {
        TaskPriority.low => 'Rendah',
        TaskPriority.medium => 'Sedang',
        TaskPriority.high => 'Tinggi',
        TaskPriority.urgent => 'Mendesak',
      };
}

extension TaskStatusX on TaskStatus {
  String get dbValue => switch (this) {
        TaskStatus.pending => 'pending',
        TaskStatus.inProgress => 'in_progress',
        TaskStatus.completed => 'completed',
        TaskStatus.cancelled => 'cancelled',
      };

  String get label => switch (this) {
        TaskStatus.pending => 'Mendatang',
        TaskStatus.inProgress => 'Berlangsung',
        TaskStatus.completed => 'Selesai',
        TaskStatus.cancelled => 'Dibatalkan',
      };
}

extension TaskTypeX on TaskType {
  String get dbValue => switch (this) {
        TaskType.lecture => 'lecture',
        TaskType.task => 'task',
        TaskType.exam => 'exam',
        TaskType.project => 'project',
        TaskType.other => 'other',
      };

  String get label => switch (this) {
        TaskType.lecture => 'Kuliah',
        TaskType.task => 'Tugas',
        TaskType.exam => 'Ujian',
        TaskType.project => 'Proyek',
        TaskType.other => 'Lainnya',
      };
}

extension LocationChannelX on LocationChannel {
  String get dbValue => switch (this) {
        LocationChannel.room => 'room',
        LocationChannel.lms => 'lms',
        LocationChannel.email => 'email',
        LocationChannel.other => 'other',
      };

  String get label => switch (this) {
        LocationChannel.room => 'Ruang',
        LocationChannel.lms => 'LMS',
        LocationChannel.email => 'Email',
        LocationChannel.other => 'Lainnya',
      };
}

TaskPriority taskPriorityFromDb(String? value) => switch (value) {
      'low' => TaskPriority.low,
      'high' => TaskPriority.high,
      'urgent' => TaskPriority.urgent,
      _ => TaskPriority.medium,
    };

TaskStatus taskStatusFromDb(String? value) => switch (value) {
      'in_progress' => TaskStatus.inProgress,
      'completed' => TaskStatus.completed,
      'cancelled' => TaskStatus.cancelled,
      _ => TaskStatus.pending,
    };

TaskType taskTypeFromDb(String? value) => switch (value) {
      'lecture' => TaskType.lecture,
      'exam' => TaskType.exam,
      'project' => TaskType.project,
      'other' => TaskType.other,
      _ => TaskType.task,
    };

LocationChannel? locationChannelFromDb(String? value) => switch (value) {
      'room' => LocationChannel.room,
      'lms' => LocationChannel.lms,
      'email' => LocationChannel.email,
      'other' => LocationChannel.other,
      _ => null,
    };

/// Task / Jadwal Kuliah (tabel `tasks`).
class Task {
  const Task({
    required this.id,
    required this.userId,
    required this.title,
    this.categoryId,
    this.description,
    this.taskType = TaskType.task,
    this.courseName,
    this.lecturer,
    this.locationChannel,
    this.locationDetail,
    this.scheduledStart,
    this.scheduledEnd,
    this.deadline,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
    this.progress = 0,
    this.reminderAt,
    this.snoozedUntil,
    this.submittedAt,
    this.completedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        categoryId: json['category_id'] as String?,
        title: json['title'] as String,
        description: json['description'] as String?,
        taskType: taskTypeFromDb(json['task_type'] as String?),
        courseName: json['course_name'] as String?,
        lecturer: json['lecturer'] as String?,
        locationChannel:
            locationChannelFromDb(json['location_channel'] as String?),
        locationDetail: json['location_detail'] as String?,
        scheduledStart: _parseLocal(json['scheduled_start']),
        scheduledEnd: _parseLocal(json['scheduled_end']),
        deadline: _parseLocal(json['deadline']),
        priority: taskPriorityFromDb(json['priority'] as String?),
        status: taskStatusFromDb(json['status'] as String?),
        progress: json['progress'] as int? ?? 0,
        reminderAt: _parseLocal(json['reminder_at']),
        snoozedUntil: _parseLocal(json['snoozed_until']),
        submittedAt: _parseLocal(json['submitted_at']),
        completedAt: _parseLocal(json['completed_at']),
      );

  final String id;
  final String userId;
  final String? categoryId;
  final String title;
  final String? description;
  final TaskType taskType;
  final String? courseName;
  final String? lecturer;
  final LocationChannel? locationChannel;
  final String? locationDetail;
  final DateTime? scheduledStart;
  final DateTime? scheduledEnd;
  final DateTime? deadline;
  final TaskPriority priority;
  final TaskStatus status;
  final int progress;
  final DateTime? reminderAt;
  final DateTime? snoozedUntil;
  final DateTime? submittedAt;
  final DateTime? completedAt;

  Task copyWith({
    String? id,
    String? userId,
    String? categoryId,
    String? title,
    String? description,
    TaskType? taskType,
    String? courseName,
    String? lecturer,
    LocationChannel? locationChannel,
    String? locationDetail,
    DateTime? scheduledStart,
    DateTime? scheduledEnd,
    DateTime? deadline,
    TaskPriority? priority,
    TaskStatus? status,
    int? progress,
    DateTime? reminderAt,
    DateTime? snoozedUntil,
    DateTime? submittedAt,
    DateTime? completedAt,
    bool clearCategoryId = false,
    bool clearCompletedAt = false,
    bool clearSnoozedUntil = false,
    bool clearSubmittedAt = false,
  }) =>
      Task(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
        title: title ?? this.title,
        description: description ?? this.description,
        taskType: taskType ?? this.taskType,
        courseName: courseName ?? this.courseName,
        lecturer: lecturer ?? this.lecturer,
        locationChannel: locationChannel ?? this.locationChannel,
        locationDetail: locationDetail ?? this.locationDetail,
        scheduledStart: scheduledStart ?? this.scheduledStart,
        scheduledEnd: scheduledEnd ?? this.scheduledEnd,
        deadline: deadline ?? this.deadline,
        priority: priority ?? this.priority,
        status: status ?? this.status,
        progress: progress ?? this.progress,
        reminderAt: reminderAt ?? this.reminderAt,
        snoozedUntil:
            clearSnoozedUntil ? null : (snoozedUntil ?? this.snoozedUntil),
        submittedAt:
            clearSubmittedAt ? null : (submittedAt ?? this.submittedAt),
        completedAt:
            clearCompletedAt ? null : (completedAt ?? this.completedAt),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'category_id': categoryId,
        'title': title,
        'description': description,
        'task_type': taskType.dbValue,
        'course_name': courseName,
        'lecturer': lecturer,
        'location_channel': locationChannel?.dbValue,
        'location_detail': locationDetail,
        'scheduled_start': scheduledStart?.toUtc().toIso8601String(),
        'scheduled_end': scheduledEnd?.toUtc().toIso8601String(),
        'deadline': deadline?.toUtc().toIso8601String(),
        'priority': priority.dbValue,
        'status': status.dbValue,
        'progress': progress,
        'reminder_at': reminderAt?.toUtc().toIso8601String(),
        'snoozed_until': snoozedUntil?.toUtc().toIso8601String(),
        'submitted_at': submittedAt?.toUtc().toIso8601String(),
        'completed_at': completedAt?.toUtc().toIso8601String(),
      };

  static DateTime? _parseLocal(Object? value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}
