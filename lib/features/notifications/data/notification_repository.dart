import 'package:supabase_flutter/supabase_flutter.dart';

import 'models/notification_model.dart';

class NotificationRepository {
  NotificationRepository(this._client);

  final SupabaseClient _client;

  Future<List<NotificationModel>> getMyNotifications({
    required String userId,
  }) async {
    final data = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return data
        .map((row) => NotificationModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<void> markAsRead({
    required String notificationId,
  }) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  Future<void> markAllAsRead({
    required String userId,
  }) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }

  RealtimeChannel subscribeToNotifications({
    required String userId,
    required void Function() onChanged,
  }) {
    final channel = _client.channel('buyer-notifications-$userId');

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (_) {
            onChanged();
          },
        )
        .subscribe();

    return channel;
  }

  Future<void> unsubscribe(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}

