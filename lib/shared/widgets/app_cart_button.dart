import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../features/cart/providers/cart_provider.dart';

class AppCartButton extends StatelessWidget {
  const AppCartButton({
    super.key,
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final totalQuantity = context.select<CartProvider, int>(
      (provider) => provider.totalQuantity,
    );

    return IconButton(
      tooltip: 'Keranjang',
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: totalQuantity > 0,
        label: Text(
          totalQuantity > 99 ? '99+' : '$totalQuantity',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.primary,
        textColor: Colors.white,
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}

