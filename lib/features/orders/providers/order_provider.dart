
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/models/store.dart';
import '../../cart/data/models/cart_item.dart';
import '../../cart/providers/cart_provider.dart';
import '../data/models/order_model.dart';
import '../data/order_repository.dart';

class StoreCheckoutDraft {
  final String storeId;
  final String storeName;
  final Store? store;
  final List<CartItem> items;
  final String fulfillmentMethod; // 'pickup' | 'delivery'
  final double? deliveryLatitude;
  final double? deliveryLongitude;
  final double distanceKm;
  final double deliveryFee;
  final String paymentMethod; // 'Cash' | 'COD'

  const StoreCheckoutDraft({
    required this.storeId,
    required this.storeName,
    this.store,
    required this.items,
    this.fulfillmentMethod = 'pickup',
    this.deliveryLatitude,
    this.deliveryLongitude,
    this.distanceKm = 0,
    this.deliveryFee = 0,
    this.paymentMethod = 'Cash',
  });

  bool get isDelivery => fulfillmentMethod == 'delivery';

  bool get hasDeliveryLocation =>
      deliveryLatitude != null && deliveryLongitude != null;

  double get subtotal {
    return items.fold(0, (sum, item) {
      final price = item.product?.sellingPrice ?? 0;
      return sum + (price * item.quantity);
    });
  }

  double get totalAmount => subtotal + deliveryFee;

  StoreCheckoutDraft copyWith({
    String? storeName,
    Store? store,
    List<CartItem>? items,
    String? fulfillmentMethod,
    double? deliveryLatitude,
    double? deliveryLongitude,
    bool clearDeliveryLocation = false,
    double? distanceKm,
    double? deliveryFee,
    String? paymentMethod,
  }) {
    return StoreCheckoutDraft(
      storeId: storeId,
      storeName: storeName ?? this.storeName,
      store: store ?? this.store,
      items: items ?? this.items,
      fulfillmentMethod: fulfillmentMethod ?? this.fulfillmentMethod,
      deliveryLatitude: clearDeliveryLocation
          ? null
          : (deliveryLatitude ?? this.deliveryLatitude),
      deliveryLongitude: clearDeliveryLocation
          ? null
          : (deliveryLongitude ?? this.deliveryLongitude),
      distanceKm: distanceKm ?? this.distanceKm,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

class OrderProvider extends ChangeNotifier {
  OrderProvider(this._orderRepository);

  final OrderRepository _orderRepository;

  final Map<String, StoreCheckoutDraft> _drafts = {};
  List<OrderModel> _buyerOrders = [];
  OrderModel? _selectedOrder;
  List<OrderModel> _lastCheckoutOrders = [];

  bool _isSubmitting = false;
  bool _isLoadingOrders = false;
  bool _isLoadingDetail = false;
  String? _errorMessage;

  Map<String, StoreCheckoutDraft> get drafts =>
      Map.unmodifiable(_drafts);

  List<OrderModel> get buyerOrders =>
      List.unmodifiable(_buyerOrders);

  OrderModel? get selectedOrder => _selectedOrder;

  List<OrderModel> get lastCheckoutOrders =>
      List.unmodifiable(_lastCheckoutOrders);

  bool get isSubmitting => _isSubmitting;
  bool get isLoadingOrders => _isLoadingOrders;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get errorMessage => _errorMessage;

  double get totalSubtotal =>
      _drafts.values.fold(0, (sum, d) => sum + d.subtotal);

  double get totalDeliveryFee =>
      _drafts.values.fold(0, (sum, d) => sum + d.deliveryFee);

  double get grandTotal =>
      _drafts.values.fold(0, (sum, d) => sum + d.totalAmount);

  /// Menyiapkan draft checkout multi-warung
  /// dari item yang dicentang di CartProvider.
  void prepareDraftsFromCart({
    required List<CartItem> cartItems,
    required List<Store> stores,
  }) {
    final selectedItems =
        cartItems.where((item) => item.isSelected).toList();

    final grouped = <String, List<CartItem>>{};

    for (final item in selectedItems) {
      final storeId = item.product?.storeId ?? 'unknown';
      grouped.putIfAbsent(storeId, () => []).add(item);
    }

    final nextDrafts = <String, StoreCheckoutDraft>{};

    grouped.forEach((storeId, items) {
      Store? store;

      for (final s in stores) {
        if (s.id == storeId) {
          store = s;
          break;
        }
      }

      final previous = _drafts[storeId];

      final storeName =
          store?.storeName ?? items.first.storeName;

      final canKeepDelivery =
          previous?.isDelivery == true &&
          (store?.deliveryEnabled ?? false);

      final method = canKeepDelivery ? 'delivery' : 'pickup';
      final payment = method == 'delivery' ? 'COD' : 'Cash';

      var draft = StoreCheckoutDraft(
        storeId: storeId,
        storeName: storeName,
        store: store,
        items: items,
        fulfillmentMethod: method,
        deliveryLatitude:
            canKeepDelivery ? previous?.deliveryLatitude : null,
        deliveryLongitude:
            canKeepDelivery ? previous?.deliveryLongitude : null,
        paymentMethod: payment,
      );

      if (draft.isDelivery && draft.hasDeliveryLocation) {
        draft = _recalculateShipping(draft);
      }

      nextDrafts[storeId] = draft;
    });

    _drafts
      ..clear()
      ..addAll(nextDrafts);

    _errorMessage = null;
    notifyListeners();
  }

  void setFulfillmentMethod(String storeId, String method) {
    final current = _drafts[storeId];

    if (current == null) return;

    if (method == 'delivery' &&
        !(current.store?.deliveryEnabled ?? false)) {
      _errorMessage =
          'Warung ${current.storeName} tidak mengaktifkan Delivery.';
      notifyListeners();
      return;
    }

    _errorMessage = null;

    var updated = current.copyWith(
      fulfillmentMethod: method,
      paymentMethod: method == 'delivery' ? 'COD' : 'Cash',
      clearDeliveryLocation: method == 'pickup',
      distanceKm: method == 'pickup' ? 0 : current.distanceKm,
      deliveryFee: method == 'pickup' ? 0 : current.deliveryFee,
    );

    if (method == 'delivery' && updated.hasDeliveryLocation) {
      updated = _recalculateShipping(updated);
    }

    _drafts[storeId] = updated;
    notifyListeners();
  }

  void setDeliveryLocation({
    required String storeId,
    required double latitude,
    required double longitude,
  }) {
    final current = _drafts[storeId];

    if (current == null) return;

    var updated = current.copyWith(
      fulfillmentMethod: 'delivery',
      paymentMethod: 'COD',
      deliveryLatitude: latitude,
      deliveryLongitude: longitude,
    );

    updated = _recalculateShipping(updated);

    _drafts[storeId] = updated;
    _errorMessage = null;
    notifyListeners();
  }

  StoreCheckoutDraft _recalculateShipping(
    StoreCheckoutDraft draft,
  ) {
    final store = draft.store;
    final lat = draft.deliveryLatitude;
    final lng = draft.deliveryLongitude;

    if (store == null ||
        store.latitude == null ||
        store.longitude == null ||
        lat == null ||
        lng == null) {
      return draft.copyWith(
        distanceKm: 0,
        deliveryFee: 0,
      );
    }

    final distanceKm = _haversineKm(
      store.latitude!,
      store.longitude!,
      lat,
      lng,
    );

    final baseFee = store.baseDeliveryFee ?? 0;
    final ratePerKm = store.deliveryFeePerKm ?? 0;

    final fee = (baseFee + (distanceKm * ratePerKm)).roundToDouble();

    return draft.copyWith(
      distanceKm: double.parse(distanceKm.toStringAsFixed(2)),
      deliveryFee: fee,
    );
  }

  double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;

    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.atan2(
      math.sqrt(a),
      math.sqrt(1 - a),
    );

    return earthRadiusKm * c;
  }

  double _degToRad(double deg) =>
      deg * (math.pi / 180.0);

  String? validateCheckout() {
    if (_drafts.isEmpty) {
      return 'Tidak ada produk terpilih untuk di-checkout.';
    }

    for (final draft in _drafts.values) {
      if (draft.items.isEmpty) {
        return 'Pesanan untuk ${draft.storeName} kosong.';
      }

      for (final item in draft.items) {
        if (!item.hasEnoughStock) {
          final reason = item.problemMessage.isEmpty
              ? 'Stok tidak mencukupi.'
              : item.problemMessage;

          return '${item.product?.productName ?? item.productId}: $reason';
        }
      }

      if (draft.isDelivery) {
        if (!(draft.store?.deliveryEnabled ?? false)) {
          return 'Warung ${draft.storeName} tidak mendukung Delivery.';
        }

        if (!draft.hasDeliveryLocation) {
          return 'Pilih lokasi pengantaran untuk ${draft.storeName}.';
        }
      }
    }

    return null;
  }

  Future<bool> submitCheckout({
    required bool isBuyer,
    required CartProvider cartProvider,
  }) async {
    _errorMessage = null;

    if (!isBuyer) {
      _errorMessage =
          'Silakan login sebagai Buyer untuk melakukan checkout.';
      notifyListeners();
      return false;
    }

    final validationError = validateCheckout();

    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      // Generate unique checkout group ID using UUID v4.
      final checkoutGroupId = Uuid().v4();

      final payloads = _drafts.values.map((draft) {
        return CheckoutStorePayload(
          storeId: draft.storeId,
          fulfillmentMethod: draft.fulfillmentMethod,
          deliveryLatitude:
              draft.isDelivery ? draft.deliveryLatitude : null,
          deliveryLongitude:
              draft.isDelivery ? draft.deliveryLongitude : null,
          distanceKm: draft.isDelivery ? draft.distanceKm : 0,
          deliveryFee: draft.isDelivery ? draft.deliveryFee : 0,
          paymentMethod: draft.paymentMethod,
          items: draft.items
              .map(
                (item) => CheckoutItemPayload(
                  productId: item.productId,
                  quantity: item.quantity,
                ),
              )
              .toList(),
        );
      }).toList();

      final createdOrders =
          await _orderRepository.createMultiStoreCheckout(
        checkoutGroupId: checkoutGroupId,
        storeOrders: payloads,
      );

      _lastCheckoutOrders = createdOrders;

      // Hapus hanya item yang berhasil di-checkout;
      // item lain tetap di keranjang.
      final checkedOutProductIds = _drafts.values
          .expand((d) => d.items)
          .map((e) => e.productId)
          .toList();

      for (final productId in checkedOutProductIds) {
        await cartProvider.removeItem(
          productId,
          isBuyer: true,
        );
      }

      _drafts.clear();
      return true;
    } catch (error) {
      _errorMessage = 'Checkout gagal: $error';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> loadBuyerOrders(String buyerId) async {
    _isLoadingOrders = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _buyerOrders =
          await _orderRepository.getBuyerOrders(buyerId: buyerId);
    } catch (error) {
      _errorMessage = 'Riwayat pesanan gagal dimuat: $error';
    } finally {
      _isLoadingOrders = false;
      notifyListeners();
    }
  }

  Future<void> loadOrderDetail(String orderId) async {
    _isLoadingDetail = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedOrder =
          await _orderRepository.getOrderById(orderId: orderId);

      if (_selectedOrder == null) {
        _errorMessage = 'Pesanan tidak ditemukan.';
      }
    } catch (error) {
      _errorMessage = 'Detail pesanan gagal dimuat: $error';
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
