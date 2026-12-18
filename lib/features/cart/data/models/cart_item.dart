import '../../../../shared/models/product.dart';

class CartItem {
  final String productId;
  final int quantity;
  final Product? product;
  final String storeName;
  final bool isSelected;

  const CartItem({
    required this.productId,
    required this.quantity,
    this.product,
    this.storeName = 'Warung',
    this.isSelected = true,
  });

  CartItem copyWith({
    int? quantity,
    Product? product,
    String? storeName,
    bool? isSelected,
  }) {
    return CartItem(
      productId: productId,
      quantity: quantity ?? this.quantity,
      product: product ?? this.product,
      storeName: storeName ?? this.storeName,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  bool get isAvailable => product?.isAvailable ?? false;

  bool get hasEnoughStock {
    if (product == null) return false;
    return product!.isAvailable && quantity <= product!.stock;
  }

  String get problemMessage {
    if (product == null) return 'Informasi produk tidak tersedia.';
    if (!product!.isActive) return 'Produk sudah tidak aktif.';
    if (product!.stock <= 0) return 'Stok produk habis.';
    if (quantity > product!.stock) {
      return 'Jumlah melebihi stok yang tersedia (${product!.stock}).';
    }
    return '';
  }
}
