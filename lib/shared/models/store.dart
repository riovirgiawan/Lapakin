class Store {
  final String id;
  final String ownerId;
  final String storeName;
  final String? description;
  final String address;
  final double? latitude;
  final double? longitude;
  final bool deliveryEnabled;
  final double? deliveryFeePerKm;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Store({
    required this.id,
    required this.ownerId,
    required this.storeName,
    this.description,
    required this.address,
    this.latitude,
    this.longitude,
    required this.deliveryEnabled,
    this.deliveryFeePerKm,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      storeName: json['store_name'] as String,
      description: json['description'] as String?,
      address: json['address'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      deliveryEnabled: json['delivery_enabled'] as bool? ?? false,
      deliveryFeePerKm: (json['delivery_fee_per_km'] as num?)?.toDouble(),
      isActive: json['is_active'] as bool? ?? false,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.tryParse(json['updated_at'] as String),
    );
  }
}
