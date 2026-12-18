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
        'payment_method': paymentMethod,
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
  /// Sesuaikan nama RPC ('create_multi_store_checkout') dengan skema SQL tim.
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

  Future<List<OrderModel>> getBuyerOrders({required String buyerId}) async {
    final data = await _client
        .from('orders')
        .select('*, stores(store_name), order_items(*)')
        .eq('buyer_id', buyerId)
        .order('created_at', ascending: false);

    return _parseOrders(data);
  }

  Future<OrderModel?> getOrderById({required String orderId}) async {
    final data = await _client
        .from('orders')
        .select('*, stores(store_name), order_items(*)')
        .eq('id', orderId)
        .maybeSingle();

    if (data == null) return null;
    return OrderModel.fromJson(data);
  }

  List<OrderModel> _parseOrders(dynamic raw) {
    if (raw is! List) return const [];
    final result = <OrderModel>[];
    for (final entry in raw) {
      if (entry is Map<String, dynamic>) {
        result.add(OrderModel.fromJson(entry));
      } else if (entry is Map) {
        result.add(OrderModel.fromJson(Map<String, dynamic>.from(entry)));
      }
    }
    return result;
  }
}