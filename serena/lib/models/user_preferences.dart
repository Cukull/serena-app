/// Preferensi aplikasi & keamanan pengguna (tabel `user_preferences`).
class UserPreferences {
  const UserPreferences({
    required this.userId,
    this.biometricEnabled = false,
    this.twoFactorEnabled = false,
    this.taskReminderEnabled = true,
    this.focusBreakReminderEnabled = true,
    this.defaultFocusMinutes = 25,
    this.defaultBreakMinutes = 5,
    this.defaultSoundscape,
    this.focusShieldDefault = false,
    this.updatedAt,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      UserPreferences(
        userId: json['user_id'] as String,
        biometricEnabled: json['biometric_enabled'] as bool? ?? false,
        twoFactorEnabled: json['two_factor_enabled'] as bool? ?? false,
        taskReminderEnabled: json['task_reminder_enabled'] as bool? ?? true,
        focusBreakReminderEnabled:
            json['focus_break_reminder_enabled'] as bool? ?? true,
        defaultFocusMinutes: json['default_focus_minutes'] as int? ?? 25,
        defaultBreakMinutes: json['default_break_minutes'] as int? ?? 5,
        defaultSoundscape: json['default_soundscape'] as String?,
        focusShieldDefault: json['focus_shield_default'] as bool? ?? false,
        updatedAt: json['updated_at'] == null
            ? null
            : DateTime.tryParse(json['updated_at'] as String)?.toLocal(),
      );

  final String userId;
  final bool biometricEnabled;
  final bool twoFactorEnabled;
  final bool taskReminderEnabled;
  final bool focusBreakReminderEnabled;
  final int defaultFocusMinutes;
  final int defaultBreakMinutes;
  final String? defaultSoundscape;
  final bool focusShieldDefault;
  final DateTime? updatedAt;

  UserPreferences copyWith({
    String? userId,
    bool? biometricEnabled,
    bool? twoFactorEnabled,
    bool? taskReminderEnabled,
    bool? focusBreakReminderEnabled,
    int? defaultFocusMinutes,
    int? defaultBreakMinutes,
    String? defaultSoundscape,
    bool? focusShieldDefault,
    DateTime? updatedAt,
  }) =>
      UserPreferences(
        userId: userId ?? this.userId,
        biometricEnabled: biometricEnabled ?? this.biometricEnabled,
        twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
        taskReminderEnabled: taskReminderEnabled ?? this.taskReminderEnabled,
        focusBreakReminderEnabled:
            focusBreakReminderEnabled ?? this.focusBreakReminderEnabled,
        defaultFocusMinutes: defaultFocusMinutes ?? this.defaultFocusMinutes,
        defaultBreakMinutes: defaultBreakMinutes ?? this.defaultBreakMinutes,
        defaultSoundscape: defaultSoundscape ?? this.defaultSoundscape,
        focusShieldDefault: focusShieldDefault ?? this.focusShieldDefault,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'biometric_enabled': biometricEnabled,
        'two_factor_enabled': twoFactorEnabled,
        'task_reminder_enabled': taskReminderEnabled,
        'focus_break_reminder_enabled': focusBreakReminderEnabled,
        'default_focus_minutes': defaultFocusMinutes,
        'default_break_minutes': defaultBreakMinutes,
        'default_soundscape': defaultSoundscape,
        'focus_shield_default': focusShieldDefault,
        if (updatedAt != null)
          'updated_at': updatedAt!.toUtc().toIso8601String(),
      };
}
