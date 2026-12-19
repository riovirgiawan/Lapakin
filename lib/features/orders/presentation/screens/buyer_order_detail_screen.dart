import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../data/models/order_model.dart';
import '../../providers/order_provider.dart';
import '../widgets/order_status_badges.dart';

class BuyerOrderDetailScreen extends StatefulWidget {
  const BuyerOrderDetailScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<BuyerOrderDetailScreen> createState() => _BuyerOrderDetailScreenState();
}

class _BuyerOrderDetailScreenState extends State<BuyerOrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reloadDetail();
    });
  }

  Future<void> _reloadDetail() {
    return context.read<OrderProvider>().loadOrderDetail(widget.orderId);
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
  }) {
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const Divider(height: 20),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<_TimelineStep> _buildTimelineSteps(OrderModel order) {
    final status = order.orderStatus.trim().toLowerCase();
    final isDelivery = order.isDelivery;

    final stepTitles = [
      'Pesanan Dibuat',
      'Seller Mengonfirmasi Pesanan',
      'Pesanan Sedang Diproses',
      isDelivery ? 'Sedang Diantar' : 'Siap Diambil',
      'Pesanan Selesai',
    ];

    int activeIndex;
    switch (status) {
      case 'pending':
        activeIndex = 1;
        break;
      case 'processing':
        activeIndex = 2;
        break;
      case 'ready_for_pickup':
      case 'in_delivery':
        activeIndex = 3;
        break;
      case 'completed':
        activeIndex = 4;
        break;
      default:
        activeIndex = 0;
    }

    return List.generate(stepTitles.length, (index) {
      final isCompleted = status == 'completed'
          ? index <= 4
          : index < activeIndex;
      final isActive = status != 'completed' && index == activeIndex;

      return _TimelineStep(
        title: stepTitles[index],
        isCompleted: isCompleted,
        isActive: isActive,
      );
    });
  }

  Widget _buildTimelineSection(OrderModel order) {
    final isCancelled = order.orderStatus.trim().toLowerCase() == 'cancelled';

    if (isCancelled) {
      final reason = order.cancellationReason?.trim();
      return _buildSectionCard(
        title: 'Status Perjalanan Pesanan',
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cancelled.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.cancelled.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.cancel_rounded,
                color: AppColors.cancelled,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pesanan Dibatalkan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.cancelled,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reason != null && reason.isNotEmpty
                          ? 'Alasan pembatalan: $reason'
                          : 'Pesanan ini telah dibatalkan oleh Seller.',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final steps = _buildTimelineSteps(order);

    return _buildSectionCard(
      title: 'Perjalanan Pesanan (${order.isDelivery ? 'Delivery' : 'Pickup'})',
      child: Column(
        children: List.generate(steps.length, (index) {
          final step = steps[index];
          final isLast = index == steps.length - 1;

          final Color dotColor;
          final IconData icon;
          if (step.isCompleted) {
            dotColor = AppColors.completed;
            icon = Icons.check_circle_rounded;
          } else if (step.isActive) {
            dotColor = AppColors.primary;
            icon = Icons.radio_button_checked_rounded;
          } else {
            dotColor = AppColors.border;
            icon = Icons.radio_button_unchecked_rounded;
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Icon(icon, color: dotColor, size: 22),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 26,
                      color: step.isCompleted
                          ? AppColors.completed
                          : AppColors.border,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: step.isActive || step.isCompleted
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: step.isActive
                              ? AppColors.primary
                              : step.isCompleted
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                        ),
                      ),
                      if (step.isActive)
                        const Text(
                          'Tahap saat ini',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final order = orderProvider.selectedOrder;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
      ),
      body: Builder(
        builder: (context) {
          if (orderProvider.isLoadingDetail && order == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (order == null) {
            return AppEmptyState(
              title: 'Pesanan tidak ditemukan',
              message: orderProvider.errorMessage ?? 'Data pesanan tidak tersedia.',
              icon: Icons.receipt_long_outlined,
              actionLabel: 'Coba Lagi',
              onAction: _reloadDetail,
            );
          }

          return RefreshIndicator(
            onRefresh: _reloadDetail,
            color: AppColors.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: [
                _buildSectionCard(
                  title: 'Informasi Transaksi',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(
                        'ID Pesanan',
                        formatShortOrderId(order.id),
                        isBold: true,
                      ),
                      _buildInfoRow('Nama Warung', order.storeName),
                      _buildInfoRow(
                        'Tanggal Pesan',
                        formatOrderDateTime(order.createdAt),
                      ),
                      _buildInfoRow(
                        'Metode Pembayaran',
                        paymentMethodLabel(order.paymentMethod),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Status Pembayaran',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          BuyerPaymentStatusBadge(status: order.paymentStatus),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Status Pesanan',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          BuyerOrderStatusBadge(status: order.orderStatus),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _buildTimelineSection(order),
                const SizedBox(height: 12),
                _buildSectionCard(
                  title: 'Detail Produk',
                  child: Column(
                    children: [
                      for (final item in order.items) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productNameSnapshot,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${formatOrderRupiah(item.sellingPriceSnapshot)} '
                                    'x ${item.quantity}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatOrderRupiah(item.subtotal),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _buildSectionCard(
                  title: 'Rincian Pembayaran',
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Subtotal Produk',
                        formatOrderRupiah(order.subtotal),
                      ),
                      if (order.isDelivery)
                        _buildInfoRow(
                          'Ongkos Kirim',
                          formatOrderRupiah(order.deliveryFee),
                        ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Pembayaran',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            formatOrderRupiah(order.totalAmount),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _buildSectionCard(
                  title: 'Informasi Pengambilan & Pengiriman',
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Metode Fulfillment',
                        order.isDelivery ? 'Delivery' : 'Pickup di Warung',
                      ),
                      if (order.isDelivery) ...[
                        _buildInfoRow(
                          'Estimasi Jarak',
                          '${order.distanceKm.toStringAsFixed(2)} km',
                        ),
                        _buildInfoRow(
                          'Ongkos Kirim',
                          formatOrderRupiah(order.deliveryFee),
                        ),
                        if (order.deliveryLatitude != null &&
                            order.deliveryLongitude != null)
                          _buildInfoRow(
                            'Titik Lokasi Pengiriman',
                            '${order.deliveryLatitude!.toStringAsFixed(6)}, '
                            '${order.deliveryLongitude!.toStringAsFixed(6)}',
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TimelineStep {
  const _TimelineStep({
    required this.title,
    required this.isCompleted,
    required this.isActive,
  });

  final String title;
  final bool isCompleted;
  final bool isActive;
}
