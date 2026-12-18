
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  NotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    SharedPreferencesAsync? preferences,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _preferences = preferences ?? SharedPreferencesAsync();

  final FlutterLocalNotificationsPlugin _plugin;
  final SharedPreferencesAsync _preferences;

  static const String _channelId = 'low_stock_notifications';
  static const String _channelName = 'Peringatan Stok Minimum';
  static const String _channelDescription =
      'Notifikasi ketika stok produk mencapai batas minimum.';

  static const String _preferencePrefix = 'low_stock_notified_';

  bool _isInitialized = false;

  bool get _isAndroid {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  Future<void> initialize({
    bool requestPermission = true,
  }) async {
    if (!_isAndroid) return;

    if (!_isInitialized) {
      const initializationSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );

      await _plugin.initialize(
        settings: initializationSettings,
      );

      _isInitialized = true;
    }

    if (requestPermission) {
      await requestNotificationPermission();
    }
  }

  Future<bool> requestNotificationPermission() async {
    if (!_isAndroid) return false;

    await initialize(requestPermission: false);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final isEnabled =
        await androidPlugin?.areNotificationsEnabled() ?? false;

    if (isEnabled) return true;

    final granted =
        await androidPlugin?.requestNotificationsPermission() ?? false;

    return granted;
  }

  Future<bool> checkLowStock({
    required String productId,
    required String productName,
    required int stock,
    required int minStock,
  }) async {
    if (productId.trim().isEmpty) return false;
    if (!_isAndroid) return false;

    await initialize(requestPermission: false);

    final preferenceKey = '$_preferencePrefix$productId';
    final notificationId = _createNotificationId(productId);

    if (stock > minStock) {
      await _preferences.remove(preferenceKey);
      await _plugin.cancel(id: notificationId);
      return false;
    }

    final hasBeenNotified =
        await _preferences.getBool(preferenceKey) ?? false;

    if (hasBeenNotified) return false;

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final isEnabled =
        await androidPlugin?.areNotificationsEnabled() ?? false;

    if (!isEnabled) return false;

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        onlyAlertOnce: true,
      ),
    );

    await _plugin.show(
      id: notificationId,
      title: 'StokWarung - Peringatan Stok Menipis!',
      body: 'Stok produk $productName tersisa $stock unit. '
          'Jumlah tersebut sudah mencapai batas minimum '
          'stok yang ditentukan. Segera lakukan pengisian '
          'ulang stok produk.',
      notificationDetails: notificationDetails,
      payload: productId,
    );

    await _preferences.setBool(preferenceKey, true);

    return true;
  }

  int _createNotificationId(String productId) {
    var hash = 0x811C9DC5;

    for (final codeUnit in productId.codeUnits) {
      hash = (hash ^ codeUnit) * 0x01000193;
      hash &= 0x7FFFFFFF;
    }

    return hash == 0 ? 1 : hash;
  }
}
