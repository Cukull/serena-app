import 'package:get_storage/get_storage.dart';
import 'package:serena/models/focus_session.dart';
import 'package:serena/services/supabase_client.dart';

/// Query & cache lokal `focus_sessions`.
class FocusRepository {
  static const _cachePrefix = 'cached_focus_sessions_';

  List<FocusSession> getLocalSessions(String userId) {
    try {
      final list = GetStorage().read<List<dynamic>>('$_cachePrefix$userId');
      if (list != null) {
        return list
            .map(
              (e) => FocusSession.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      }
    } catch (_) {}
    return [];
  }

  void saveLocalSessions(String userId, List<FocusSession> sessions) {
    try {
      GetStorage().write(
        '$_cachePrefix$userId',
        sessions.map((s) => s.toJson()).toList(),
      );
    } catch (_) {}
  }

  Future<List<FocusSession>> fetchSessions(
    String userId, {
    int? limit = 30,
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      var query = Supa.client
          .from('focus_sessions')
          .select()
          .eq('user_id', userId);
      if (from != null) {
        query = query.gte('started_at', from.toUtc().toIso8601String());
      }
      if (to != null) {
        query = query.lte('started_at', to.toUtc().toIso8601String());
      }
      final ordered = query.order('started_at', ascending: false);
      final rows = limit == null ? await ordered : await ordered.limit(limit);
      final sessions = rows.map(FocusSession.fromJson).toList();
      if (from == null && to == null && (limit == null || limit >= 30)) {
        saveLocalSessions(userId, sessions);
      }
      return sessions;
    } on Object {
      final local = getLocalSessions(userId);
      if (local.isNotEmpty) return local;
      rethrow;
    }
  }

  Future<FocusSession> insertSession(FocusSession session) async {
    final localId = session.id.isNotEmpty
        ? session.id
        : 'local_${DateTime.now().microsecondsSinceEpoch}';
    final localSession = session.copyWith(id: localId);
    final currentLocal = getLocalSessions(session.userId);
    currentLocal.insert(0, localSession);
    saveLocalSessions(session.userId, currentLocal);

    try {
      final map = session.toJson()..remove('id');
      final row = await Supa.client
          .from('focus_sessions')
          .insert(map)
          .select()
          .single();
      final created = FocusSession.fromJson(row);
      final list = getLocalSessions(session.userId);
      final idx = list.indexWhere((s) => s.id == localId);
      if (idx != -1) {
        list[idx] = created;
      } else {
        list.insert(0, created);
      }
      saveLocalSessions(session.userId, list);
      return created;
    } on Object {
      return localSession;
    }
  }

  Future<void> deleteSession(String id, {String? userId}) async {
    if (userId != null) {
      final list = getLocalSessions(userId)..removeWhere((s) => s.id == id);
      saveLocalSessions(userId, list);
    }
    if (id.startsWith('local_')) return;
    await Supa.client.from('focus_sessions').delete().eq('id', id);
  }
}
