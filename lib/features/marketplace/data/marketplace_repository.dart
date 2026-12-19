
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/models/product.dart';
import '../../../shared/models/store.dart';

class MarketplaceRepository {
  final SupabaseClient _client;

  MarketplaceRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  // View publik: tidak mengekspos owner_id.
  static const String _storeColumns =
      'id, store_name, description, address, image_url, '
      'latitude, longitude, delivery_enabled, '
      'base_delivery_fee, delivery_fee_per_km, '
      'created_at, updated_at';

  // View publik: tidak mengekspos cost_price.
  static const String _productColumns =
      'id, store_id, product_name, description, category, image_url, '
      'selling_price, stock, minimum_stock, is_active, '
      'created_at, updated_at';

  Future<List<Store>> getActiveStores() async {
    final response = await _client
        .from('public_stores')
        .select(_storeColumns)
        .order('store_name', ascending: true);

    return (response as List)
        .map(
          (item) => Store.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  Future<Store?> getStoreById(String storeId) async {
    final response = await _client
        .from('public_stores')
        .select(_storeColumns)
        .eq('id', storeId)
        .maybeSingle();

    if (response == null) return null;

    return Store.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  Future<List<Product>> getProductsByStore(String storeId) async {
    final response = await _client
        .from('public_products')
        .select(_productColumns)
        .eq('store_id', storeId)
        .order('product_name', ascending: true);

    return (response as List)
        .map(
          (item) => Product.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  // Mengambil produk dari seluruh warung aktif.
  // Produk tidak aktif dan stok habis tetap dapat ditampilkan
  // agar status ketersediaannya diketahui pembeli.
  Future<List<Product>> getCatalogProducts() async {
    final response = await _client
        .from('public_products')
        .select(_productColumns)
        .order('product_name', ascending: true);

    return (response as List)
        .map(
          (item) => Product.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  Future<Product?> getProductById(String productId) async {
    final response = await _client
        .from('public_products')
        .select(_productColumns)
        .eq('id', productId)
        .maybeSingle();

    if (response == null) return null;

    return Product.fromJson(
      Map<String, dynamic>.from(response),
    );
  }
}
