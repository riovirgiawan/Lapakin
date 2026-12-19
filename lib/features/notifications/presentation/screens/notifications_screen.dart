import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../orders/presentation/screens/buyer_order_detail_screen.dart';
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

  IconData _iconForEvent(String eventKey) {
    if (eventKey == 'payment_status:paid') {
      return Icons.payments_outlined;
    }
    if (eventKey == 'order_status:cancelled') {
      return Icons.cancel_outlined;
    }
    if (eventKey == 'order_status:completed') {
      return Icons.check_circle_outline;
    }
    if (eventKey == 'order_status:in_delivery') {
      return Icons.delivery_dining_outlined;
    }
    if (eventKey == 'order_status:ready_for_pickup') {
      return Icons.storefront_outlined;
    }
    return Icons.receipt_long_outlined;
  }

  Color _colorForEvent(String eventKey) {
    if (eventKey == 'payment_status:paid' ||
        eventKey == 'order_status:completed') {
      return AppColors.completed;
    }
    if (eventKey == 'order_status:cancelled') {
      return AppColors.cancelled;
    }
    if (eventKey == 'order_status:in_delivery') {
      return AppColors.delivery;
    }
    if (eventKey == 'order_status:ready_for_pickup') {
      return AppColors.ready;
    }
    if (eventKey == 'order_status:processing') {
      return AppColors.processing;
    }
    return AppColors.primary;
  }

  Future<void> _openNotification(NotificationModel item) async {
    final provider = context.read<NotificationProvider>();
    await provider.markAsRead(item.id);
    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BuyerOrderDetailScreen(orderId: item.orderId),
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
        title: const Text('Notifikasi Pesanan'),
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
                    title: 'Belum ada notifikasi',
                    message:
                        'Pembaruan status pesanan dan pembayaran akan '
                        'muncul di sini.',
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
                final accent = _colorForEvent(item.eventKey);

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
                              _iconForEvent(item.eventKey),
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
                                const SizedBox(height: 4),
                                Text(
                                  item.message,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _formatDateTime(item.createdAt),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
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

