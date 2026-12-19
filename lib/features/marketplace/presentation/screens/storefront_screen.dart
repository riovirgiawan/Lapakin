import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/product.dart';
import '../../../../shared/models/store.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../providers/marketplace_provider.dart';
import 'product_detail_screen.dart';
import 'store_detail_screen.dart';

class StorefrontScreen extends StatefulWidget {
  const StorefrontScreen({
    super.key,
    this.showAppBar = true,
    this.headerWidget,
  });

  final bool showAppBar;
  final Widget? headerWidget;

  @override
  State<StorefrontScreen> createState() => _StorefrontScreenState();
}

class _StorefrontScreenState extends State<StorefrontScreen> {
  late Future<List<Product>> _catalogFuture;

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _availabilityFilter = 'Semua';
  String _sortOption = 'Nama produk';

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  void _loadCatalog() {
    _catalogFuture = context.read<MarketplaceProvider>().getCatalogProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(_loadCatalog);

    await Future.wait([
      context.read<MarketplaceProvider>().loadStores(),
      _catalogFuture,
    ]);
  }

  List<Product> _filterProducts(List<Product> products) {
    final query = _searchQuery.trim().toLowerCase();

    final filtered = products.where((product) {
      // Pencarian hanya berdasarkan nama produk.
      final matchesSearch = product.productName.toLowerCase().contains(query);

      bool matchesAvailability;

      switch (_availabilityFilter) {
        case 'Tersedia':
          matchesAvailability = product.isAvailable;
          break;
        case 'Stok habis':
          matchesAvailability = product.isActive && product.stock <= 0;
          break;
        case 'Tidak tersedia':
          matchesAvailability = !product.isActive;
          break;
        default:
          matchesAvailability = true;
      }

      return matchesSearch && matchesAvailability;
    }).toList();

    switch (_sortOption) {
      case 'Harga termurah':
        filtered.sort((a, b) => a.sellingPrice.compareTo(b.sellingPrice));
        break;
      case 'Harga termahal':
        filtered.sort((a, b) => b.sellingPrice.compareTo(a.sellingPrice));
        break;
      default:
        filtered.sort(
          (a, b) => a.productName.toLowerCase().compareTo(
            b.productName.toLowerCase(),
          ),
        );
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MarketplaceProvider>();

    final content = RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.headerWidget != null) ...[
            widget.headerWidget!,
            const SizedBox(height: 16),
          ],
          _buildIntroduction(),
          const SizedBox(height: 22),
          _buildProductSection(provider),
          const SizedBox(height: 28),
          _buildStoreSection(provider),
        ],
      ),
    );

    if (!widget.showAppBar) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppAppBar(title: 'Jelajahi Warung'),
      body: content,
    );
  }

  Widget _buildIntroduction() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Temukan Kebutuhanmu',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Cari produk dan jelajahi warung di sekitarmu.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildProductSection(MarketplaceProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jelajahi Produk',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        _buildSearchField(),
        const SizedBox(height: 14),
        _buildAvailabilityFilters(),
        const SizedBox(height: 14),
        _buildSortDropdown(),
        const SizedBox(height: 16),
        FutureBuilder<List<Product>>(
          future: _catalogFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              );
            }

            if (snapshot.hasError) {
              return AppEmptyState(
                title: 'Produk gagal dimuat',
                message: 'Periksa koneksi internet dan coba kembali.',
                icon: Icons.wifi_off_rounded,
                actionLabel: 'Coba Lagi',
                onAction: () {
                  setState(_loadCatalog);
                },
              );
            }

            final allProducts = snapshot.data ?? [];
            final products = _filterProducts(allProducts);

            if (allProducts.isEmpty) {
              return const AppEmptyState(
                title: 'Belum ada produk',
                message: 'Belum ada produk dari warung aktif yang tersedia.',
                icon: Icons.inventory_2_outlined,
              );
            }

            if (products.isEmpty) {
              return AppEmptyState(
                title: 'Produk tidak ditemukan',
                message: _searchQuery.trim().isNotEmpty
                    ? 'Tidak ada produk yang cocok dengan '
                          'pencarian "$_searchQuery".'
                    : 'Tidak ada produk yang sesuai dengan '
                          'filter ketersediaan.',
                icon: Icons.search_off_rounded,
                actionLabel: 'Reset Pencarian dan Filter',
                onAction: _resetFilters,
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${products.length} produk ditemukan',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                ...products.map((product) => _ProductCard(product: product)),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Cari nama produk...',
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close_rounded),
              )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildAvailabilityFilters() {
    const filters = ['Semua', 'Tersedia', 'Stok habis', 'Tidak tersedia'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ketersediaan',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters.map((filter) {
              final selected = _availabilityFilter == filter;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _availabilityFilter = filter;
                    });
                  },
                  selectedColor: AppColors.primary.withValues(alpha: 0.14),
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  showCheckmark: false,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSortDropdown() {
    return Row(
      children: [
        const Icon(Icons.sort_rounded, color: AppColors.secondary, size: 20),
        const SizedBox(width: 8),
        const Text(
          'Urutkan:',
          style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _sortOption,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primary,
                ),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Nama produk',
                    child: Text('Nama produk'),
                  ),
                  DropdownMenuItem(
                    value: 'Harga termurah',
                    child: Text('Harga termurah'),
                  ),
                  DropdownMenuItem(
                    value: 'Harga termahal',
                    child: Text('Harga termahal'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _sortOption = value;
                  });
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _resetFilters() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
      _availabilityFilter = 'Semua';
      _sortOption = 'Nama produk';
    });
  }

  Widget _buildStoreSection(MarketplaceProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jelajahi Warung',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Pilih warung untuk melihat seluruh produknya.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),
        if (provider.isLoading && !provider.hasStores)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          )
        else if (provider.errorMessage != null && !provider.hasStores)
          AppEmptyState(
            title: 'Warung gagal dimuat',
            message: provider.errorMessage!,
            icon: Icons.wifi_off_rounded,
            actionLabel: 'Coba Lagi',
            onAction: () {
              provider.loadStores();
            },
          )
        else if (!provider.hasStores)
          const AppEmptyState(
            title: 'Belum ada warung',
            message: 'Saat ini belum ada warung aktif yang tersedia.',
            icon: Icons.storefront_outlined,
          )
        else
          ...provider.stores.map((store) => _StoreCard(store: store)),
      ],
    );
  }
}

class _StoreCard extends StatelessWidget {
  final Store store;

  const _StoreCard({required this.store});

  @override
  Widget build(BuildContext context) {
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
              builder: (_) => StoreDetailScreen(storeId: store.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.storeName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      store.address,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (store.description != null &&
                        store.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        store.description!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          store.deliveryEnabled
                              ? Icons.delivery_dining
                              : Icons.shopping_bag_outlined,
                          size: 16,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          store.deliveryEnabled
                              ? 'Pickup dan Delivery'
                              : 'Pickup',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
