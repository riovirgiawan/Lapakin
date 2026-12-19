
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/models/product.dart';

class InventoryRepository {
  InventoryRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  User _requireCurrentUser() {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw const AuthException('Seller belum login.');
    }

    return user;
  }

  Future<String> _getMyStoreId() async {
    final user = _requireCurrentUser();

    final response = await _client
        .from('stores')
        .select('id')
        .eq('owner_id', user.id)
        .maybeSingle();

    if (response == null) {
      throw StateError('Profil warung belum dibuat.');
    }

    return response['id'] as String;
  }

  Future<List<Product>> getMyProducts() async {
    final storeId = await _getMyStoreId();

    final response = await _client
        .from('products')
        .select()
        .eq('store_id', storeId)
        .order('product_name', ascending: true);

    return response
        .map((item) => Product.fromMap(item))
        .toList();
  }

  Future<StockAdjustmentResult> adjustProductStock({
    required String productId,
    required String movementType,
    required int quantityChange,
    String? note,
  }) async {
    if (productId.trim().isEmpty) {
      throw ArgumentError('ID produk tidak boleh kosong.');
    }

    if (!['IN', 'OUT', 'ADJUSTMENT'].contains(movementType)) {
      throw ArgumentError('Jenis perubahan stok tidak valid.');
    }

    if (quantityChange == 0) {
      throw ArgumentError('Perubahan stok tidak boleh nol.');
    }

    if (movementType == 'IN' && quantityChange < 0) {
      throw ArgumentError('Stok masuk harus bernilai positif.');
    }

    if (movementType == 'OUT' && quantityChange > 0) {
      throw ArgumentError('Stok keluar harus bernilai negatif.');
    }

    _requireCurrentUser();

    final response = await _client.rpc(
      'adjust_product_stock',
      params: {
        'p_product_id': productId,
        'p_movement_type': movementType,
        'p_quantity_change': quantityChange,
        'p_note': note?.trim().isEmpty ?? true ? null : note!.trim(),
      },
    );

    final result = _extractSingleRow(response);

    return StockAdjustmentResult.fromMap(result);
  }

  Future<List<Map<String, dynamic>>> getStockMovements(
    String productId,
  ) async {
    if (productId.trim().isEmpty) {
      throw ArgumentError('ID produk tidak boleh kosong.');
    }

    _requireCurrentUser();

    final response = await _client
        .from('stock_movements')
        .select(
          'id, product_id, order_id, actor_id, '
          'movement_type, quantity_change, note, created_at',
        )
        .eq('product_id', productId)
        .order('created_at', ascending: false);

    return response
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Map<String, dynamic> _extractSingleRow(dynamic response) {
    if (response is List && response.isNotEmpty) {
      return Map<String, dynamic>.from(response.first as Map);
    }

    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }

    throw StateError(
      'Database tidak mengembalikan hasil perubahan stok.',
    );
  }
}

class StockAdjustmentResult {
  const StockAdjustmentResult({
    required this.previousStock,
    required this.currentStock,
    required this.minStock,
    required this.productName,
  });

  final int previousStock;
  final int currentStock;
  final int minStock;
  final String productName;

  factory StockAdjustmentResult.fromMap(
    Map<String, dynamic> map,
  ) {
    return StockAdjustmentResult(
      previousStock: _toInt(map['previous_stock']),
      currentStock: _toInt(map['current_stock']),
      minStock: _toInt(map['min_stock']),
      productName: map['product_name'] as String,
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? 0;
  }
}
