
class Product {
  const Product({
    this.id = '',
    this.storeId = '',
    required this.productName,
    this.description,
    this.category,
    this.imageUrl,
    this.costPrice = 0,
    required this.sellingPrice,
    this.stock = 0,
    int minimumStock = 0,
    int? minStock,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  }) : minimumStock = minStock ?? minimumStock;

  final String id;
  final String storeId;
  final String productName;
  final String? description;
  final String? category;
  final String? imageUrl;
  final double costPrice;
  final double sellingPrice;
  final int stock;
  final int minimumStock;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Kompatibilitas dengan kode Member 3.
  int get minStock => minimumStock;

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id']?.toString() ?? '',
      storeId: map['store_id']?.toString() ?? '',
      productName: map['product_name']?.toString() ?? '',
      description: map['description'] as String?,
      category: map['category'] as String?,
      imageUrl: map['image_url'] as String?,
      costPrice: _toDouble(map['cost_price']),
      sellingPrice: _toDouble(map['selling_price']),
      stock: _toInt(map['stock']),
      minimumStock: _toInt(
        map['minimum_stock'] ?? map['min_stock'],
      ),
      isActive: map['is_active'] as bool? ?? true,
      createdAt: _toDateTime(map['created_at']),
      updatedAt: _toDateTime(map['updated_at']),
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product.fromMap(json);
  }

  bool get isAvailable => isActive && stock > 0;

  String get availabilityLabel {
    if (!isActive) return 'Tidak tersedia';
    if (stock <= 0) return 'Stok habis';
    return 'Tersedia';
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
      'stock': stock,
      'minimum_stock': minimumStock,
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
      'stock': stock,
      'minimum_stock': minimumStock,
      'is_active': isActive,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
