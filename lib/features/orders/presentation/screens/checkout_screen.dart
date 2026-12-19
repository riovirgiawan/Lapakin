import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../../cart/providers/cart_provider.dart';
import '../../../marketplace/providers/marketplace_provider.dart';
import '../../providers/order_provider.dart';
import 'delivery_location_screen.dart';
import 'order_history_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final cartProvider = context.read<CartProvider>();
        final marketplaceProvider = context.read<MarketplaceProvider>();
        final orderProvider = context.read<OrderProvider>();

        orderProvider.prepareDraftsFromCart(
          cartItems: cartProvider.items,
          stores: marketplaceProvider.stores,
        );
      });
    }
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

  Future<void> _pickDeliveryLocation(StoreCheckoutDraft draft) async {
    final result = await Navigator.of(context).push<DeliveryLocationResult>(
      MaterialPageRoute(
        builder: (_) => DeliveryLocationScreen(
          storeName: draft.storeName,
          initialLatitude: draft.deliveryLatitude,
          initialLongitude: draft.deliveryLongitude,
          storeLatitude: draft.store?.latitude,
          storeLongitude: draft.store?.longitude,
        ),
      ),
    );

    if (result != null && mounted) {
      context.read<OrderProvider>().setDeliveryLocation(
            storeId: draft.storeId,
            latitude: result.latitude,
            longitude: result.longitude,
          );
    }
  }

  Future<void> _confirmCheckout() async {
    final authProvider = context.read<AuthProvider>();
    final cartProvider = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();

    final currentUser = authProvider.currentUser;
    final metaRole = currentUser?.userMetadata?['role']?.toString().toLowerCase();
    final isBuyer = currentUser != null && (metaRole == null || metaRole == 'buyer');

    final success = await orderProvider.submitCheckout(
      isBuyer: isBuyer,
      cartProvider: cartProvider,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil dibuat!')),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
      );
    } else if (orderProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(orderProvider.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final drafts = orderProvider.drafts.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: drafts.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Tidak ada produk terpilih di keranjang untuk di-checkout.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              children: [
                if (orderProvider.errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      orderProvider.errorMessage!,
                      style: TextStyle(color: Colors.red.shade800),
                    ),
                  ),
                ],
                for (final draft in drafts) _buildStoreCard(draft, orderProvider),
              ],
            ),
      bottomNavigationBar: drafts.isEmpty
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Subtotal'),
                          Text(_formatRupiah(orderProvider.totalSubtotal)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Ongkos Kirim'),
                          Text(_formatRupiah(orderProvider.totalDeliveryFee)),
                        ],
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Grand Total',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _formatRupiah(orderProvider.grandTotal),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: orderProvider.isSubmitting
                              ? null
                              : _confirmCheckout,
                          child: orderProvider.isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Konfirmasi Pesanan'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildStoreCard(
    StoreCheckoutDraft draft,
    OrderProvider orderProvider,
  ) {
    final deliveryEnabled = draft.store?.deliveryEnabled ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              draft.storeName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(height: 20),
            for (final item in draft.items) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.product?.productName ?? item.productId} x${item.quantity}',
                    ),
                  ),
                  Text(
                    _formatRupiah(
                      (item.product?.sellingPrice ?? 0) * item.quantity,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            const Divider(height: 20),
            const Text(
              'Metode Pengambilan',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Pickup (Cash)'),
                  selected: !draft.isDelivery,
                  onSelected: (_) =>
                      orderProvider.setFulfillmentMethod(draft.storeId, 'pickup'),
                ),
                ChoiceChip(
                  label: Text(
                    deliveryEnabled
                        ? 'Delivery (COD)'
                        : 'Delivery (Tidak aktif)',
                  ),
                  selected: draft.isDelivery,
                  onSelected: deliveryEnabled
                      ? (_) => orderProvider.setFulfillmentMethod(
                            draft.storeId,
                            'delivery',
                          )
                      : null,
                ),
              ],
            ),
            if (draft.isDelivery) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _pickDeliveryLocation(draft),
                icon: const Icon(Icons.location_on_outlined),
                label: Text(
                  draft.hasDeliveryLocation
                      ? 'Ubah Lokasi (${draft.distanceKm} km)'
                      : 'Pilih Lokasi Pengantaran',
                ),
              ),
              if (draft.hasDeliveryLocation) ...[
                const SizedBox(height: 6),
                Text(
                  'Estimasi jarak: ${draft.distanceKm} km | '
                  'Ongkir: ${_formatRupiah(draft.deliveryFee)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal (${draft.paymentMethod})'),
                Text(
                  _formatRupiah(draft.totalAmount),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}