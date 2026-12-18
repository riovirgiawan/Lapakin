
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/models/product.dart';

class ProductInitialStockException implements Exception {
  const ProductInitialStockException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProductRepository {
  ProductRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const String _bucketName = 'product-images';
  static const int _maxImageSize = 5 * 1024 * 1024;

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
        .order('created_at', ascending: false);

    return response.map((item) => Product.fromMap(item)).toList();
  }

  Future<Product> createMyProduct(
    Product product, {
    XFile? image,
  }) async {
    if (product.stock < 0) {
      throw ArgumentError('Stok awal tidak boleh negatif.');
    }

    final storeId = await _getMyStoreId();
    final initialStock = product.stock;

    final data = product.toInsertMap(storeId: storeId);
    data['image_url'] = null;

    final insertedResponse = await _client
        .from('products')
        .insert(data)
        .select()
        .single();

    final insertedProduct = Product.fromMap(insertedResponse);
    String? uploadedImageUrl;

    Map<String, dynamic> productData =
        Map<String, dynamic>.from(insertedResponse);

    try {
      if (image != null) {
        uploadedImageUrl = await _uploadProductImage(
          image: image,
          storeId: storeId,
          productId: insertedProduct.id!,
        );

        final updatedResponse = await _client
            .from('products')
            .update({'image_url': uploadedImageUrl})
            .eq('id', insertedProduct.id!)
            .eq('store_id', storeId)
            .select()
            .single();

        productData = Map<String, dynamic>.from(updatedResponse);
      }
    } catch (error) {
      if (uploadedImageUrl != null) {
        try {
          await _deleteProductImage(uploadedImageUrl);
        } catch (_) {}
      }

      try {
        await _client
            .from('products')
            .delete()
            .eq('id', insertedProduct.id!)
            .eq('store_id', storeId);
      } catch (_) {}

      rethrow;
    }

    if (initialStock > 0) {
      try {
        final adjustmentResponse = await _client.rpc(
          'adjust_product_stock',
          params: {
            'p_product_id': insertedProduct.id,
            'p_movement_type': 'IN',
            'p_quantity_change': initialStock,
            'p_note': 'Stok awal produk',
          },
        );

        productData['stock'] =
            _extractCurrentStock(adjustmentResponse);
      } catch (error) {
        throw ProductInitialStockException(
          'Produk berhasil dibuat, tetapi stok awal belum berhasil '
          'dicatat. Stok produk masih perlu diperiksa. '
          'Muat ulang daftar produk dan periksa Manajemen Stok. '
          'Detail: $error',
        );
      }
    }

    return Product.fromMap(productData);
  }

  Future<Product> updateMyProduct(
    Product product, {
    XFile? image,
  }) async {
    final productId = product.id;

    if (productId == null || productId.trim().isEmpty) {
      throw ArgumentError('ID produk tidak boleh kosong.');
    }

    final storeId = await _getMyStoreId();

    final existingProduct = await _client
        .from('products')
        .select('image_url')
        .eq('id', productId)
        .eq('store_id', storeId)
        .maybeSingle();

    if (existingProduct == null) {
      throw StateError(
        'Produk tidak ditemukan atau bukan milik warung ini.',
      );
    }

    final oldImageUrl = existingProduct['image_url'] as String?;
    String? uploadedImageUrl;

    late final Product updatedProduct;

    try {
      if (image != null) {
        uploadedImageUrl = await _uploadProductImage(
          image: image,
          storeId: storeId,
          productId: productId,
        );
      }

      final data = product.toUpdateMap();
      data['image_url'] =
          uploadedImageUrl ?? product.imageUrl ?? oldImageUrl;

      final response = await _client
          .from('products')
          .update(data)
          .eq('id', productId)
          .eq('store_id', storeId)
          .select()
          .single();

      updatedProduct = Product.fromMap(response);
    } catch (error) {
      if (uploadedImageUrl != null) {
        try {
          await _deleteProductImage(uploadedImageUrl);
        } catch (_) {}
      }

      rethrow;
    }

    if (uploadedImageUrl != null &&
        oldImageUrl != null &&
        oldImageUrl != uploadedImageUrl) {
      try {
        await _deleteProductImage(oldImageUrl);
      } catch (error) {
        throw StateError(
          'Produk berhasil diperbarui, tetapi foto lama gagal dihapus: $error',
        );
      }
    }

    return updatedProduct;
  }

  Future<void> deleteMyProduct(String productId) async {
    if (productId.trim().isEmpty) {
      throw ArgumentError('ID produk tidak boleh kosong.');
    }

    final storeId = await _getMyStoreId();

    final existingProduct = await _client
        .from('products')
        .select('id, image_url')
        .eq('id', productId)
        .eq('store_id', storeId)
        .maybeSingle();

    if (existingProduct == null) {
      throw StateError(
        'Produk tidak ditemukan atau bukan milik warung ini.',
      );
    }

    final imageUrl = existingProduct['image_url'] as String?;

    try {
      final deletedRows = await _client
          .from('products')
          .delete()
          .eq('id', productId)
          .eq('store_id', storeId)
          .select('id');

      if (deletedRows.isEmpty) {
        throw StateError(
          'Produk tidak dapat dihapus. Periksa kembali hak akses Seller.',
        );
      }
    } on PostgrestException catch (error) {
      if (error.code == '23503') {
        throw StateError(
          'Produk memiliki riwayat stok atau transaksi sehingga '
          'tidak dapat dihapus secara permanen. Gunakan Edit Produk '
          'untuk menonaktifkannya.',
        );
      }

      rethrow;
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        await _deleteProductImage(imageUrl);
      } catch (error) {
        throw StateError(
          'Produk sudah dihapus, tetapi foto gagal dihapus: $error',
        );
      }
    }
  }

  Future<String> _uploadProductImage({
    required XFile image,
    required String storeId,
    required String productId,
  }) async {
    final extension = image.name.split('.').last.toLowerCase();

    final contentType = switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      _ => throw ArgumentError('Format foto produk tidak didukung.'),
    };

    final bytes = await image.readAsBytes();

    if (bytes.isEmpty) {
      throw StateError('File foto produk kosong.');
    }

    if (bytes.length > _maxImageSize) {
      throw StateError('Ukuran foto produk maksimal 5 MB.');
    }

    final path =
        '$storeId/$productId/${DateTime.now().microsecondsSinceEpoch}.$extension';

    final storage = _client.storage.from(_bucketName);

    await storage.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(
        contentType: contentType,
        upsert: false,
      ),
    );

    return storage.getPublicUrl(path);
  }

  Future<void> _deleteProductImage(String imageUrl) async {
    final uri = Uri.tryParse(imageUrl);

    if (uri == null) {
      throw FormatException('URL foto produk tidak valid.');
    }

    final segments = uri.pathSegments;
    final bucketIndex = segments.indexOf(_bucketName);

    if (bucketIndex < 0 || bucketIndex >= segments.length - 1) {
      throw FormatException('Path foto produk tidak valid.');
    }

    final path = segments.skip(bucketIndex + 1).join('/');

    await _client.storage.from(_bucketName).remove([path]);
  }

  int _extractCurrentStock(dynamic response) {
    dynamic row;

    if (response is List && response.isNotEmpty) {
      row = response.first;
    } else if (response is Map) {
      row = response;
    }

    if (row is! Map) {
      throw StateError(
        'Database tidak mengembalikan stok terbaru.',
      );
    }

    final value = row['current_stock'];

    if (value is num) return value.toInt();

    final parsed = int.tryParse(value?.toString() ?? '');

    if (parsed == null) {
      throw StateError(
        'Nilai stok terbaru dari database tidak valid.',
      );
    }

    return parsed;
  }
}
