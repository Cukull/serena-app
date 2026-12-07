import 'package:serena/models/achievement.dart';
import 'package:serena/services/supabase_client.dart';

/// Query `achievements` & `user_achievements`.
class AchievementRepository {
  Future<List<Achievement>> fetchAchievements() async {
    final rows = await Supa.client
        .from('achievements')
        .select()
        .order('code', ascending: true);
    return rows.map(Achievement.fromJson).toList();
  }

  Future<List<UserAchievement>> fetchUserAchievements(String userId) async {
    final rows = await Supa.client
        .from('user_achievements')
        .select('*, achievements(*)')
        .eq('user_id', userId);
    return rows.map(UserAchievement.fromJson).toList();
  }
}
