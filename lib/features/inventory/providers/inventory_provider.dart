
import 'package:flutter/foundation.dart';

import '../../../core/services/notification_service.dart';
import '../../../shared/models/product.dart';
import '../data/inventory_repository.dart';

class InventoryProvider extends ChangeNotifier {
  InventoryProvider(
    this._repository, {
    NotificationService? notificationService,
  }) : _notificationService =
            notificationService ?? NotificationService();

  final InventoryRepository _repository;
  final NotificationService _notificationService;

  List<Product> _products = [];
  List<Map<String, dynamic>> _stockMovements = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isLoadingMovements = false;
  bool _notificationsInitialized = false;

  String? _errorMessage;
  String? _stockMovementsProductId;

  List<Product> get products => List.unmodifiable(_products);

  List<Product> get lowStockProducts {
    return List.unmodifiable(
      _products.where(
        (product) => product.stock <= product.minStock,
      ),
    );
  }

  List<Map<String, dynamic>> get stockMovements {
    return List.unmodifiable(_stockMovements);
  }

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isLoadingMovements => _isLoadingMovements;

  int get lowStockCount => lowStockProducts.length;

  String? get errorMessage => _errorMessage;

  String? get stockMovementsProductId => _stockMovementsProductId;

  Future<bool> loadMyProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _repository.getMyProducts();
      await _syncLowStockNotifications(_products);

      return true;
    } catch (error) {
      _errorMessage = 'Gagal mengambil data stok produk: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<StockAdjustmentResult?> adjustProductStock({
    required String productId,
    required String movementType,
    required int quantityChange,
    String? note,
  }) async {
    if (productId.trim().isEmpty) {
      _errorMessage = 'ID produk tidak boleh kosong.';
      notifyListeners();
      return null;
    }

    if (!['IN', 'OUT', 'ADJUSTMENT'].contains(movementType)) {
      _errorMessage = 'Jenis perubahan stok tidak valid.';
      notifyListeners();
      return null;
    }

    if (quantityChange == 0) {
      _errorMessage = 'Jumlah perubahan stok tidak boleh nol.';
      notifyListeners();
      return null;
    }

    if (movementType == 'IN' && quantityChange < 0) {
      _errorMessage = 'Jumlah stok masuk harus positif.';
      notifyListeners();
      return null;
    }

    if (movementType == 'OUT' && quantityChange > 0) {
      _errorMessage = 'Jumlah stok keluar harus negatif.';
      notifyListeners();
      return null;
    }

    if (_isSaving) return null;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.adjustProductStock(
        productId: productId,
        movementType: movementType,
        quantityChange: quantityChange,
        note: note,
      );

      _products = _products.map((product) {
        if (product.id != productId) {
          return product;
        }

        return Product(
          id: product.id,
          storeId: product.storeId,
          productName: product.productName,
          description: product.description,
          category: product.category,
          imageUrl: product.imageUrl,
          costPrice: product.costPrice,
          sellingPrice: product.sellingPrice,
          stock: result.currentStock,
          minStock: result.minStock,
          isActive: product.isActive,
          createdAt: product.createdAt,
          updatedAt: product.updatedAt,
        );
      }).toList();

      await _syncLowStockNotifications(_products);

      _stockMovementsProductId = null;
      _stockMovements = [];

      return result;
    } catch (error) {
      _errorMessage = 'Gagal mengubah stok produk: $error';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> _syncLowStockNotifications(
    List<Product> products,
  ) async {
    try {
      if (!_notificationsInitialized) {
        await _notificationService.initialize(
          requestPermission: false,
        );

        _notificationsInitialized = true;
      }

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
      debugPrint('Pemeriksaan notifikasi stok gagal: $error');
    }
  }

  Future<bool> loadStockMovements(String productId) async {
    if (productId.trim().isEmpty) {
      _errorMessage = 'ID produk tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    _isLoadingMovements = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _stockMovements = await _repository.getStockMovements(productId);
      _stockMovementsProductId = productId;

      return true;
    } catch (error) {
      _errorMessage = 'Gagal mengambil riwayat perubahan stok: $error';
      return false;
    } finally {
      _isLoadingMovements = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
