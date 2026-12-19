
import 'package:flutter/foundation.dart';

import '../../orders/data/models/order_model.dart';
import '../data/seller_order_repository.dart';

class SellerOrderProvider extends ChangeNotifier {
  SellerOrderProvider(this._repository);

  final SellerOrderRepository _repository;

  List<OrderModel> _orders = [];
  OrderModel? _selectedOrder;

  bool _isLoading = false;
  bool _isLoadingDetail = false;
  bool _isProcessingAction = false;

  String? _errorMessage;

  List<OrderModel> get orders => List.unmodifiable(_orders);

  OrderModel? get selectedOrder => _selectedOrder;

  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isProcessingAction => _isProcessingAction;

  String? get errorMessage => _errorMessage;

  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await _repository.getSellerOrders();
    } catch (error) {
      _errorMessage = 'Pesanan gagal dimuat: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshOrders() async {
    await loadOrders();
  }

  Future<void> loadOrderDetail(String orderId) async {
    _isLoadingDetail = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedOrder = await _repository.getSellerOrderById(
        orderId: orderId,
      );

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

  Future<bool> acceptOrder(String orderId) {
    return _performAction(
      () => _repository.acceptOrder(orderId: orderId),
      orderId,
    );
  }

  Future<bool> cancelOrder({
    required String orderId,
    required String reason,
  }) {
    return _performAction(
      () => _repository.cancelOrder(
        orderId: orderId,
        reason: reason,
      ),
      orderId,
    );
  }

  Future<bool> updateOrderStatus({
    required String orderId,
    required String targetStatus,
  }) {
    return _performAction(
      () => _repository.updateOrderStatus(
        orderId: orderId,
        targetStatus: targetStatus,
      ),
      orderId,
    );
  }

  Future<bool> confirmPayment(String orderId) {
    return _performAction(
      () => _repository.confirmPayment(orderId: orderId),
      orderId,
    );
  }

  Future<bool> completeOrder(String orderId) {
    return _performAction(
      () => _repository.completeOrder(orderId: orderId),
      orderId,
    );
  }

  Future<bool> _performAction(
    Future<void> Function() action,
    String orderId,
  ) async {
    if (_isProcessingAction) return false;

    _isProcessingAction = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();

      await loadOrders();
      await loadOrderDetail(orderId);

      return true;
    } catch (error) {
      _errorMessage = 'Aksi pesanan gagal: $error';
      return false;
    } finally {
      _isProcessingAction = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSelectedOrder() {
    _selectedOrder = null;
    notifyListeners();
  }
}
