import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/product.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../inventory/presentation/screens/inventory_screen.dart';
import '../../../inventory/providers/inventory_provider.dart';
import '../../../products/presentation/screens/product_form_screen.dart';
import '../../../products/providers/product_provider.dart';
import '../../data/models/notification_model.dart';
import '../../providers/notification_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
        context.read<NotificationProvider>().loadNotifications(userId);
      }
    });
  }

  Future<void> _refresh() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      await context.read<NotificationProvider>().loadNotifications(userId);
    }
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '-';
    final local = dateTime.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final day = local.day.toString().padLeft(2, '0');
    final month = months[local.month - 1];
    final year = local.year;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day $month $year, $hour:$minute';
  }

  bool _isEmptyStock(NotificationModel item) {
    return item.eventKey.startsWith('stock_empty') ||
        item.title.toLowerCase().contains('habis');
  }

  IconData _iconForEvent(NotificationModel item) {
    if (_isEmptyStock(item)) {
      return Icons.remove_shopping_cart_outlined;
    }
    return Icons.warning_amber_rounded;
  }

  Color _colorForEvent(NotificationModel item) {
    if (_isEmptyStock(item)) {
      return AppColors.cancelled;
    }
    return AppColors.secondary;
  }

  Product? _findProductById(String? productId) {
    if (productId == null || productId.isEmpty) return null;

    final inventoryProducts = context.read<InventoryProvider>().products;
    for (final p in inventoryProducts) {
      if (p.id == productId) return p;
    }

    final sellerProducts = context.read<ProductProvider>().products;
    for (final p in sellerProducts) {
      if (p.id == productId) return p;
    }

    return null;
  }

  Future<void> _openNotification(NotificationModel item) async {
    final provider = context.read<NotificationProvider>();
    await provider.markAsRead(item.id);
    if (!mounted) return;

    var product = _findProductById(item.productId);
    if (product == null && item.productId != null) {
      await context.read<InventoryProvider>().loadMyProducts();
      if (!mounted) return;
      product = _findProductById(item.productId);
    }

    if (product != null) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProductFormScreen(product: product),
        ),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const InventoryScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final userId = context.read<AuthProvider>().currentUser?.id;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifikasi Stok'),
        actions: [
          if (provider.unreadCount > 0 && userId != null)
            TextButton(
              onPressed: () => provider.markAllAsRead(userId),
              child: const Text('Tandai Dibaca'),
            ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (provider.isLoading && provider.notifications.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (provider.errorMessage != null && provider.notifications.isEmpty) {
            return AppEmptyState(
              title: 'Notifikasi gagal dimuat',
              message: provider.errorMessage!,
              icon: Icons.wifi_off_rounded,
              actionLabel: 'Coba Lagi',
              onAction: _refresh,
            );
          }

          if (provider.notifications.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              color: AppColors.primary,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 24),
                  AppEmptyState(
                    title: 'Belum ada notifikasi stok',
                    message:
                        'Peringatan saat stok produk tersisa 1 atau habis '
                        'akan muncul di sini.',
                    icon: Icons.notifications_none_rounded,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.primary,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              itemCount: provider.notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = provider.notifications[index];
                final accent = _colorForEvent(item);

                return Card(
                  color: item.isRead
                      ? AppColors.surface
                      : AppColors.primary.withValues(alpha: 0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    side: BorderSide(
                      color: item.isRead
                          ? AppColors.border
                          : AppColors.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _openNotification(item),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _iconForEvent(item),
                              color: accent,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: TextStyle(
                                          fontWeight: item.isRead
                                              ? FontWeight.w600
                                              : FontWeight.bold,
                                          color: AppColors.textPrimary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    if (!item.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                if (item.productName != null &&
                                    item.productName!.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Produk: ${item.productName}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 4),
                                Text(
                                  item.message,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatDateTime(item.createdAt),
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                    if (!item.isRead)
                                      InkWell(
                                        onTap: () =>
                                            provider.markAsRead(item.id),
                                        child: const Text(
                                          'Tandai dibaca',
                                          style: TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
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
              },
            ),
          );
        },
      ),
    );
  }
}
