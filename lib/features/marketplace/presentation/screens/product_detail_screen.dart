import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/product.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_empty_state.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../../profile/providers/profile_provider.dart';
import '../../../cart/providers/cart_provider.dart';
import '../../../cart/presentation/screens/cart_screen.dart';

import '../../providers/marketplace_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product?> _productFuture;

  bool _isAddingToCart = false;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  void _loadProduct() {
    _productFuture = context.read<MarketplaceProvider>().getProductById(
      widget.productId,
    );
  }

  Future<void> _addToCart(Product product) async {
    if (_isAddingToCart) return;

    final authProvider = context.read<AuthProvider>();
    final profileProvider = context.read<ProfileProvider>();

    final authUser = authProvider.currentUser;
    final role = profileProvider.profile?['role'] as String?;

    // Seller tidak boleh menggunakan keranjang Buyer.
    if (role == 'seller') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akun Seller tidak dapat menggunakan keranjang Buyer.'),
        ),
      );
      return;
    }

    // Pengguna yang sudah login harus memiliki profil Buyer.
    // Jangan menganggap akun yang profilnya belum tersedia sebagai Guest.
    final isBuyer = authUser != null && role == 'buyer';

    if (authUser != null && !isBuyer) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil akun belum valid. Silakan masuk kembali.'),
        ),
      );
      return;
    }

    if (!product.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk sedang tidak tersedia.')),
      );
      return;
    }

    setState(() {
      _isAddingToCart = true;
    });

    try {
      final cartProvider = context.read<CartProvider>();

      final success = await cartProvider.addProduct(product, isBuyer: isBuyer);

      if (!mounted) return;

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              cartProvider.errorMessage ??
                  'Produk gagal ditambahkan ke keranjang.',
            ),
          ),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil ditambahkan ke keranjang.'),
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CartScreen(isBuyer: isBuyer)),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan saat menambahkan produk: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isAddingToCart = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppAppBar(title: 'Detail Produk', showBackButton: true),
      body: FutureBuilder<Product?>(
        future: _productFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (snapshot.hasError) {
            return _buildError();
          }

          final product = snapshot.data;

          if (product == null) {
            return _buildNotFound();
          }

          return _buildProductDetail(product);
        },
      ),
    );
  }

  Widget _buildProductDetail(Product product) {
    final available = product.isAvailable;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        setState(_loadProduct);
        await _productFuture;
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 240,
              width: double.infinity,
              color: AppColors.surface,
              child:
                  product.imageUrl != null &&
                      product.imageUrl!.trim().isNotEmpty
                  ? Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) {
                        return _imagePlaceholder();
                      },
                    )
                  : _imagePlaceholder(),
            ),
          ),

          const SizedBox(height: 20),

          Card(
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
                  Text(
                    product.productName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    formatRupiah(product.sellingPrice),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  _AvailabilityBadge(
                    label: product.availabilityLabel,
                    available: available,
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.secondary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Stok: ${product.stock}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const Divider(color: AppColors.border),

                  const SizedBox(height: 12),

                  const Text(
                    'Deskripsi Produk',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    product.description != null &&
                            product.description!.trim().isNotEmpty
                        ? product.description!
                        : 'Belum ada deskripsi produk.',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          if (!available)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cancelled.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.cancelled.withValues(alpha: 0.3),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: AppColors.cancelled),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Produk ini sedang tidak tersedia untuk dipesan.',
                      style: TextStyle(
                        color: AppColors.cancelled,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (available) ...[
            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary.withValues(
                    alpha: 0.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isAddingToCart ? null : () => _addToCart(product),
                icon: _isAddingToCart
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.add_shopping_cart),
                label: Text(
                  _isAddingToCart ? 'Menambahkan...' : 'Tambah ke Keranjang',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return const Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.secondary,
        size: 64,
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: AppEmptyState(
          title: 'Produk gagal dimuat',
          message: 'Periksa koneksi internet dan coba kembali.',
          icon: Icons.wifi_off_rounded,
          actionLabel: 'Coba Lagi',
          onAction: () {
            setState(_loadProduct);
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
          title: 'Produk tidak ditemukan',
          message: 'Produk mungkin sudah dihapus atau tidak tersedia.',
          icon: Icons.inventory_2_outlined,
        ),
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  final String label;
  final bool available;

  const _AvailabilityBadge({required this.label, required this.available});

  @override
  Widget build(BuildContext context) {
    final color = available ? AppColors.completed : AppColors.cancelled;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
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
