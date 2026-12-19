import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../orders/presentation/screens/checkout_screen.dart';
import '../../data/models/cart_item.dart';
import '../../providers/cart_provider.dart';

class CartScreen extends StatefulWidget {
  final bool isBuyer;
  final bool showAppBar;

  const CartScreen({
    super.key,
    required this.isBuyer,
    this.showAppBar = true,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<CartProvider>();

      if (widget.isBuyer) {
        provider.loadBuyerCart();
      } else {
        provider.loadGuestCart();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = Consumer<CartProvider>(
      builder: (context, provider, _) {
          if (provider.isLoading && provider.items.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (provider.errorMessage != null && provider.items.isEmpty) {
            return _buildError(provider);
          }

          if (provider.items.isEmpty) {
            return _buildEmpty();
          }

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => widget.isBuyer
                      ? provider.loadBuyerCart()
                      : provider.loadGuestCart(),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: provider.items.every(
                              (item) => item.isSelected,
                            ),
                            onChanged: (value) {
                              provider.toggleSelectAll(value ?? false);
                            },
                            activeColor: AppColors.primary,
                          ),
                          const Text('Pilih semua produk'),
                          const Spacer(),
                          Text(
                            '${provider.totalQuantity} produk',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...provider.groupedItems.entries.map((entry) {
                        final storeItems = entry.value;

                        return _buildStoreGroup(
                          context,
                          storeItems.first.storeName,
                          storeItems,
                          provider,
                        );
                      }),
                    ],
                  ),
                ),
              ),
              _buildBottomSummary(provider),
            ],
          );
        },
    );

    if (!widget.showAppBar) {
      return body;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Keranjang Saya'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
      ),
      body: body,
    );
  }

  Widget _buildStoreGroup(
    BuildContext context,
    String storeName,
    List<CartItem> items,
    CartProvider provider,
  ) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.storefront_outlined, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    storeName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...items.map((item) => _buildCartItem(context, item, provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(
    BuildContext context,
    CartItem item,
    CartProvider provider,
  ) {
    final product = item.product;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: item.isSelected,
            activeColor: AppColors.primary,
            onChanged: (value) {
              provider.toggleSelection(item.productId, value ?? false);
            },
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 72,
              height: 72,
              color: AppColors.background,
              child:
                  product?.imageUrl != null &&
                      product!.imageUrl!.trim().isNotEmpty
                  ? Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.image_not_supported_outlined,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : const Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.secondary,
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.productName ?? 'Produk tidak tersedia',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  product == null
                      ? 'Harga tidak tersedia'
                      : _formatRupiah(product.sellingPrice),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (!item.hasEnoughStock) ...[
                  const SizedBox(height: 5),
                  Text(
                    item.problemMessage,
                    style: const TextStyle(
                      color: AppColors.cancelled,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    _quantityButton(
                      icon: Icons.remove,
                      onPressed: item.quantity > 1
                          ? () => provider.updateQuantity(
                              item.productId,
                              item.quantity - 1,
                              isBuyer: widget.isBuyer,
                            )
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('${item.quantity}'),
                    ),
                    _quantityButton(
                      icon: Icons.add,
                      onPressed: () => provider.updateQuantity(
                        item.productId,
                        item.quantity + 1,
                        isBuyer: widget.isBuyer,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Hapus produk',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _confirmRemove(context, item, provider),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.cancelled,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: 30,
      height: 30,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    CartItem item,
    CartProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus produk?'),
          content: Text(
            'Hapus ${item.product?.productName ?? 'produk ini'} '
            'dari keranjang?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await provider.removeItem(item.productId, isBuyer: widget.isBuyer);
    }
  }

  Widget _buildBottomSummary(CartProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtotal item terpilih',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                Text(
                  _formatRupiah(provider.selectedTotal),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: !provider.hasSelectedItems
                    ? null
                    : () {
                        if (!widget.isBuyer) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Silakan masuk sebagai Buyer untuk '
                                'melanjutkan checkout.',
                              ),
                            ),
                          );
                          return;
                        }

                        if (!provider.canCheckout) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Periksa kembali produk terpilih. '
                                'Ada produk yang tidak tersedia atau '
                                'jumlahnya melebihi stok.',
                              ),
                            ),
                          );
                          return;
                        }

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        );
                      },
                child: const Text(
                  'Lanjut ke Checkout',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 72,
              color: AppColors.secondary,
            ),
            SizedBox(height: 16),
            Text(
              'Keranjang masih kosong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Tambahkan produk dari warung untuk mulai berbelanja.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(CartProvider provider) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_outlined,
              size: 56,
              color: AppColors.cancelled,
            ),
            const SizedBox(height: 12),
            Text(
              provider.errorMessage ?? 'Keranjang gagal dimuat.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => widget.isBuyer
                  ? provider.loadBuyerCart()
                  : provider.loadGuestCart(),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatRupiah(double value) {
    final amount = value.round().toString();
    final formatted = amount.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }
}