import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../data/models/order_model.dart';
import '../../providers/order_provider.dart';
import '../widgets/order_status_badges.dart';
import 'buyer_order_detail_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String _selectedFilter = 'Semua';

  static const Map<String, String?> _filterStatusMap = {
    'Semua': null,
    'Menunggu Konfirmasi': 'pending',
    'Sedang Diproses': 'processing',
    'Siap Diambil': 'ready_for_pickup',
    'Sedang Diantar': 'in_delivery',
    'Selesai': 'completed',
    'Dibatalkan': 'cancelled',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reloadOrders();
    });
  }

  Future<void> _reloadOrders() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      await context.read<OrderProvider>().loadBuyerOrders(userId);
    }
  }

  List<OrderModel> _applyFilter(List<OrderModel> orders) {
    final targetStatus = _filterStatusMap[_selectedFilter];
    if (targetStatus == null) return orders;

    return orders
        .where(
          (order) => order.orderStatus.trim().toLowerCase() == targetStatus,
        )
        .toList();
  }

  Widget _buildFilterBar() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pagePadding,
          vertical: 6,
        ),
        itemCount: _filterStatusMap.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final label = _filterStatusMap.keys.elementAt(index);
          final selected = _selectedFilter == label;

          return ChoiceChip(
            label: Text(label),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) {
              setState(() {
                _selectedFilter = label;
              });
            },
            selectedColor: AppColors.primary.withValues(alpha: 0.14),
            backgroundColor: AppColors.surface,
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
            ),
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductSummary(OrderModel order) {
    if (order.items.isEmpty) {
      return const Text(
        'Detail produk tidak tersedia',
        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
      );
    }

    final previewItems = order.items.take(2).toList();
    final remainingCount = order.items.length - previewItems.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in previewItems)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              '• ${item.productNameSnapshot} x${item.quantity}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        if (remainingCount > 0)
          Text(
            '+$remainingCount produk lainnya',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BuyerOrderDetailScreen(orderId: order.id),
            ),
          );
          if (mounted) {
            await _reloadOrders();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.storeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatShortOrderId(order.id),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                formatOrderDateTime(order.createdAt),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  BuyerOrderStatusBadge(status: order.orderStatus),
                  BuyerPaymentStatusBadge(status: order.paymentStatus),
                ],
              ),
              const Divider(height: 20),
              _buildProductSummary(order),
              if (order.orderStatus.trim().toLowerCase() == 'cancelled' &&
                  order.cancellationReason != null &&
                  order.cancellationReason!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.cancelled.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Alasan: ${order.cancellationReason}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.cancelled,
                    ),
                  ),
                ),
              ],
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${order.totalItemsCount} produk • '
                      '${order.isDelivery ? 'Delivery' : 'Pickup'} • '
                      '${paymentMethodLabel(order.paymentMethod)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatOrderRupiah(order.totalAmount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final allOrders = orderProvider.buyerOrders;
    final filteredOrders = _applyFilter(allOrders);

    final body = Column(
      children: [
        _buildFilterBar(),
        Expanded(
          child: Builder(
            builder: (context) {
              if (orderProvider.isLoadingOrders && allOrders.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (orderProvider.errorMessage != null && allOrders.isEmpty) {
                return AppEmptyState(
                  title: 'Riwayat pesanan gagal dimuat',
                  message: orderProvider.errorMessage!,
                  icon: Icons.wifi_off_rounded,
                  actionLabel: 'Coba Lagi',
                  onAction: _reloadOrders,
                );
              }

              if (allOrders.isEmpty) {
                return RefreshIndicator(
                  onRefresh: _reloadOrders,
                  color: AppColors.primary,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 24),
                      AppEmptyState(
                        title: 'Belum ada riwayat pesanan',
                        message:
                            'Pesanan yang kamu buat akan muncul di sini.',
                        icon: Icons.receipt_long_outlined,
                      ),
                    ],
                  ),
                );
              }

              if (filteredOrders.isEmpty) {
                return RefreshIndicator(
                  onRefresh: _reloadOrders,
                  color: AppColors.primary,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 24),
                      AppEmptyState(
                        title: 'Tidak ada pesanan',
                        message:
                            'Belum ada pesanan dengan status "$_selectedFilter".',
                        icon: Icons.filter_list_off_rounded,
                        actionLabel: 'Tampilkan Semua',
                        onAction: () {
                          setState(() {
                            _selectedFilter = 'Semua';
                          });
                        },
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: _reloadOrders,
                color: AppColors.primary,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) =>
                      _buildOrderCard(filteredOrders[index]),
                ),
              );
            },
          ),
        ),
      ],
    );

    if (!widget.showAppBar) {
      return body;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
      ),
      body: body,
    );
  }
}
