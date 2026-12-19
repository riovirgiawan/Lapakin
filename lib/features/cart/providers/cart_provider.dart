import 'package:flutter/foundation.dart';

import '../../../core/services/local_cart_service.dart';
import '../../../shared/models/product.dart';
import '../../marketplace/data/marketplace_repository.dart';
import '../data/cart_repository.dart';
import '../data/models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  CartProvider({
    required this._localCartService,
    required this._cartRepository,
    required this._marketplaceRepository,
  });

  final LocalCartService _localCartService;
  final CartRepository _cartRepository;
  final MarketplaceRepository _marketplaceRepository;

  final List<CartItem> _items = [];

  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalQuantity {
    return _items.fold(0, (total, item) => total + item.quantity);
  }

  int get selectedQuantity {
    return _items
        .where((item) => item.isSelected)
        .fold(0, (total, item) => total + item.quantity);
  }

  double get selectedTotal {
    return _items
        .where((item) => item.isSelected && item.product != null)
        .fold(
          0,
          (total, item) => total + item.product!.sellingPrice * item.quantity,
        );
  }

  bool get hasSelectedItems {
    return _items.any((item) => item.isSelected);
  }

  bool get canCheckout {
    final selected = _items.where((item) => item.isSelected);

    return selected.isNotEmpty && selected.every((item) => item.hasEnoughStock);
  }

  Map<String, List<CartItem>> get groupedItems {
    final result = <String, List<CartItem>>{};

    for (final item in _items) {
      final storeId = item.product?.storeId ?? 'unknown';

      result.putIfAbsent(storeId, () => []);
      result[storeId]!.add(item);
    }

    return result;
  }

  Future<void> loadGuestCart() async {
    await _load(useBuyerCart: false);
  }

  Future<void> loadBuyerCart() async {
    await _load(useBuyerCart: true);
  }

  Future<void> _load({required bool useBuyerCart}) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final storedItems = useBuyerCart
          ? await _cartRepository.getBuyerCart()
          : await _localCartService.getItems();

      await _hydrateItems(storedItems);

      _isInitialized = true;
    } catch (error) {
      _errorMessage = 'Keranjang gagal dimuat: $error';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _hydrateItems(Map<String, int> storedItems) async {
    final newItems = <CartItem>[];

    final stores = await _marketplaceRepository.getActiveStores();

    for (final entry in storedItems.entries) {
      Product? product;

      try {
        product = await _marketplaceRepository.getProductById(entry.key);
      } catch (_) {
        product = null;
      }

      final storeName = product == null
          ? 'Warung tidak tersedia'
          : stores
                    .where((store) => store.id == product!.storeId)
                    .map((store) => store.storeName)
                    .firstOrNull ??
                'Warung tidak aktif';

      final previousItem = _items
          .where((item) => item.productId == entry.key)
          .firstOrNull;

      newItems.add(
        CartItem(
          productId: entry.key,
          quantity: entry.value,
          product: product,
          storeName: storeName,
          isSelected: previousItem?.isSelected ?? true,
        ),
      );
    }

    _items
      ..clear()
      ..addAll(newItems);

    notifyListeners();
  }

  Future<bool> addProduct(
    Product product, {
    int quantity = 1,
    required bool isBuyer,
  }) async {
    _errorMessage = null;

    if (!product.isAvailable || quantity < 1) {
      _errorMessage = 'Produk tidak tersedia.';
      notifyListeners();
      return false;
    }

    try {
      if (isBuyer) {
        await _cartRepository.addItem(product.id, quantity: quantity);

        await loadBuyerCart();
      } else {
        await _localCartService.addItem(product.id, quantity: quantity);

        await loadGuestCart();
      }

      return _errorMessage == null;
    } catch (error) {
      _errorMessage = 'Produk gagal ditambahkan: $error';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateQuantity(
    String productId,
    int quantity, {
    required bool isBuyer,
  }) async {
    _errorMessage = null;

    try {
      if (isBuyer) {
        await _cartRepository.updateQuantity(productId, quantity);

        await loadBuyerCart();
      } else {
        await _localCartService.updateQuantity(productId, quantity);

        await loadGuestCart();
      }

      return _errorMessage == null;
    } catch (error) {
      _errorMessage = 'Jumlah produk gagal diperbarui: $error';
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeItem(String productId, {required bool isBuyer}) async {
    _errorMessage = null;

    try {
      if (isBuyer) {
        await _cartRepository.removeItem(productId);
        await loadBuyerCart();
      } else {
        await _localCartService.removeItem(productId);
        await loadGuestCart();
      }

      return _errorMessage == null;
    } catch (error) {
      _errorMessage = 'Produk gagal dihapus: $error';
      notifyListeners();
      return false;
    }
  }

  void toggleSelection(String productId, bool selected) {
    final index = _items.indexWhere((item) => item.productId == productId);

    if (index < 0) return;

    _items[index] = _items[index].copyWith(isSelected: selected);

    notifyListeners();
  }

  void toggleSelectAll(bool selected) {
    for (var index = 0; index < _items.length; index++) {
      _items[index] = _items[index].copyWith(isSelected: selected);
    }

    notifyListeners();
  }

  /// Menggabungkan keranjang Guest ke keranjang Buyer.
  ///
  /// Data lokal hanya dihapus setelah RPC berhasil.
  /// Jika RPC gagal, data lokal tetap dipertahankan.
  Future<bool> mergeGuestCart() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final guestItems = await _localCartService.getItems();

      if (guestItems.isNotEmpty) {
        // RPC harus menyelesaikan sinkronisasi terlebih dahulu.
        await _cartRepository.mergeGuestCart(guestItems);

        // Hapus keranjang lokal hanya setelah RPC berhasil.
        await _localCartService.clear();
      }

      // Sinkronisasi berhasil. Kegagalan memuat ulang tampilan
      // tidak berarti transaksi penggabungan gagal.
      await loadBuyerCart();

      return true;
    } catch (error) {
      _errorMessage =
          'Keranjang Guest belum berhasil digabungkan. '
          'Data lokal tetap disimpan. $error';

      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}

extension _FirstOrNullExtension<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;

    return iterator.moveNext() ? iterator.current : null;
  }
}
