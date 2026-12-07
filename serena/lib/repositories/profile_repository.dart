import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:serena/models/profile.dart';
import 'package:serena/models/user_goal.dart';
import 'package:serena/models/user_preferences.dart';
import 'package:serena/services/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Query `profiles`, `user_preferences`, `user_goals`, & Storage `avatars`.
class ProfileRepository {
  static String _cacheKey(String userId) => 'cached_profile_$userId';
  static String _prefCacheKey(String userId) => 'cached_prefs_$userId';

  Profile? getCachedProfile(String userId) {
    final cached = GetStorage().read<Map<String, dynamic>>(_cacheKey(userId));
    if (cached == null) return null;
    return Profile.fromJson(Map<String, dynamic>.from(cached));
  }

  Future<Profile?> fetchProfile(String userId) async {
    try {
      final row = await Supa.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle()
          .timeout(const Duration(seconds: 4));
      if (row != null) {
        final profile = Profile.fromJson(row);
        await GetStorage().write(_cacheKey(userId), profile.toJson());
        await GetStorage().write(
          'onboarding_completed_$userId',
          profile.onboardingCompleted,
        );
        return profile;
      }
    } on Object catch (e) {
      debugPrint('fetchProfile network error: $e');
      return getCachedProfile(userId);
    }
    return null;
  }

  Future<Profile> updateProfile(
    String userId, {
    String? email,
    String? fullName,
    String? avatarUrl,
    String? phone,
    DateTime? dateOfBirth,
    String? university,
    String? major,
    String? nim,
    List<String>? interests,
    bool? isActive,
    DateTime? deactivatedAt,
    DateTime? passwordUpdatedAt,
  }) async {
    final payload = <String, dynamic>{
      'id': userId,
      if (email != null) 'email': email,
      if (fullName != null) 'full_name': fullName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (phone != null) 'phone': phone,
      if (dateOfBirth != null)
        'date_of_birth':
            '${dateOfBirth.year.toString().padLeft(4, '0')}-'
                '${dateOfBirth.month.toString().padLeft(2, '0')}-'
                '${dateOfBirth.day.toString().padLeft(2, '0')}',
      if (university != null) 'university': university,
      if (major != null) 'major': major,
      if (nim != null) 'nim': nim,
      if (interests != null) 'interests': interests,
      if (isActive != null) 'is_active': isActive,
      if (deactivatedAt != null)
        'deactivated_at': deactivatedAt.toUtc().toIso8601String(),
      if (passwordUpdatedAt != null)
        'password_updated_at': passwordUpdatedAt.toUtc().toIso8601String(),
    };

    final row = await Supa.client
        .from('profiles')
        .upsert(payload)
        .select()
        .single()
        .timeout(const Duration(seconds: 5));
    final updated = Profile.fromJson(row);
    await GetStorage().write(_cacheKey(userId), updated.toJson());
    return updated;
  }

  Future<String> uploadAvatar(String userId, File file) async {
    final ext = file.path.split('.').last.toLowerCase();
    final safeExt = switch (ext) {
      'png' => 'png',
      'webp' => 'webp',
      _ => 'jpg',
    };
    final path =
        '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$safeExt';
    await Supa.client.storage.from('avatars').upload(
          path,
          file,
          fileOptions: FileOptions(
            upsert: true,
            contentType: safeExt == 'png'
                ? 'image/png'
                : safeExt == 'webp'
                    ? 'image/webp'
                    : 'image/jpeg',
          ),
        );
    final publicUrl = Supa.client.storage.from('avatars').getPublicUrl(path);
    await updateProfile(userId, avatarUrl: publicUrl);
    return publicUrl;
  }

  Future<void> setOnboardingCompleted(String userId) async {
    final store = GetStorage();
    await store.write('onboarding_completed_$userId', true);
    final cached = store.read<Map<String, dynamic>>(_cacheKey(userId));
    if (cached != null) {
      final updated = Map<String, dynamic>.from(cached);
      updated['onboarding_completed'] = true;
      await store.write(_cacheKey(userId), updated);
    }
    try {
      await Supa.client
          .from('profiles')
          .upsert({'id': userId, 'onboarding_completed': true})
          .timeout(const Duration(seconds: 4));
    } on Object catch (e) {
      debugPrint('setOnboardingCompleted remote error (saved locally): $e');
    }
  }

  Future<UserPreferences> fetchPreferences(String userId) async {
    try {
      final row = await Supa.client
          .from('user_preferences')
          .select()
          .eq('user_id', userId)
          .maybeSingle()
          .timeout(const Duration(seconds: 4));
      if (row != null) {
        final prefs = UserPreferences.fromJson(row);
        await GetStorage().write(_prefCacheKey(userId), prefs.toJson());
        return prefs;
      }
    } on Object catch (e) {
      debugPrint('fetchPreferences error: $e');
    }
    final cached =
        GetStorage().read<Map<String, dynamic>>(_prefCacheKey(userId));
    if (cached != null) {
      return UserPreferences.fromJson(Map<String, dynamic>.from(cached));
    }
    return UserPreferences(userId: userId);
  }

  Future<UserPreferences> upsertPreferences(UserPreferences prefs) async {
    await GetStorage().write(_prefCacheKey(prefs.userId), prefs.toJson());
    final row = await Supa.client
        .from('user_preferences')
        .upsert(prefs.toJson())
        .select()
        .single()
        .timeout(const Duration(seconds: 4));
    final saved = UserPreferences.fromJson(row);
    await GetStorage().write(_prefCacheKey(prefs.userId), saved.toJson());
    return saved;
  }

  Future<List<UserGoal>> fetchGoals(String userId) async {
    final rows = await Supa.client
        .from('user_goals')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows.map(UserGoal.fromJson).toList();
  }

  Future<void> insertGoal(String userId, String title) async {
    await GetStorage().write('user_goal_$userId', title);
    try {
      await Supa.client
          .from('user_goals')
          .insert({'user_id': userId, 'title': title})
          .timeout(const Duration(seconds: 4));
    } on Object catch (e) {
      debugPrint('insertGoal remote error (saved locally): $e');
    }
  }

  Future<UserGoal> updateGoal(UserGoal goal) async {
    final map = goal.toJson()..remove('id');
    final row = await Supa.client
        .from('user_goals')
        .update(map)
        .eq('id', goal.id)
        .select()
        .single();
    return UserGoal.fromJson(row);
  }

  Future<void> deleteGoal(String id) async {
    await Supa.client.from('user_goals').delete().eq('id', id);
  }
}
