
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/models/product.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../providers/product_provider.dart';
import 'product_form_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  bool _isInitialLoading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProducts();
    });
  }

  Future<void> _loadProducts() async {
    if (!mounted) return;

    setState(() {
      _isInitialLoading = true;
      _loadFailed = false;
    });

    final provider = context.read<ProductProvider>();
    final success = await provider.loadMyProducts();

    if (!mounted) return;

    setState(() {
      _isInitialLoading = false;
      _loadFailed = !success;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 7),
      ),
    );
  }

  Future<void> _openProductForm({Product? product}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(product: product),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadProducts();

      if (!mounted) return;

      final provider = context.read<ProductProvider>();
      final warning = provider.warningMessage;

      if (warning != null && warning.trim().isNotEmpty) {
        _showMessage(warning);
        provider.clearWarning();
      }
    }
  }

  Future<void> _deleteProduct(Product product) async {
    if (product.id == null || product.id!.isEmpty) {
      _showMessage('ID produk tidak ditemukan.');
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Produk'),
          content: Text(
            'Apakah kamu yakin ingin menghapus ${product.productName}?',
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

    if (shouldDelete != true || !mounted) return;

    final provider = context.read<ProductProvider>();
    final success = await provider.deleteMyProduct(product.id!);

    if (!mounted) return;

    _showMessage(
      success
          ? 'Produk berhasil dihapus.'
          : provider.errorMessage ?? 'Gagal menghapus produk.',
    );
  }

  String _formatPrice(double value) {
    return 'Rp ${value.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppAppBar(
        title: 'Daftar Produk',
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            onPressed: provider.isLoading ? null : _loadProducts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: provider.isLoading
            ? null
            : () => _openProductForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
    );
  }

  Widget _buildBody(ProductProvider provider) {
    if (_isInitialLoading) {
      return const AppLoading(
        message: 'Memuat daftar produk...',
      );
    }

    if (_loadFailed) {
      return AppEmptyState(
        title: 'Gagal Memuat Produk',
        message:
            provider.errorMessage ?? 'Terjadi kesalahan saat mengambil produk.',
        icon: Icons.error_outline,
        actionLabel: 'Coba Lagi',
        onAction: _loadProducts,
      );
    }

    if (provider.products.isEmpty) {
      return AppEmptyState(
        title: 'Belum Ada Produk',
        message: 'Tambahkan produk pertama untuk warung kamu.',
        icon: Icons.inventory_2_outlined,
        actionLabel: 'Tambah Produk',
        onAction: () => _openProductForm(),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: provider.products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = provider.products[index];

        return _buildProductCard(product, provider);
      },
    );
  }

  Widget _buildProductCard(
    Product product,
    ProductProvider provider,
  ) {
    final isLowStock = product.stock <= product.minStock;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: _buildProductImage(product.imageUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.productName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: product.isActive
                            ? Colors.green.withValues(alpha: 0.10)
                            : Colors.grey.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        product.isActive ? 'Aktif' : 'Nonaktif',
                        style: TextStyle(
                          color: product.isActive
                              ? Colors.green.shade800
                              : Colors.grey.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (product.category != null &&
                        product.category!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(product.category!),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      'Harga jual: ${_formatPrice(product.sellingPrice)}',
                    ),
                    Text(
                      'Harga modal: ${_formatPrice(product.costPrice)}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text('Stok: ${product.stock}'),
              ),
              Expanded(
                child: Text('Minimum: ${product.minStock}'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                isLowStock
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline,
                color: isLowStock
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isLowStock
                      ? 'Stok mencapai batas minimum'
                      : 'Stok tersedia',
                  style: TextStyle(
                    color: isLowStock
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: provider.isLoading
                      ? null
                      : () => _openProductForm(product: product),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: provider.isLoading
                      ? null
                      : () => _deleteProduct(product),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(String? imageUrl) {
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder();
        },
      );
    }

    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: Icon(
          Icons.inventory_2_outlined,
          size: 40,
        ),
      ),
    );
  }
}
