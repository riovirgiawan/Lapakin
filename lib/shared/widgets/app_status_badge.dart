
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.status,
  });

  final String status;

  Color get _backgroundColor {
    switch (status) {
      case 'Menunggu Konfirmasi':
        return AppColors.waiting;
      case 'Diproses':
        return AppColors.processing;
      case 'Siap Diambil':
        return AppColors.ready;
      case 'Dalam Pengantaran':
        return AppColors.delivery;
      case 'Selesai':
        return AppColors.completed;
      case 'Dibatalkan':
        return AppColors.cancelled;
      default:
        return AppColors.border;
    }
  }

  Color get _textColor {
    switch (status) {
      case 'Menunggu Konfirmasi':
        return AppColors.textPrimary;
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
