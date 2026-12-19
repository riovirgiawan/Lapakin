
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../../orders/data/models/order_model.dart';
import '../../providers/seller_order_provider.dart';
import 'seller_order_detail_screen.dart';

class IncomingOrdersScreen extends StatefulWidget {
  const IncomingOrdersScreen({
    super.key,
    this.onOrderTap,
  });

  /// Callback opsional untuk navigasi ke halaman detail pesanan Seller (T18).
  final void Function(OrderModel order)? onOrderTap;

  @override
  State<IncomingOrdersScreen> createState() =>
      _IncomingOrdersScreenState();
}

class _IncomingOrdersScreenState extends State<IncomingOrdersScreen> {
  static const String _allStatus = 'all';

  static const List<_StatusFilterOption> _statusFilters = [
    _StatusFilterOption(value: _allStatus, label: 'Semua'),
    _StatusFilterOption(value: 'pending', label: 'Menunggu Konfirmasi'),
    _StatusFilterOption(value: 'processing', label: 'Diproses'),
    _StatusFilterOption(value: 'ready_for_pickup', label: 'Siap Diambil'),
    _StatusFilterOption(value: 'in_delivery', label: 'Dalam Pengantaran'),
    _StatusFilterOption(value: 'completed', label: 'Selesai'),
    _StatusFilterOption(value: 'cancelled', label: 'Dibatalkan'),
  ];

  String _selectedStatus = _allStatus;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SellerOrderProvider>().loadOrders();
    });
  }

  List<OrderModel> _filterOrders(List<OrderModel> orders) {
    if (_selectedStatus == _allStatus) {
      return orders;
    }

    return orders
        .where(
          (order) => order.orderStatus.toLowerCase() == _selectedStatus,
        )
        .toList();
  }

  void _openOrderDetail(OrderModel order) {
    if (widget.onOrderTap != null) {
      widget.onOrderTap!(order);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SellerOrderDetailScreen(orderId: order.id),
      ),
    );
  }

  String _formatShortOrderId(String id) {
    final trimmed = id.trim();

    if (trimmed.isEmpty) return '#-';

    final shortId =
        trimmed.length > 8 ? trimmed.substring(0, 8) : trimmed;

    return '#${shortId.toUpperCase()}';
  }

  String _formatRupiah(double value) {
    final rounded = value.round();
    final str = rounded.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      buffer.write(str[i]);

      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }

    return 'Rp$buffer';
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

  String _orderStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu Konfirmasi';
      case 'processing':
        return 'Diproses';
      case 'ready_for_pickup':
        return 'Siap Diambil';
      case 'in_delivery':
        return 'Dalam Pengantaran';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  String _selectedStatusLabel() {
    for (final option in _statusFilters) {
      if (option.value == _selectedStatus) {
        return option.label;
      }
    }

    return 'Semua';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SellerOrderProvider>();
    final allOrders = provider.orders;
    final filteredOrders = _filterOrders(allOrders);

    return Scaffold(
      appBar: const AppAppBar(
        title: 'Pesanan Masuk',
        showBackButton: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              _buildFilterBar(),
              Expanded(
                child: _buildBody(
                  provider: provider,
                  allOrders: allOrders,
                  filteredOrders: filteredOrders,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.small,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pagePadding,
        ),
        child: Row(
          children: _statusFilters.map((filter) {
            final isSelected = _selectedStatus == filter.value;

            return Padding(
              padding: const EdgeInsets.only(
                right: AppSpacing.small,
              ),
              child: ChoiceChip(
                label: Text(filter.label),
                selected: isSelected,
                onSelected: (_) {
                  setState(() {
                    _selectedStatus = filter.value;
                  });
                },
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surface,
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.border,
                ),
                labelStyle: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Colors.white
                      : AppColors.textPrimary,
                ),
                showCheckmark: false,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildBody({
    required SellerOrderProvider provider,
    required List<OrderModel> allOrders,
    required List<OrderModel> filteredOrders,
  }) {
    if (provider.isLoading && allOrders.isEmpty) {
      return const AppLoading(
        message: 'Memuat pesanan masuk...',
      );
    }

    if (provider.errorMessage != null && allOrders.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.large),
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 56,
                  color: AppColors.cancelled,
                ),
                const SizedBox(height: AppSpacing.medium),
                Text(
                  'Gagal Memuat Pesanan',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.small),
                Text(
                  provider.errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.large),
                AppButton(
                  label: 'Coba Lagi',
                  icon: Icons.refresh_rounded,
                  onPressed: () {
                    context.read<SellerOrderProvider>().loadOrders();
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () =>
          context.read<SellerOrderProvider>().refreshOrders(),
      child: _buildOrderListContent(
        provider: provider,
        allOrders: allOrders,
        filteredOrders: filteredOrders,
      ),
    );
  }

  Widget _buildOrderListContent({
    required SellerOrderProvider provider,
    required List<OrderModel> allOrders,
    required List<OrderModel> filteredOrders,
  }) {
    if (allOrders.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: const [
          SizedBox(height: 48),
          AppEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Belum Ada Pesanan Masuk',
            message:
                'Pesanan dari pelanggan untuk warung Anda akan tampil di sini.',
          ),
        ],
      );
    }

    if (filteredOrders.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          const SizedBox(height: 48),
          AppEmptyState(
            icon: Icons.filter_list_off_rounded,
            title: 'Tidak Ada Pesanan',
            message:
                'Tidak ada pesanan dengan status "${_selectedStatusLabel()}".',
            actionLabel: 'Tampilkan Semua',
            onAction: () {
              setState(() {
                _selectedStatus = _allStatus;
              });
            },
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      itemCount: filteredOrders.length +
          (provider.errorMessage != null ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (provider.errorMessage != null && index == 0) {
          return _buildInlineErrorBanner(provider.errorMessage!);
        }

        final orderIndex =
            provider.errorMessage != null ? index - 1 : index;

        final order = filteredOrders[orderIndex];

        return _OrderCard(
          order: order,
          shortId: _formatShortOrderId(order.id),
          formattedDate: _formatDateTime(order.createdAt),
          formattedTotal: _formatRupiah(order.totalAmount),
          statusLabel: _orderStatusLabel(order.orderStatus),
          onTap: () => _openOrderDetail(order),
        );
      },
    );
  }

  Widget _buildInlineErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cancelled.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(
          AppSpacing.inputRadius,
        ),
        border: Border.all(
          color: AppColors.cancelled.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.cancelled,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.label.copyWith(
                color: AppColors.cancelled,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<SellerOrderProvider>().refreshOrders();
            },
            child: const Text('Muat Ulang'),
          ),
        ],
      ),
    );
  }
}

class _StatusFilterOption {
  const _StatusFilterOption({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.shortId,
    required this.formattedDate,
    required this.formattedTotal,
    required this.statusLabel,
    required this.onTap,
  });

  final OrderModel order;
  final String shortId;
  final String formattedDate;
  final String formattedTotal;
  final String statusLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPaid = order.paymentStatus.toLowerCase() == 'paid';

    final fulfillmentLabel =
        order.isDelivery ? 'Delivery' : 'Pickup';

    final fulfillmentIcon = order.isDelivery
        ? Icons.delivery_dining_outlined
        : Icons.store_mall_directory_outlined;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shortId,
                      style: AppTextStyles.subtitle.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formattedDate,
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              AppStatusBadge(status: statusLabel),
            ],
          ),
          if (order.storeName.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.storeName,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              _InfoChip(
                icon: fulfillmentIcon,
                label: fulfillmentLabel,
              ),
              const SizedBox(width: AppSpacing.small),
              _InfoChip(
                icon: Icons.shopping_bag_outlined,
                label: '${order.totalItemsCount} item',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Pembayaran',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formattedTotal,
                      style: AppTextStyles.sectionTitle.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              _PaymentStatusBadge(
                isPaid: isPaid,
                paymentMethod: order.paymentMethod,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: AppColors.textPrimary,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.label.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentStatusBadge extends StatelessWidget {
  const _PaymentStatusBadge({
    required this.isPaid,
    required this.paymentMethod,
  });

  final bool isPaid;
  final String paymentMethod;

  @override
  Widget build(BuildContext context) {
    final badgeColor =
        isPaid ? AppColors.completed : AppColors.secondary;

    final label = isPaid ? 'Lunas' : 'Belum Lunas';

    // Convert payment method into a user-friendly label.
    final methodLabel = switch (paymentMethod.toLowerCase().trim()) {
      'cash' => 'Tunai',
      'cod' => 'COD',
      _ => paymentMethod,
    };

    final methodSuffix = methodLabel.trim().isNotEmpty
        ? ' • $methodLabel'
        : '';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: badgeColor.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        '$label$methodSuffix',
        style: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: badgeColor,
        ),
      ),
    );
  }
}
