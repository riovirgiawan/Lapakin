
class Store {
  const Store({
    this.id,
    this.ownerId,
    required this.storeName,
    required this.address,
    this.description,
    this.imageUrl,
    this.latitude,
    this.longitude,
    this.deliveryEnabled = false,
    this.baseDeliveryFee = 0,
    this.deliveryFeePerKm = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final String? ownerId;
  final String storeName;
  final String address;
  final String? description;
  final String? imageUrl;
  final double? latitude;
  final double? longitude;
  final bool deliveryEnabled;
  final double? baseDeliveryFee;
  final double? deliveryFeePerKm;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Store.fromMap(Map<String, dynamic> map) {
    return Store(
      id: map['id'] as String?,
      ownerId: map['owner_id'] as String?,
      storeName: map['store_name'] as String,
      address: map['address'] as String,
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String?,
      latitude: _toDouble(map['latitude']),
      longitude: _toDouble(map['longitude']),
      deliveryEnabled: map['delivery_enabled'] as bool? ?? false,
      baseDeliveryFee: _toDouble(map['base_delivery_fee']) ?? 0,
      deliveryFeePerKm: _toDouble(map['delivery_fee_per_km']) ?? 0,
      createdAt: _toDateTime(map['created_at']),
      updatedAt: _toDateTime(map['updated_at']),
    );
  }

  Map<String, dynamic> toInsertMap({
    required String ownerId,
  }) {
    return {
      'owner_id': ownerId,
      'store_name': storeName,
      'description': description,
      'image_url': imageUrl,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'delivery_enabled': deliveryEnabled,
      'base_delivery_fee': baseDeliveryFee ?? 0,
      'delivery_fee_per_km': deliveryFeePerKm ?? 0,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'store_name': storeName,
      'description': description,
      'image_url': imageUrl,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'delivery_enabled': deliveryEnabled,
      'base_delivery_fee': baseDeliveryFee ?? 0,
      'delivery_fee_per_km': deliveryFeePerKm ?? 0,
    };
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;

    return DateTime.tryParse(value.toString());
  }
}
