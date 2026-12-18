import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/product.dart';
import '../../../../shared/models/store.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../providers/marketplace_provider.dart';
import 'product_detail_screen.dart';

class StoreDetailScreen extends StatefulWidget {
  final String storeId;

  const StoreDetailScreen({super.key, required this.storeId});

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  late Future<Store?> _storeFuture;
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final provider = context.read<MarketplaceProvider>();

    _storeFuture = provider.getStoreById(widget.storeId);
    _productsFuture = provider.getProductsByStore(widget.storeId);
  }

  Future<void> _refresh() async {
    setState(_loadData);

    await Future.wait([_storeFuture, _productsFuture]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppAppBar(title: 'Detail Warung', showBackButton: true),
      body: FutureBuilder<Store?>(
        future: _storeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (snapshot.hasError) {
            return _buildError(
              'Detail warung gagal dimuat. '
              'Silakan coba kembali.',
            );
          }

          final store = snapshot.data;

          if (store == null) {
            return _buildNotFound();
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _buildStoreInformation(store),
                const SizedBox(height: 24),
                const Text(
                  'Produk Warung',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pilih produk untuk melihat informasi lengkap.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                _buildProducts(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStoreInformation(Store store) {
    return Card(
      color: AppColors.surface,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: AppColors.primary,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              store.storeName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            _StoreInfoRow(
              icon: Icons.location_on_outlined,
              text: store.address,
            ),
            const SizedBox(height: 10),
            _StoreInfoRow(
              icon: store.deliveryEnabled
                  ? Icons.delivery_dining
                  : Icons.shopping_bag_outlined,
              text: store.deliveryEnabled ? 'Pickup dan Delivery' : 'Pickup',
            ),
            if (store.description != null &&
                store.description!.trim().isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(color: AppColors.border),
              const SizedBox(height: 8),
              Text(
                store.description!,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProducts() {
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (snapshot.hasError) {
          return AppEmptyState(
            title: 'Produk gagal dimuat',
            message: 'Periksa koneksi atau coba muat ulang halaman.',
            icon: Icons.wifi_off_rounded,
            actionLabel: 'Coba Lagi',
            onAction: () {
              setState(() {
                _productsFuture = context
                    .read<MarketplaceProvider>()
                    .getProductsByStore(widget.storeId);
              });
            },
          );
        }

        final products = snapshot.data ?? [];

        if (products.isEmpty) {
          return const AppEmptyState(
            title: 'Belum ada produk',
            message: 'Warung ini belum memiliki produk yang ditampilkan.',
            icon: Icons.inventory_2_outlined,
          );
        }

        return Column(
          children: products
              .map((product) => _ProductCard(product: product))
              .toList(),
        );
      },
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: AppEmptyState(
          title: 'Terjadi Kesalahan',
          message: message,
          icon: Icons.wifi_off_rounded,
          actionLabel: 'Coba Lagi',
          onAction: () {
            setState(_loadData);
          },
        ),
      ),
    );
  }

  Widget _buildNotFound() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: AppEmptyState(
          title: 'Warung tidak ditemukan',
          message: 'Warung mungkin sudah tidak aktif atau tidak tersedia.',
          icon: Icons.store_mall_directory_outlined,
        ),
      ),
    );
  }
}

class _StoreInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _StoreInfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppColors.secondary),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final available = product.isAvailable;

    return Card(
      color: AppColors.surface,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(productId: product.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _ProductImage(imageUrl: product.imageUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatRupiah(product.sellingPrice),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      available
                          ? 'Stok: ${product.stock}'
                          : product.availabilityLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: available
                            ? AppColors.completed
                            : AppColors.cancelled,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String? imageUrl;

  const _ProductImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 84,
        height: 84,
        color: AppColors.background,
        child: imageUrl != null && imageUrl!.trim().isNotEmpty
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) {
                  return const Icon(
                    Icons.image_not_supported_outlined,
                    color: AppColors.textSecondary,
                    size: 30,
                  );
                },
              )
            : const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.secondary,
                size: 32,
              ),
      ),
    );
  }
}

String formatRupiah(double value) {
  final amount = value.round().toString();
  final formatted = amount.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return 'Rp$formatted';
}
