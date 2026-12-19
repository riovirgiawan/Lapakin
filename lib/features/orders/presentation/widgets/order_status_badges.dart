import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

String formatShortOrderId(String id) {
  final trimmed = id.trim();
  if (trimmed.isEmpty) return '#-';
  final shortId = trimmed.length > 8 ? trimmed.substring(0, 8) : trimmed;
  return '#${shortId.toUpperCase()}';
}

String formatOrderRupiah(double value) {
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

String formatOrderDateTime(DateTime? dateTime) {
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

String paymentMethodLabel(String method) {
  switch (method.trim().toLowerCase()) {
    case 'cash':
      return 'Tunai';
    case 'cod':
      return 'COD';
    default:
      return method;
  }
}

String orderStatusBuyerLabel(String status) {
  switch (status.trim().toLowerCase()) {
    case 'pending':
      return 'Menunggu Konfirmasi Seller';
    case 'processing':
      return 'Sedang Diproses';
    case 'ready_for_pickup':
      return 'Siap Diambil';
    case 'in_delivery':
      return 'Sedang Diantar';
    case 'completed':
      return 'Pesanan Selesai';
    case 'cancelled':
      return 'Pesanan Dibatalkan';
    default:
      return status;
  }
}

String paymentStatusBuyerLabel(String status) {
  switch (status.trim().toLowerCase()) {
    case 'paid':
      return 'Sudah Dibayar';
    case 'unpaid':
      return 'Belum Dibayar';
    default:
      return status;
  }
}

class BuyerOrderStatusBadge extends StatelessWidget {
  const BuyerOrderStatusBadge({
    super.key,
    required this.status,
  });

  final String status;

  Color get _backgroundColor {
    switch (status.trim().toLowerCase()) {
      case 'pending':
        return AppColors.waiting;
      case 'processing':
        return AppColors.processing;
      case 'ready_for_pickup':
        return AppColors.ready;
      case 'in_delivery':
        return AppColors.delivery;
      case 'completed':
        return AppColors.completed;
      case 'cancelled':
        return AppColors.cancelled;
      default:
        return AppColors.border;
    }
  }

  Color get _textColor {
    switch (status.trim().toLowerCase()) {
      case 'pending':
        return AppColors.textPrimary;
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        orderStatusBuyerLabel(status),
        style: TextStyle(
          color: _textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class BuyerPaymentStatusBadge extends StatelessWidget {
  const BuyerPaymentStatusBadge({
    super.key,
    required this.status,
  });

  final String status;

  bool get _isPaid => status.trim().toLowerCase() == 'paid';

  @override
  Widget build(BuildContext context) {
    final color = _isPaid ? AppColors.completed : AppColors.secondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        paymentStatusBuyerLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

