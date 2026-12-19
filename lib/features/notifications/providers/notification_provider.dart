import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models/notification_model.dart';
import '../data/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider(this._repository);

  final NotificationRepository _repository;

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;
  RealtimeChannel? _channel;
  String? _listeningUserId;

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get unreadCount =>
      _notifications.where((item) => !item.isRead).length;

  Future<void> loadNotifications(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _notifications =
          await _repository.getMyNotifications(userId: userId);
    } catch (error) {
      _errorMessage = 'Notifikasi gagal dimuat: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startListening(
    String userId, {
    VoidCallback? onNotificationReceived,
  }) async {
    if (_listeningUserId == userId && _channel != null) {
      return;
    }

    await stopListening();

    _listeningUserId = userId;
    await loadNotifications(userId);

    _channel = _repository.subscribeToNotifications(
      userId: userId,
      onChanged: () async {
        await loadNotifications(userId);
        onNotificationReceived?.call();
      },
    );
  }

  Future<void> stopListening() async {
    final channel = _channel;
    _channel = null;
    _listeningUserId = null;

    if (channel != null) {
      try {
        await _repository.unsubscribe(channel);
      } catch (_) {}
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final index =
        _notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1 || _notifications[index].isRead) return;

    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();

    try {
      await _repository.markAsRead(notificationId: notificationId);
    } catch (error) {
      _notifications[index] = _notifications[index].copyWith(isRead: false);
      _errorMessage = 'Gagal menandai notifikasi: $error';
      notifyListeners();
    }
  }

  Future<void> markAllAsRead(String userId) async {
    if (unreadCount == 0) return;

    final previous = List<NotificationModel>.from(_notifications);
    _notifications = _notifications
        .map((item) => item.copyWith(isRead: true))
        .toList();
    notifyListeners();

    try {
      await _repository.markAllAsRead(userId: userId);
    } catch (error) {
      _notifications = previous;
      _errorMessage = 'Gagal menandai semua notifikasi: $error';
      notifyListeners();
    }
  }

  void clear() {
    _notifications = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}

