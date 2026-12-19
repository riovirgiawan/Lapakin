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
import '../../../orders/data/models/order_item_model.dart';
import '../../../orders/data/models/order_model.dart';
import '../../providers/seller_order_provider.dart';

class SellerOrderDetailScreen extends StatefulWidget {
  const SellerOrderDetailScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<SellerOrderDetailScreen> createState() =>
      _SellerOrderDetailScreenState();
}

class _SellerOrderDetailScreenState extends State<SellerOrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SellerOrderProvider>().loadOrderDetail(widget.orderId);
    });
  }

  Future<void> _reloadDetail() {
    return context.read<SellerOrderProvider>().loadOrderDetail(widget.orderId);
  }

  String _formatShortOrderId(String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) return '#-';
    final shortId = trimmed.length > 8 ? trimmed.substring(0, 8) : trimmed;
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

  String _paymentMethodLabel(String method) {
    switch (method.trim().toLowerCase()) {
      case 'cash':
        return 'Tunai';
      case 'cod':
        return 'COD';
      default:
        return method;
    }
  }

  void _showFeedbackSnackBar({
    required bool success,
    required String successMessage,
    String? errorMessage,
  }) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? successMessage
                : (errorMessage ?? 'Aksi pesanan gagal diproses.'),
          ),
          backgroundColor:
              success ? AppColors.completed : AppColors.cancelled,
        ),
      );
  }

  Future<bool> _showConfirmationDialog({
    required String title,
    required String message,
    required String confirmLabel,
    bool isDestructive = false,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: isDestructive
                  ? FilledButton.styleFrom(
                      backgroundColor: AppColors.cancelled,
                    )
                  : null,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  Future<String?> _showCancelReasonDialog() async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Batalkan Pesanan'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Masukkan alasan pembatalan pesanan untuk pelanggan.',
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: controller,
                  maxLines: 3,
                  maxLength: 500,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Alasan Pembatalan',
                    hintText: 'Contoh: Stok bahan sedang habis',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return 'Alasan pembatalan wajib diisi.';
                    }
                    if (trimmed.length > 500) {
                      return 'Alasan pembatalan maksimal 500 karakter.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Kembali'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.cancelled,
              ),
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(controller.text.trim());
                }
              },
              child: const Text('Batalkan Pesanan'),
            ),
          ],
        );
      },
    );

    controller.dispose();
    return reason;
  }

  Future<void> _handleAcceptOrder(OrderModel order) async {
    final confirmed = await _showConfirmationDialog(
      title: 'Terima Pesanan',
      message:
          'Terima pesanan ${_formatShortOrderId(order.id)}? '
          'Stok produk akan dikurangi secara otomatis.',
      confirmLabel: 'Terima',
    );
    if (!confirmed || !mounted) return;

    final provider = context.read<SellerOrderProvider>();
    final success = await provider.acceptOrder(order.id);
    _showFeedbackSnackBar(
      success: success,
      successMessage: 'Pesanan berhasil diterima.',
      errorMessage: provider.errorMessage,
    );
  }

  Future<void> _handleCancelOrder(OrderModel order) async {
    final reason = await _showCancelReasonDialog();
    if (reason == null || !mounted) return;

    final confirmed = await _showConfirmationDialog(
      title: 'Konfirmasi Pembatalan',
      message:
          'Yakin ingin membatalkan pesanan ${_formatShortOrderId(order.id)} '
          'dengan alasan:\n"$reason"?',
      confirmLabel: 'Ya, Batalkan',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final provider = context.read<SellerOrderProvider>();
    final success = await provider.cancelOrder(
      orderId: order.id,
      reason: reason,
    );
    _showFeedbackSnackBar(
      success: success,
      successMessage: 'Pesanan berhasil dibatalkan.',
      errorMessage: provider.errorMessage,
    );
  }

  Future<void> _handlePrepareOrder(OrderModel order) async {
    final targetStatus =
        order.isDelivery ? 'in_delivery' : 'ready_for_pickup';
    final confirmationMessage = order.isDelivery
        ? 'Tandai pesanan ${_formatShortOrderId(order.id)} sedang dalam pengantaran?'
        : 'Tandai pesanan ${_formatShortOrderId(order.id)} siap diambil oleh pelanggan?';
    final successText = order.isDelivery
        ? 'Pesanan ditandai sedang dalam pengantaran.'
        : 'Pesanan ditandai siap diambil.';

    final confirmed = await _showConfirmationDialog(
      title: 'Siapkan Pesanan',
      message: confirmationMessage,
      confirmLabel: 'Lanjutkan',
    );
    if (!confirmed || !mounted) return;

    final provider = context.read<SellerOrderProvider>();
    final success = await provider.updateOrderStatus(
      orderId: order.id,
      targetStatus: targetStatus,
    );
    _showFeedbackSnackBar(
      success: success,
      successMessage: successText,
      errorMessage: provider.errorMessage,
    );
  }

  Future<void> _handleConfirmPayment(OrderModel order) async {
    final confirmed = await _showConfirmationDialog(
      title: 'Konfirmasi Pembayaran',
      message:
          'Pastikan pembayaran sebesar ${_formatRupiah(order.totalAmount)} '
          '(${_paymentMethodLabel(order.paymentMethod)}) sudah diterima.',
      confirmLabel: 'Konfirmasi Lunas',
    );
    if (!confirmed || !mounted) return;

    final provider = context.read<SellerOrderProvider>();
    final success = await provider.confirmPayment(order.id);
    _showFeedbackSnackBar(
      success: success,
      successMessage: 'Pembayaran berhasil dikonfirmasi.',
      errorMessage: provider.errorMessage,
    );
  }

  Future<void> _handleCompleteOrder(OrderModel order) async {
    final confirmed = await _showConfirmationDialog(
      title: 'Selesaikan Pesanan',
      message:
          'Selesaikan pesanan ${_formatShortOrderId(order.id)}? '
          'Pesanan yang sudah selesai tidak dapat diubah kembali.',
      confirmLabel: 'Selesaikan',
    );
    if (!confirmed || !mounted) return;

    final provider = context.read<SellerOrderProvider>();
    final success = await provider.completeOrder(order.id);
    _showFeedbackSnackBar(
      success: success,
      successMessage: 'Pesanan telah diselesaikan.',
      errorMessage: provider.errorMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SellerOrderProvider>();
    final selectedOrder = provider.selectedOrder;
    final hasMatchingOrder =
        selectedOrder != null && selectedOrder.id == widget.orderId;

    return Scaffold(
      appBar: const AppAppBar(
        title: 'Detail Pesanan',
        showBackButton: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: _buildBody(
            provider: provider,
            order: hasMatchingOrder ? selectedOrder : null,
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required SellerOrderProvider provider,
    required OrderModel? order,
  }) {
    if (provider.isLoadingDetail && order == null) {
      return const AppLoading(message: 'Memuat detail pesanan...');
    }

    if (provider.errorMessage != null && order == null) {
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
                  'Gagal Memuat Detail Pesanan',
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
                  onPressed: _reloadDetail,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (order == null) {
      return AppEmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Pesanan Tidak Ditemukan',
        message: 'Data pesanan tidak tersedia atau tidak dapat diakses.',
        actionLabel: 'Muat Ulang',
        onAction: _reloadDetail,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _reloadDetail,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          if (provider.errorMessage != null) ...[
            _buildInlineErrorBanner(provider.errorMessage!),
            const SizedBox(height: AppSpacing.medium),
          ],
          _buildOrderHeaderCard(order),
          if (order.isDelivery) ...[
            const SizedBox(height: AppSpacing.medium),
            _buildDeliveryInfoCard(order),
          ],
          const SizedBox(height: AppSpacing.medium),
          _buildItemsCard(order.items),
          const SizedBox(height: AppSpacing.medium),
          _buildPaymentSummaryCard(order),
          if (_hasAvailableActions(order)) ...[
            const SizedBox(height: AppSpacing.large),
            _buildActionSection(order, provider.isProcessingAction),
          ],
          const SizedBox(height: AppSpacing.large),
        ],
      ),
    );
  }

  Widget _buildInlineErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cancelled.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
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
            onPressed: _reloadDetail,
            child: const Text('Muat Ulang'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderHeaderCard(OrderModel order) {
    final isPaid = order.paymentStatus.toLowerCase() == 'paid';

    return AppCard(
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
                      _formatShortOrderId(order.id),
                      style: AppTextStyles.sectionTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${order.id}',
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              AppStatusBadge(status: _orderStatusLabel(order.orderStatus)),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.medium),
          _InfoRow(
            label: 'Tanggal & Waktu',
            value: _formatDateTime(order.createdAt),
          ),
          const SizedBox(height: AppSpacing.small),
          _InfoRow(
            label: 'Nama Toko',
            value: order.storeName,
          ),
          const SizedBox(height: AppSpacing.small),
          _InfoRow(
            label: 'Metode Pemenuhan',
            value: order.isDelivery ? 'Delivery' : 'Pickup',
          ),
          const SizedBox(height: AppSpacing.small),
          _InfoRow(
            label: 'Metode Pembayaran',
            value: _paymentMethodLabel(order.paymentMethod),
          ),
          const SizedBox(height: AppSpacing.small),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Status Pembayaran',
                style: AppTextStyles.label,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: (isPaid ? AppColors.completed : AppColors.secondary)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isPaid ? 'Lunas' : 'Belum Lunas',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isPaid ? AppColors.completed : AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryInfoCard(OrderModel order) {
    final hasCoordinates =
        order.deliveryLatitude != null && order.deliveryLongitude != null;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.delivery_dining_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.small),
              Text(
                'Informasi Pengantaran',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          _InfoRow(
            label: 'Jarak Pengantaran',
            value: '${order.distanceKm.toStringAsFixed(2)} km',
          ),
          if (hasCoordinates) ...[
            const SizedBox(height: AppSpacing.small),
            _InfoRow(
              label: 'Koordinat Tujuan',
              value:
                  '${order.deliveryLatitude!.toStringAsFixed(6)}, '
                  '${order.deliveryLongitude!.toStringAsFixed(6)}',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildItemsCard(List<OrderItemModel> items) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rincian Produk',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.medium),
          if (items.isEmpty)
            const Text(
              'Tidak ada rincian produk pada pesanan ini.',
              style: AppTextStyles.body,
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1),
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                return _OrderItemRow(
                  item: item,
                  formatRupiah: _formatRupiah,
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummaryCard(OrderModel order) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan Transaksi',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.medium),
          _InfoRow(
            label: 'Subtotal Pesanan',
            value: _formatRupiah(order.subtotal),
          ),
          const SizedBox(height: AppSpacing.small),
          _InfoRow(
            label: 'Biaya Pengantaran',
            value: _formatRupiah(order.deliveryFee),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Pembayaran',
                style: AppTextStyles.subtitle.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _formatRupiah(order.totalAmount),
                style: AppTextStyles.sectionTitle.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _hasAvailableActions(OrderModel order) {
    final status = order.orderStatus.toLowerCase();
    return status == 'pending' ||
        status == 'processing' ||
        status == 'ready_for_pickup' ||
        status == 'in_delivery';
  }

  Widget _buildActionSection(OrderModel order, bool isProcessing) {
    final status = order.orderStatus.toLowerCase();
    final isPaid = order.paymentStatus.toLowerCase() == 'paid';

    final buttons = <Widget>[];

    if (status == 'pending') {
      buttons.addAll([
        AppButton(
          label: 'Terima Pesanan',
          icon: Icons.check_circle_outline_rounded,
          isLoading: isProcessing,
          isDisabled: isProcessing,
          onPressed: () => _handleAcceptOrder(order),
        ),
        const SizedBox(height: 12),
        _CancelButton(
          isDisabled: isProcessing,
          onPressed: () => _handleCancelOrder(order),
        ),
      ]);
    } else if (status == 'processing') {
      final prepareLabel = order.isDelivery
          ? 'Siapkan Pesanan (Kirim)'
          : 'Siapkan Pesanan (Siap Diambil)';
      buttons.addAll([
        AppButton(
          label: prepareLabel,
          icon: order.isDelivery
              ? Icons.delivery_dining_outlined
              : Icons.inventory_2_outlined,
          isLoading: isProcessing,
          isDisabled: isProcessing,
          onPressed: () => _handlePrepareOrder(order),
        ),
        const SizedBox(height: 12),
        _CancelButton(
          isDisabled: isProcessing,
          onPressed: () => _handleCancelOrder(order),
        ),
      ]);
    } else if (status == 'ready_for_pickup' || status == 'in_delivery') {
      if (!isPaid) {
        buttons.add(
          AppButton(
            label: 'Konfirmasi Pembayaran',
            icon: Icons.payments_outlined,
            isLoading: isProcessing,
            isDisabled: isProcessing,
            onPressed: () => _handleConfirmPayment(order),
          ),
        );
      } else {
        buttons.add(
          AppButton(
            label: 'Selesaikan Pesanan',
            icon: Icons.task_alt_rounded,
            isLoading: isProcessing,
            isDisabled: isProcessing,
            onPressed: () => _handleCompleteOrder(order),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: buttons,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTextStyles.label,
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({
    required this.item,
    required this.formatRupiah,
  });

  final OrderItemModel item;
  final String Function(double value) formatRupiah;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.productNameSnapshot,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            Text(
              formatRupiah(item.subtotal),
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${item.quantity} x ${formatRupiah(item.sellingPriceSnapshot)}',
          style: AppTextStyles.label,
        ),
        const SizedBox(height: 2),
        Text(
          'HPP: ${formatRupiah(item.costPriceSnapshot)} / item',
          style: AppTextStyles.label.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({
    required this.isDisabled,
    required this.onPressed,
  });

  final bool isDisabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.buttonHeight,
      child: OutlinedButton.icon(
        onPressed: isDisabled ? null : onPressed,
        icon: const Icon(Icons.cancel_outlined, size: 18),
        label: const Text('Batalkan Pesanan'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.cancelled,
          side: const BorderSide(color: AppColors.cancelled),
        ),
      ),
    );
  }
}

