
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_notification_button.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../notifications/providers/notification_provider.dart';
import '../../../profile/providers/profile_provider.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../store/presentation/screens/store_profile_screen.dart';
import '../../../store/presentation/screens/store_settings_screen.dart';
import '../../../products/presentation/screens/product_list_screen.dart';
import '../../../inventory/presentation/screens/inventory_screen.dart';
import '../../../inventory/providers/inventory_provider.dart';
import '../../../seller_orders/presentation/screens/incoming_orders_screen.dart';
import '../../../reports/presentation/screens/sales_report_screen.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() =>
      _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<InventoryProvider>().loadMyProducts();
        final userId = context.read<AuthProvider>().currentUser?.id;
        if (userId != null) {
          context.read<NotificationProvider>().startListening(userId);
        }
      }
    });
  }

  void _openStoreProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const StoreProfileScreen(),
      ),
    );
  }

  void _openStoreSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const StoreSettingsScreen(),
      ),
    );
  }

  void _openProductList(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProductListScreen(),
      ),
    );
  }

  void _openInventory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const InventoryScreen(),
      ),
    );
  }

  void _openUserProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfileScreen(),
      ),
    );
  }

  void _openIncomingOrders(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const IncomingOrdersScreen(),
      ),
    );
  }

  void _openSalesReport(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SalesReportScreen(),
      ),
    );
  }

  Widget _buildMetric({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final inventoryProvider = context.watch<InventoryProvider>();

    final fullName =
        profileProvider.profile?['full_name'] as String? ?? 'Pengguna';

    final hasInventoryError =
        inventoryProvider.errorMessage != null &&
        inventoryProvider.products.isEmpty;

    final isLoadingInventory =
        inventoryProvider.isLoading &&
        inventoryProvider.products.isEmpty;

    final productCount = hasInventoryError
        ? '-'
        : isLoadingInventory
            ? '...'
            : inventoryProvider.products.length.toString();

    final lowStockCount = hasInventoryError
        ? '-'
        : isLoadingInventory
            ? '...'
            : inventoryProvider.lowStockCount.toString();

    return Scaffold(
      appBar: AppAppBar(
        title: 'Dashboard Seller',
        actions: [
          AppNotificationButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Profil Warung',
            onPressed: () => _openStoreProfile(context),
            icon: const Icon(Icons.storefront_outlined),
          ),
          IconButton(
            tooltip: 'Pengaturan Warung',
            onPressed: () => _openStoreSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: 'Profil Saya',
            onPressed: () => _openUserProfile(context),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.storefront_rounded,
                  size: 76,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  'Selamat Datang, $fullName!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Kelola warung, produk, stok, dan pesanan '
                  'pelanggan melalui Lapakin.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Seller',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Ringkasan Produk dan Stok',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildMetric(
                      title: 'Jumlah Produk',
                      value: productCount,
                      icon: Icons.inventory_2_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    _buildMetric(
                      title: 'Stok Menipis',
                      value: lowStockCount,
                      icon: Icons.warning_amber_rounded,
                      color: Colors.red,
                    ),
                  ],
                ),
                if (hasInventoryError) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Gagal memuat ringkasan produk dan stok.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      context
                          .read<InventoryProvider>()
                          .loadMyProducts();
                    },
                    child: const Text('Coba Muat Ulang'),
                  ),
                ],
                const SizedBox(height: 28),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kelola Warung',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Buat profil warung atau ubah informasi '
                        'warung yang sudah kamu miliki.',
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        label: 'Kelola Profil Warung',
                        icon: Icons.storefront_outlined,
                        onPressed: () => _openStoreProfile(context),
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Pengaturan Delivery dan Lokasi',
                        icon: Icons.location_on_outlined,
                        variant: AppButtonVariant.outlined,
                        onPressed: () => _openStoreSettings(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kelola Produk',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Lihat daftar produk, tambahkan produk baru, '
                        'ubah informasi, atau hapus produk warung.',
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        label: 'Buka Daftar Produk',
                        icon: Icons.inventory_2_outlined,
                        onPressed: () => _openProductList(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manajemen Stok',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Pantau jumlah stok produk, lakukan perubahan '
                        'persediaan, dan lihat riwayat pergerakan stok.',
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        label: 'Buka Manajemen Stok',
                        icon: Icons.warehouse_outlined,
                        onPressed: () => _openInventory(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manajemen Pesanan',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Lihat pesanan pelanggan, periksa detail pesanan, '
                        'dan kelola proses pesanan warung.',
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        label: 'Lihat Pesanan Masuk',
                        icon: Icons.receipt_long_outlined,
                        onPressed: () => _openIncomingOrders(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Laporan Penjualan',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Pantau omzet, HPP, laba kotor, dan perkembangan '
                        'penjualan warung.',
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        label: 'Lihat Laporan Penjualan',
                        icon: Icons.bar_chart_outlined,
                        onPressed: () => _openSalesReport(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
