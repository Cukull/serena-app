/// Master badge pencapaian (tabel `achievements`).
class Achievement {
  const Achievement({
    required this.id,
    required this.code,
    required this.title,
    this.description,
    this.icon,
    this.criteria = const {},
  });

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
        id: json['id'] as String,
        code: json['code'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        icon: json['icon'] as String?,
        criteria: (json['criteria'] as Map<String, dynamic>?) ?? const {},
      );

  final String id;
  final String code;
  final String title;
  final String? description;
  final String? icon;
  final Map<String, dynamic> criteria;

  int get target => (criteria['target'] as num?)?.toInt() ?? 1;

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'title': title,
        'description': description,
        'icon': icon,
        'criteria': criteria,
      };
}

/// Progress & status terbuka pencapaian pengguna (tabel `user_achievements`).
class UserAchievement {
  const UserAchievement({
    required this.userId,
    required this.achievementId,
    this.progress = 0,
    this.unlockedAt,
    this.achievement,
  });

  factory UserAchievement.fromJson(Map<String, dynamic> json) =>
      UserAchievement(
        userId: json['user_id'] as String,
        achievementId: json['achievement_id'] as String,
        progress: json['progress'] as int? ?? 0,
        unlockedAt: json['unlocked_at'] == null
            ? null
            : DateTime.tryParse(json['unlocked_at'] as String)?.toLocal(),
        achievement: json['achievements'] is Map<String, dynamic>
            ? Achievement.fromJson(json['achievements'] as Map<String, dynamic>)
            : null,
      );

  final String userId;
  final String achievementId;
  final int progress;
  final DateTime? unlockedAt;
  final Achievement? achievement;

  bool get isUnlocked => unlockedAt != null;

  UserAchievement copyWith({
    String? userId,
    String? achievementId,
    int? progress,
    DateTime? unlockedAt,
    Achievement? achievement,
  }) =>
      UserAchievement(
        userId: userId ?? this.userId,
        achievementId: achievementId ?? this.achievementId,
        progress: progress ?? this.progress,
        unlockedAt: unlockedAt ?? this.unlockedAt,
        achievement: achievement ?? this.achievement,
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'achievement_id': achievementId,
        'progress': progress,
        'unlocked_at': unlockedAt?.toUtc().toIso8601String(),
      };
}
