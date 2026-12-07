/// Profil pengguna (tabel `profiles`).
class Profile {
  const Profile({
    required this.id,
    this.email,
    this.fullName,
    this.avatarUrl,
    this.phone,
    this.dateOfBirth,
    this.university,
    this.major,
    this.nim,
    this.interests = const [],
    this.onboardingCompleted = false,
    this.isActive = true,
    this.deactivatedAt,
    this.passwordUpdatedAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json['id'] as String,
        email: json['email'] as String?,
        fullName: json['full_name'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        phone: json['phone'] as String?,
        dateOfBirth: _parseDate(json['date_of_birth']),
        university: json['university'] as String?,
        major: json['major'] as String?,
        nim: json['nim'] as String?,
        interests: (json['interests'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
        isActive: json['is_active'] as bool? ?? true,
        deactivatedAt: _parseDateTime(json['deactivated_at']),
        passwordUpdatedAt: _parseDateTime(json['password_updated_at']),
      );

  final String id;
  final String? email;
  final String? fullName;
  final String? avatarUrl;
  final String? phone;
  final DateTime? dateOfBirth;
  final String? university;
  final String? major;
  final String? nim;
  final List<String> interests;
  final bool onboardingCompleted;
  final bool isActive;
  final DateTime? deactivatedAt;
  final DateTime? passwordUpdatedAt;

  String get displayName => (fullName == null || fullName!.trim().isEmpty)
      ? (email ?? 'Pengguna')
      : fullName!.trim();

  String get firstName {
    final clean = (fullName ?? '').trim();
    if (clean.isEmpty) {
      final mail = (email ?? '').trim();
      if (mail.contains('@')) return mail.split('@').first;
      return 'Kamu';
    }
    return clean.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final clean = displayName.trim();
    if (clean.isEmpty) return 'U';
    final parts = clean.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first[0].toUpperCase();
  }

  Profile copyWith({
    String? id,
    String? email,
    String? fullName,
    String? avatarUrl,
    String? phone,
    DateTime? dateOfBirth,
    String? university,
    String? major,
    String? nim,
    List<String>? interests,
    bool? onboardingCompleted,
    bool? isActive,
    DateTime? deactivatedAt,
    DateTime? passwordUpdatedAt,
  }) =>
      Profile(
        id: id ?? this.id,
        email: email ?? this.email,
        fullName: fullName ?? this.fullName,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        phone: phone ?? this.phone,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        university: university ?? this.university,
        major: major ?? this.major,
        nim: nim ?? this.nim,
        interests: interests ?? this.interests,
        onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
        isActive: isActive ?? this.isActive,
        deactivatedAt: deactivatedAt ?? this.deactivatedAt,
        passwordUpdatedAt: passwordUpdatedAt ?? this.passwordUpdatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'avatar_url': avatarUrl,
        'phone': phone,
        'date_of_birth': dateOfBirth == null
            ? null
            : '${dateOfBirth!.year.toString().padLeft(4, '0')}-'
                '${dateOfBirth!.month.toString().padLeft(2, '0')}-'
                '${dateOfBirth!.day.toString().padLeft(2, '0')}',
        'university': university,
        'major': major,
        'nim': nim,
        'interests': interests,
        'onboarding_completed': onboardingCompleted,
        'is_active': isActive,
        'deactivated_at': deactivatedAt?.toUtc().toIso8601String(),
        'password_updated_at': passwordUpdatedAt?.toUtc().toIso8601String(),
      };

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}
