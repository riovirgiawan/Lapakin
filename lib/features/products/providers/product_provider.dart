
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/services/notification_service.dart';
import '../../../shared/models/product.dart';
import '../data/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(
    this._repository, {
    NotificationService? notificationService,
  }) : _notificationService =
            notificationService ?? NotificationService();

  final ProductRepository _repository;
  final NotificationService _notificationService;

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _warningMessage;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get warningMessage => _warningMessage;

  Future<bool> loadMyProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _repository.getMyProducts();
      await _syncStockNotification(_products);
      return true;
    } catch (error) {
      _errorMessage = 'Gagal mengambil daftar produk: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createMyProduct(
    Product product, {
    XFile? image,
  }) async {
    final validationError = _validateProduct(product);

    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _warningMessage = null;
    notifyListeners();

    try {
      final createdProduct = await _repository.createMyProduct(
        product,
        image: image,
      );

      _products = [
        ..._products,
        createdProduct,
      ];

      await _syncStockNotification([createdProduct]);
      return true;
    } on ProductInitialStockException catch (error) {
      _warningMessage = error.message;

      try {
        _products = await _repository.getMyProducts();
        await _syncStockNotification(_products);
      } catch (refreshError) {
        _warningMessage =
            '${error.message} '
            'Daftar produk gagal dimuat ulang: $refreshError';
      }

      return true;
    } catch (error) {
      _errorMessage = 'Gagal menambahkan produk: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateMyProduct(
    Product product, {
    XFile? image,
  }) async {
    final validationError = _validateProduct(product);

    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    if (product.id == null || product.id!.trim().isEmpty) {
      _errorMessage = 'ID produk tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedProduct = await _repository.updateMyProduct(
        product,
        image: image,
      );

      _products = _products.map((item) {
        return item.id == updatedProduct.id ? updatedProduct : item;
      }).toList();

      await _syncStockNotification([updatedProduct]);
      return true;
    } catch (error) {
      _errorMessage = 'Gagal memperbarui produk: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteMyProduct(String productId) async {
    if (productId.trim().isEmpty) {
      _errorMessage = 'ID produk tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteMyProduct(productId);

      _products = _products
          .where((product) => product.id != productId)
          .toList();

      return true;
    } catch (error) {
      _errorMessage = 'Gagal menghapus produk: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncStockNotification(
    List<Product> products,
  ) async {
    try {
      await _notificationService.initialize(
        requestPermission: false,
      );

      for (final product in products) {
        final productId = product.id;

        if (productId == null || productId.trim().isEmpty) {
          continue;
        }

        if (product.stock > product.minStock) {
          await _notificationService.checkLowStock(
            productId: productId,
            productName: product.productName,
            stock: product.stock,
            minStock: product.minStock,
          );
        }
      }

      final lowStockProducts = products.where((product) {
        final productId = product.id;

        return productId != null &&
            productId.trim().isNotEmpty &&
            product.stock <= product.minStock;
      }).toList();

      if (lowStockProducts.isEmpty) return;

      await _notificationService.requestNotificationPermission();

      for (final product in lowStockProducts) {
        await _notificationService.checkLowStock(
          productId: product.id!,
          productName: product.productName,
          stock: product.stock,
          minStock: product.minStock,
        );
      }
    } catch (error) {
      debugPrint('Gagal menyinkronkan notifikasi stok: $error');
    }
  }

  String? _validateProduct(Product product) {
    if (product.productName.trim().isEmpty) {
      return 'Nama produk wajib diisi.';
    }

    if (!product.costPrice.isFinite || product.costPrice < 0) {
      return 'Harga modal tidak valid.';
    }

    if (!product.sellingPrice.isFinite || product.sellingPrice < 0) {
      return 'Harga jual tidak valid.';
    }

    if (product.stock < 0) {
      return 'Stok tidak boleh negatif.';
    }

    if (product.minStock < 0) {
      return 'Minimum stok tidak boleh negatif.';
    }

    return null;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearWarning() {
    _warningMessage = null;
    notifyListeners();
  }
}
