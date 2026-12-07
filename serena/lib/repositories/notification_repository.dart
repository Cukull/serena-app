import 'package:serena/models/app_notification.dart';
import 'package:serena/services/supabase_client.dart';

/// Query & update `notifications`.
class NotificationRepository {
  Future<List<AppNotification>> fetchNotifications(String userId) async {
    final rows = await Supa.client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows.map(AppNotification.fromJson).toList();
  }

  Future<AppNotification> createNotification(AppNotification item) async {
    final map = item.toJson()..remove('id');
    final row = await Supa.client
        .from('notifications')
        .insert(map)
        .select()
        .single();
    return AppNotification.fromJson(row);
  }

  Future<void> markAsRead(String id) async {
    await Supa.client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', id);
  }

  Future<void> markAllAsRead(String userId) async {
    await Supa.client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }

  Future<void> deleteNotification(String id) async {
    await Supa.client.from('notifications').delete().eq('id', id);
  }
}
