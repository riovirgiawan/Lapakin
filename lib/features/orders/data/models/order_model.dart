import 'order_item_model.dart';

class OrderModel {
  final String id;
  final String checkoutGroupId;
  final String buyerId;
  final String storeId;
  final String storeName;
  final String fulfillmentMethod; // 'pickup' | 'delivery'
  final double? deliveryLatitude;
  final double? deliveryLongitude;
  final double distanceKm;
  final double deliveryFee;
  final double subtotal;
  final double totalAmount;
  final String paymentMethod; // 'Cash' | 'COD'
  final String paymentStatus; // 'Unpaid' | 'Paid'
  final String orderStatus; // 'pending' | 'processing' | 'ready_for_pickup' | 'in_delivery' | 'completed' | 'cancelled'
  final String? cancellationReason;
  final bool stockDeducted;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    required this.checkoutGroupId,
    required this.buyerId,
    required this.storeId,
    required this.storeName,
    required this.fulfillmentMethod,
    this.deliveryLatitude,
    this.deliveryLongitude,
    required this.distanceKm,
    required this.deliveryFee,
    required this.subtotal,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    this.cancellationReason,
    required this.stockDeducted,
    this.createdAt,
    this.updatedAt,
    this.items = const [],
  });

  bool get isDelivery => fulfillmentMethod.toLowerCase() == 'delivery';

  int get totalItemsCount =>
      items.fold(0, (sum, item) => sum + item.quantity);

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final storeMap = json['stores'] as Map<String, dynamic>?;

    return OrderModel(
      id: json['id'] as String? ?? '',
      checkoutGroupId: json['checkout_group_id'] as String? ?? '',
      buyerId: json['buyer_id'] as String? ?? '',
      storeId: json['store_id'] as String? ?? '',
      storeName: (json['store_name'] as String?) ??
          (storeMap?['store_name'] as String?) ??
          'Warung',
      fulfillmentMethod: json['fulfillment_method'] as String? ?? 'pickup',
      deliveryLatitude: (json['delivery_latitude'] as num?)?.toDouble(),
      deliveryLongitude: (json['delivery_longitude'] as num?)?.toDouble(),
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      paymentMethod: json['payment_method'] as String? ?? 'Cash',
      paymentStatus: json['payment_status'] as String? ?? 'Unpaid',
      orderStatus: json['order_status'] as String? ?? 'Pending',
      cancellationReason: json['cancellation_reason'] as String?,
      stockDeducted: json['stock_deducted'] as bool? ?? false,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.tryParse(json['updated_at'] as String),
      items: _parseOrderItems(json['order_items']),
    );
  }

  static List<OrderItemModel> _parseOrderItems(dynamic raw) {
    if (raw is! List) return const [];
    final result = <OrderItemModel>[];
    for (final entry in raw) {
      if (entry is Map<String, dynamic>) {
        result.add(OrderItemModel.fromJson(entry));
      } else if (entry is Map) {
        result.add(OrderItemModel.fromJson(Map<String, dynamic>.from(entry)));
      }
    }
    return result;
  }
}