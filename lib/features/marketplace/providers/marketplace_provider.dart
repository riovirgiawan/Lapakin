import 'package:flutter/foundation.dart';

import '../../../shared/models/product.dart';
import '../../../shared/models/store.dart';
import '../data/marketplace_repository.dart';

class MarketplaceProvider extends ChangeNotifier {
  final MarketplaceRepository _repository;

  MarketplaceProvider(this._repository);

  List<Store> _stores = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Store> get stores => List.unmodifiable(_stores);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasStores => _stores.isNotEmpty;

  Future<void> loadStores() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _stores = await _repository.getActiveStores();
    } catch (error) {
      _errorMessage =
          'Tidak dapat memuat daftar warung. '
          'Periksa koneksi internet dan coba kembali.';

      debugPrint('MarketplaceProvider.loadStores error: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Store?> getStoreById(String storeId) async {
    try {
      return await _repository.getStoreById(storeId);
    } catch (error) {
      debugPrint('MarketplaceProvider.getStoreById error: $error');
      rethrow;
    }
  }

  Future<List<Product>> getProductsByStore(String storeId) async {
    try {
      return await _repository.getProductsByStore(storeId);
    } catch (error) {
      debugPrint('MarketplaceProvider.getProductsByStore error: $error');
      rethrow;
    }
  }

  // Data produk untuk pencarian dan filter katalog.
  Future<List<Product>> getCatalogProducts() async {
    try {
      return await _repository.getCatalogProducts();
    } catch (error) {
      debugPrint('MarketplaceProvider.getCatalogProducts error: $error');
      rethrow;
    }
  }

  Future<Product?> getProductById(String productId) async {
    try {
      return await _repository.getProductById(productId);
    } catch (error) {
      debugPrint('MarketplaceProvider.getProductById error: $error');
      rethrow;
    }
  }
}
