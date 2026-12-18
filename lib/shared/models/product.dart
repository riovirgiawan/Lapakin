class Product {
  final String id;
  final String storeId;
  final String productName;
  final String? description;
  final String? imageUrl;
  final double sellingPrice;
  final int stock;
  final int minimumStock;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Product({
    required this.id,
    required this.storeId,
    required this.productName,
    this.description,
    this.imageUrl,
    required this.sellingPrice,
    required this.stock,
    this.minimumStock = 0,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      storeId: json['store_id'] as String,
      productName: json['product_name'] as String,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      sellingPrice: (json['selling_price'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      minimumStock: (json['minimum_stock'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? false,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.tryParse(json['updated_at'] as String),
    );
  }

  bool get isAvailable => isActive && stock > 0;

  String get availabilityLabel {
    if (!isActive) return 'Tidak tersedia';
    if (stock <= 0) return 'Stok habis';
    return 'Tersedia';
  }
}
