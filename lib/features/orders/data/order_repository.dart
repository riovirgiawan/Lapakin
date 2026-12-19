
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models/order_model.dart';

class CheckoutStorePayload {
  final String storeId;
  final String fulfillmentMethod; // 'pickup' | 'delivery'
  final double? deliveryLatitude;
  final double? deliveryLongitude;
  final double distanceKm;
  final double deliveryFee;
  final String paymentMethod; // 'Cash' | 'COD'
  final List<CheckoutItemPayload> items;

  const CheckoutStorePayload({
    required this.storeId,
    required this.fulfillmentMethod,
    this.deliveryLatitude,
    this.deliveryLongitude,
    required this.distanceKm,
    required this.deliveryFee,
    required this.paymentMethod,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
        'store_id': storeId,
        'fulfillment_method': fulfillmentMethod,
        'delivery_latitude': deliveryLatitude,
        'delivery_longitude': deliveryLongitude,
        'distance_km': distanceKm,
        'delivery_fee': deliveryFee,
        'payment_method': paymentMethod.toLowerCase(),
        'items': items.map((e) => e.toJson()).toList(),
      };
}

class CheckoutItemPayload {
  final String productId;
  final int quantity;

  const CheckoutItemPayload({
    required this.productId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'quantity': quantity,
      };
}

class OrderRepository {
  OrderRepository(this._client);

  final SupabaseClient _client;

  /// Menjalankan checkout multi-warung secara atomik di Supabase via RPC.
  Future<List<OrderModel>> createMultiStoreCheckout({
    required String checkoutGroupId,
    required List<CheckoutStorePayload> storeOrders,
  }) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Pengguna belum login sebagai Buyer.');
    }

    final response = await _client.rpc(
      'create_multi_store_checkout',
      params: {
        'p_checkout_group_id': checkoutGroupId,
        'p_buyer_id': user.id,
        'p_orders': storeOrders.map((e) => e.toJson()).toList(),
      },
    );

    if (response is List) {
      return _parseOrders(response);
    }

    return getBuyerOrders(buyerId: user.id);
  }

  /// Mengambil riwayat pesanan Buyer tanpa mengekspos HPP.
  /// Detail item diambil melalui view buyer_order_items.
  Future<List<OrderModel>> getBuyerOrders({
    required String buyerId,
  }) async {
    final data = await _client
        .from('orders')
        .select('*, stores(store_name)')
        .eq('buyer_id', buyerId)
        .order('created_at', ascending: false);

    final orders = List<Map<String, dynamic>>.from(data);

    if (orders.isEmpty) {
      return [];
    }

    final orderIds = orders
        .map((order) => order['id'] as String)
        .toList();

    final itemData = await _client
        .from('buyer_order_items')
        .select()
        .inFilter('order_id', orderIds);

    final itemsByOrder =
        <String, List<Map<String, dynamic>>>{};

    for (final item in itemData) {
      final orderId = item['order_id'] as String;

      itemsByOrder.putIfAbsent(orderId, () => []);

      itemsByOrder[orderId]!.add(
        Map<String, dynamic>.from(item),
      );
    }

    for (final order in orders) {
      final orderId = order['id'] as String;

      order['order_items'] = itemsByOrder[orderId] ?? [];
    }

    return _parseOrders(orders);
  }

  /// Mengambil detail pesanan Buyer berdasarkan ID.
  /// Menggunakan buyer_order_items agar HPP tidak ikut terbaca.
  Future<OrderModel?> getOrderById({
    required String orderId,
  }) async {
    final data = await _client
        .from('orders')
        .select('*, stores(store_name)')
        .eq('id', orderId)
        .maybeSingle();

    if (data == null) {
      return null;
    }

    final order = Map<String, dynamic>.from(data);

    final itemData = await _client
        .from('buyer_order_items')
        .select()
        .eq('order_id', orderId);

    order['order_items'] = itemData
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    return OrderModel.fromJson(order);
  }

  /// Mengubah data JSON menjadi daftar OrderModel.
  List<OrderModel> _parseOrders(dynamic raw) {
    if (raw is! List) {
      return const [];
    }

    final result = <OrderModel>[];

    for (final entry in raw) {
      if (entry is Map<String, dynamic>) {
        result.add(OrderModel.fromJson(entry));
      } else if (entry is Map) {
        result.add(
          OrderModel.fromJson(
            Map<String, dynamic>.from(entry),
          ),
        );
      }
    }

    return result;
  }
}
