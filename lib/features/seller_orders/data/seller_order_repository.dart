
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../orders/data/models/order_model.dart';

class SellerOrderRepository {
  SellerOrderRepository(this._client);

  final SupabaseClient _client;

  /// Mengambil pesanan milik toko Seller yang sedang login.
  /// RLS orders dan order_items tetap membatasi akses data.
  Future<List<OrderModel>> getSellerOrders() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Pengguna belum login.');
    }

    final data = await _client
        .from('orders')
        .select('*, stores(store_name), order_items(*)')
        .order('created_at', ascending: false);

    return _parseOrders(data);
  }

  /// Mengambil detail satu pesanan milik toko Seller.
  Future<OrderModel?> getSellerOrderById({
    required String orderId,
  }) async {
    final data = await _client
        .from('orders')
        .select('*, stores(store_name), order_items(*)')
        .eq('id', orderId)
        .maybeSingle();

    if (data == null) {
      return null;
    }

    return OrderModel.fromJson(
      Map<String, dynamic>.from(data),
    );
  }

  /// Menerima pesanan dan mengurangi stok secara atomik.
  Future<void> acceptOrder({
    required String orderId,
  }) async {
    await _client.rpc(
      'accept_seller_order',
      params: {
        'p_order_id': orderId,
      },
    );
  }

  /// Membatalkan pesanan dengan alasan.
  Future<void> cancelOrder({
    required String orderId,
    required String reason,
  }) async {
    await _client.rpc(
      'cancel_seller_order',
      params: {
        'p_order_id': orderId,
        'p_reason': reason,
      },
    );
  }

  /// Mengubah status pesanan menjadi siap diambil atau dikirim.
  Future<void> updateOrderStatus({
    required String orderId,
    required String targetStatus,
  }) async {
    await _client.rpc(
      'update_seller_order_status',
      params: {
        'p_order_id': orderId,
        'p_target_status': targetStatus,
      },
    );
  }

  /// Mengonfirmasi pembayaran.
  Future<void> confirmPayment({
    required String orderId,
  }) async {
    await _client.rpc(
      'confirm_seller_payment',
      params: {
        'p_order_id': orderId,
      },
    );
  }

  /// Menyelesaikan pesanan setelah pembayaran dikonfirmasi.
  Future<void> completeOrder({
    required String orderId,
  }) async {
    await _client.rpc(
      'complete_seller_order',
      params: {
        'p_order_id': orderId,
      },
    );
  }

  List<OrderModel> _parseOrders(dynamic raw) {
    if (raw is! List) {
      return const [];
    }

    return raw.map((entry) {
      return OrderModel.fromJson(
        Map<String, dynamic>.from(entry as Map),
      );
    }).toList();
  }
}
