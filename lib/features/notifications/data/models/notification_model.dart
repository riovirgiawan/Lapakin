class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.userId,
    this.orderId,
    this.productId,
    this.productName,
    required this.title,
    required this.message,
    required this.eventKey,
    required this.isRead,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String? orderId;
  final String? productId;
  final String? productName;
  final String title;
  final String message;
  final String eventKey;
  final bool isRead;
  final DateTime? createdAt;

  NotificationModel copyWith({
    bool? isRead,
  }) {
    return NotificationModel(
      id: id,
      userId: userId,
      orderId: orderId,
      productId: productId,
      productName: productName,
      title: title,
      message: message,
      eventKey: eventKey,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      orderId: json['order_id'] as String?,
      productId: json['product_id'] as String?,
      productName: json['product_name'] as String?,
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      eventKey: json['event_key'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'] as String),
    );
  }
}
