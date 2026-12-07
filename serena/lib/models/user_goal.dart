/// Goal/interest pengguna (tabel `user_goals`), diisi saat onboarding.
class UserGoal {
  const UserGoal({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.targetDate,
    this.isCompleted = false,
  });

  factory UserGoal.fromJson(Map<String, dynamic> json) => UserGoal(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        targetDate: json['target_date'] == null
            ? null
            : DateTime.tryParse(json['target_date'] as String),
        isCompleted: json['is_completed'] as bool? ?? false,
      );

  final String id;
  final String userId;
  final String title;
  final String? description;
  final DateTime? targetDate;
  final bool isCompleted;

  UserGoal copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    DateTime? targetDate,
    bool? isCompleted,
  }) =>
      UserGoal(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        description: description ?? this.description,
        targetDate: targetDate ?? this.targetDate,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'description': description,
        'target_date': targetDate == null
            ? null
            : '${targetDate!.year.toString().padLeft(4, '0')}-'
                '${targetDate!.month.toString().padLeft(2, '0')}-'
                '${targetDate!.day.toString().padLeft(2, '0')}',
        'is_completed': isCompleted,
      };
}
