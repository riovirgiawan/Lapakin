import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/models/product.dart';
import '../../../shared/models/store.dart';

class MarketplaceRepository {
  final SupabaseClient _client;

  MarketplaceRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  static const String _storeColumns =
      'id, owner_id, store_name, description, address, '
      'latitude, longitude, delivery_enabled, '
      'delivery_fee_per_km, is_active, created_at, updated_at';

  // Hanya kolom produk yang boleh dibaca Guest dan Buyer.
  // cost_price sengaja tidak disertakan.
  static const String _productColumns =
      'id, store_id, product_name, description, image_url, '
      'selling_price, stock, minimum_stock, is_active, '
      'created_at, updated_at';

  Future<List<Store>> getActiveStores() async {
    final response = await _client
        .from('stores')
        .select(_storeColumns)
        .eq('is_active', true)
        .order('store_name', ascending: true);

    return (response as List)
        .map((item) => Store.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<Store?> getStoreById(String storeId) async {
    final response = await _client
        .from('stores')
        .select(_storeColumns)
        .eq('id', storeId)
        .eq('is_active', true)
        .maybeSingle();

    if (response == null) return null;

    return Store.fromJson(Map<String, dynamic>.from(response));
  }

  Future<List<Product>> getProductsByStore(String storeId) async {
    final response = await _client
        .from('products')
        .select(_productColumns)
        .eq('store_id', storeId)
        .order('product_name', ascending: true);

    return (response as List)
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  // Mengambil produk dari seluruh warung yang masih aktif.
  // Produk tidak aktif atau stok habis tetap ditampilkan
  // agar status ketersediaannya dapat diketahui pembeli.
  Future<List<Product>> getCatalogProducts() async {
    final activeStores = await getActiveStores();

    if (activeStores.isEmpty) {
      return [];
    }

    final activeStoreIds = activeStores.map((store) => store.id).toList();

    final response = await _client
        .from('products')
        .select(_productColumns)
        .inFilter('store_id', activeStoreIds)
        .order('product_name', ascending: true);

    return (response as List)
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<Product?> getProductById(String productId) async {
    final response = await _client
        .from('products')
        .select(_productColumns)
        .eq('id', productId)
        .maybeSingle();

    if (response == null) return null;

    return Product.fromJson(Map<String, dynamic>.from(response));
  }
}
