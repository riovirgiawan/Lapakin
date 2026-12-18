import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalCartService {
  static const String _storageKey = 'lapakin_guest_cart_v1';

  Future<Map<String, int>> getItems() async {
    final preferences = await SharedPreferences.getInstance();
    final rawData = preferences.getString(_storageKey);

    if (rawData == null || rawData.isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(rawData) as Map<String, dynamic>;

      return decoded.map((key, value) {
        return MapEntry(key, (value as num).toInt());
      });
    } catch (_) {
      // Data yang tidak valid tidak langsung dihapus.
      // Kegagalan membaca ditangani oleh pemanggil.
      rethrow;
    }
  }

  Future<void> saveItems(Map<String, int> items) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(_storageKey, jsonEncode(items));
  }

  Future<void> addItem(String productId, {int quantity = 1}) async {
    final items = await getItems();

    items[productId] = (items[productId] ?? 0) + quantity;

    await saveItems(items);
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final items = await getItems();

    if (!items.containsKey(productId)) return;

    if (quantity < 1) {
      items.remove(productId);
    } else {
      items[productId] = quantity;
    }

    await saveItems(items);
  }

  Future<void> removeItem(String productId) async {
    final items = await getItems();

    items.remove(productId);

    await saveItems(items);
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_storageKey);
  }
}
