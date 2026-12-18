
class Product {
  const Product({
    this.id,
    this.storeId,
    required this.productName,
    this.description,
    this.category,
    this.imageUrl,
    required this.costPrice,
    required this.sellingPrice,
    this.stock = 0,
    this.minStock = 0,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final String? storeId;
  final String productName;
  final String? description;
  final String? category;
  final String? imageUrl;
  final double costPrice;
  final double sellingPrice;
  final int stock;
  final int minStock;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String?,
      storeId: map['store_id'] as String?,
      productName: map['product_name'] as String,
      description: map['description'] as String?,
      category: map['category'] as String?,
      imageUrl: map['image_url'] as String?,
      costPrice: _toDouble(map['cost_price']),
      sellingPrice: _toDouble(map['selling_price']),
      stock: _toInt(map['stock']),
      minStock: _toInt(map['min_stock']),
      isActive: map['is_active'] as bool? ?? true,
      createdAt: _toDateTime(map['created_at']),
      updatedAt: _toDateTime(map['updated_at']),
    );
  }

  Map<String, dynamic> toInsertMap({
    required String storeId,
  }) {
    return {
      'store_id': storeId,
      'product_name': productName,
      'description': description,
      'category': category,
      'image_url': imageUrl,
      'cost_price': costPrice,
      'selling_price': sellingPrice,
      'min_stock': minStock,
      'is_active': isActive,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'product_name': productName,
      'description': description,
      'category': category,
      'image_url': imageUrl,
      'cost_price': costPrice,
      'selling_price': sellingPrice,
      'min_stock': minStock,
      'is_active': isActive,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();

    return double.tryParse(value.toString()) ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();

    return int.tryParse(value.toString()) ?? 0;
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;

    return DateTime.tryParse(value.toString());
  }
}
