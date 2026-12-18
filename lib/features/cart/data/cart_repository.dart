import 'package:supabase_flutter/supabase_flutter.dart';

class CartRepository {
  CartRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String get _buyerId {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw const AuthException('Buyer belum login.');
    }

    return user.id;
  }

  Future<Map<String, int>> getBuyerCart() async {
    final response = await _client
        .from('cart_items')
        .select('product_id, quantity')
        .eq('buyer_id', _buyerId);

    final result = <String, int>{};

    for (final row in response) {
      result[row['product_id'] as String] = (row['quantity'] as num).toInt();
    }

    return result;
  }

  Future<void> addItem(String productId, {int quantity = 1}) async {
    final currentCart = await getBuyerCart();
    final newQuantity = (currentCart[productId] ?? 0) + quantity;

    await _client.from('cart_items').upsert({
      'buyer_id': _buyerId,
      'product_id': productId,
      'quantity': newQuantity,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'buyer_id,product_id');
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity < 1) {
      await removeItem(productId);
      return;
    }

    await _client
        .from('cart_items')
        .update({
          'quantity': quantity,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('buyer_id', _buyerId)
        .eq('product_id', productId);
  }

  Future<void> removeItem(String productId) async {
    await _client
        .from('cart_items')
        .delete()
        .eq('buyer_id', _buyerId)
        .eq('product_id', productId);
  }

  /// Memanggil RPC agar seluruh penggabungan berjalan dalam
  /// satu transaksi database.
  ///
  /// Jika RPC gagal, transaksi dibatalkan dan keranjang lokal
  /// tidak boleh dihapus.
  Future<void> mergeGuestCart(Map<String, int> guestItems) async {
    if (guestItems.isEmpty) return;

    final payload = guestItems.entries
        .map((entry) => {'product_id': entry.key, 'quantity': entry.value})
        .toList();

    await _client.rpc('merge_guest_cart', params: {'p_items': payload});
  }
}
