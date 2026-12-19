class OrderItemModel {
  final String id;
  final String orderId;
  final String productId;
  final String productNameSnapshot;
  final int quantity;
  final double sellingPriceSnapshot;
  final double costPriceSnapshot;
  final double subtotal;

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productNameSnapshot,
    required this.quantity,
    required this.sellingPriceSnapshot,
    required this.costPriceSnapshot,
    required this.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final qty = (json['quantity'] as num?)?.toInt() ?? 0;
    final selling = (json['selling_price_snapshot'] as num?)?.toDouble() ?? 0;
    final cost = (json['cost_price_snapshot'] as num?)?.toDouble() ?? 0;
    final rawSubtotal = (json['subtotal'] as num?)?.toDouble();

    return OrderItemModel(
      id: json['id'] as String? ?? '',
      orderId: json['order_id'] as String? ?? '',
      productId: json['product_id'] as String? ?? '',
      productNameSnapshot: json['product_name_snapshot'] as String? ?? '',
      quantity: qty,
      sellingPriceSnapshot: selling,
      costPriceSnapshot: cost,
      subtotal: rawSubtotal ?? (selling * qty),
    );
  }
}