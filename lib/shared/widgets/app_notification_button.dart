import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../features/notifications/providers/notification_provider.dart';

class AppNotificationButton extends StatelessWidget {
  const AppNotificationButton({
    super.key,
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.select<NotificationProvider, int>(
      (provider) => provider.unreadCount,
    );

    return IconButton(
      tooltip: 'Notifikasi',
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: unreadCount > 0,
        label: Text(
          unreadCount > 99 ? '99+' : '$unreadCount',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.primary,
        textColor: Colors.white,
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

