
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../features/products/providers/product_provider.dart';
import '../../../../shared/models/product.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../providers/inventory_provider.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadProducts();
      }
    });
  }

  Future<void> _loadProducts() async {
    await context.read<InventoryProvider>().loadMyProducts();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _showStockAdjustmentDialog(
    Product product,
    String movementType,
  ) async {
    final quantityController = TextEditingController();
    final noteController = TextEditingController();

    final title = switch (movementType) {
      'IN' => 'Tambah Stok',
      'OUT' => 'Kurangi Stok',
      _ => 'Koreksi Stok',
    };

    final quantityHint = switch (movementType) {
      'IN' => 'Jumlah stok masuk',
      'OUT' => 'Jumlah stok keluar',
      _ => 'Perubahan stok, contoh: 5 atau -3',
    };

    String? validationError;

    try {
      final result = await showDialog<
          ({int quantity, String? note})>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return AlertDialog(
                title: Text(title),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.productName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Stok saat ini: ${product.stock}'),
                      const SizedBox(height: 16),
                      TextField(
                        controller: quantityController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          signed: true,
                        ),
                        decoration: InputDecoration(
                          labelText: quantityHint,
                          border: const OutlineInputBorder(),
                          errorText: validationError,
                          helperText:
                              movementType == 'ADJUSTMENT'
                                  ? 'Positif untuk menambah dan negatif untuk mengurangi.'
                                  : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: noteController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Catatan',
                          hintText:
                              'Keterangan perubahan stok (opsional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                    child: const Text('Batal'),
                  ),
                  FilledButton(
                    onPressed: () {
                      final enteredQuantity = int.tryParse(
                        quantityController.text.trim(),
                      );

                      String? error;

                      if (enteredQuantity == null ||
                          enteredQuantity == 0) {
                        error =
                            'Masukkan jumlah yang valid dan bukan nol.';
                      } else if (movementType == 'IN' &&
                          enteredQuantity < 0) {
                        error = 'Jumlah stok masuk harus positif.';
                      } else if (movementType == 'OUT' &&
                          enteredQuantity < 0) {
                        error =
                            'Masukkan jumlah stok keluar tanpa tanda minus.';
                      }

                      if (error != null) {
                        setDialogState(() {
                          validationError = error;
                        });
                        return;
                      }

                      final quantityChange =
                          movementType == 'OUT'
                              ? -enteredQuantity!
                              : enteredQuantity!;

                      final note = noteController.text.trim();

                      Navigator.of(dialogContext).pop(
                        (
                          quantity: quantityChange,
                          note: note.isEmpty ? null : note,
                        ),
                      );
                    },
                    child: const Text('Simpan'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (result == null || !mounted) return;

      await _submitStockChange(
        product: product,
        movementType: movementType,
        quantityChange: result.quantity,
        note: result.note,
      );
    } finally {
      quantityController.dispose();
      noteController.dispose();
    }
  }

  Future<void> _submitStockChange({
    required Product product,
    required String movementType,
    required int quantityChange,
    String? note,
  }) async {
    if (product.id.isEmpty) {
      _showMessage('ID produk tidak ditemukan.');
      return;
    }

    final inventoryProvider = context.read<InventoryProvider>();

    final result = await inventoryProvider.adjustProductStock(
      productId: product.id,
      movementType: movementType,
      quantityChange: quantityChange,
      note: note,
    );

    if (!mounted) return;

    if (result == null) {
      _showMessage(
        inventoryProvider.errorMessage ??
            'Gagal mengubah stok produk.',
      );
      return;
    }

    final productProvider = context.read<ProductProvider>();
    final refreshed = await productProvider.loadMyProducts();

    if (!mounted) return;

    if (refreshed) {
      _showMessage(
        'Stok ${result.productName} berhasil diperbarui. '
        'Stok sekarang: ${result.currentStock}.',
      );
    } else {
      _showMessage(
        'Stok berhasil diperbarui menjadi ${result.currentStock}, '
        'tetapi daftar produk gagal dimuat ulang: '
        '${productProvider.errorMessage ?? 'Terjadi kesalahan.'}',
      );
    }
  }

  Future<void> _showMovementHistory(Product product) async {
    if (product.id.isEmpty) {
      _showMessage('ID produk tidak ditemukan.');
      return;
    }

    final provider = context.read<InventoryProvider>();

    final success = await provider.loadStockMovements(product.id);

    if (!mounted) return;

    if (!success) {
      _showMessage(
        provider.errorMessage ?? 'Gagal mengambil riwayat stok.',
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Riwayat Stok - ${product.productName}',
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 360,
            child: Consumer<InventoryProvider>(
              builder: (context, inventory, child) {
                if (inventory.isLoadingMovements) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (inventory.errorMessage != null) {
                  return Center(
                    child: Text(
                      inventory.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (inventory.stockMovements.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada riwayat perubahan stok.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: inventory.stockMovements.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final movement =
                        inventory.stockMovements[index];

                    final type =
                        movement['movement_type'] as String? ?? '';

                    final quantity =
                        (movement['quantity_change'] as num?)
                                ?.toInt() ??
                            0;

                    final note = movement['note'] as String?;

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(_movementLabel(type)),
                      subtitle: Text(
                        [
                          _formatDate(movement['created_at']),
                          if (note != null && note.isNotEmpty)
                            note,
                        ].join('\n'),
                      ),
                      trailing: Text(
                        '${quantity > 0 ? '+' : ''}$quantity',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: quantity > 0
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  String _movementLabel(String type) {
    return switch (type) {
      'IN' => 'Stok Masuk',
      'OUT' => 'Stok Keluar',
      'RETURN' => 'Pengembalian Stok',
      'ADJUSTMENT' => 'Koreksi Stok',
      _ => 'Perubahan Stok',
    };
  }

  String _formatDate(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');

    if (date == null) return '-';

    final local = date.toLocal();

    String twoDigits(int number) {
      return number.toString().padLeft(2, '0');
    }

    return '${twoDigits(local.day)}/'
        '${twoDigits(local.month)}/'
        '${local.year} '
        '${twoDigits(local.hour)}:'
        '${twoDigits(local.minute)}';
  }

  Widget _buildSummaryCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final isOutOfStock = product.stock <= 0;
    final isLowStock =
        product.stock > 0 && product.stock <= product.minStock;

    final stockColor = isOutOfStock
        ? Colors.red
        : isLowStock
            ? Colors.orange
            : Colors.green;

    final stockStatus = isOutOfStock
        ? 'Stok habis.'
        : isLowStock
            ? 'Stok menipis atau mencapai batas minimum.'
            : 'Stok tersedia.';

    final stockIcon = isOutOfStock
        ? Icons.remove_shopping_cart
        : isLowStock
            ? Icons.warning_amber_rounded
            : Icons.check_circle_outline;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: product.imageUrl != null &&
                          product.imageUrl!.isNotEmpty
                      ? Image.network(
                          product.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _imagePlaceholder();
                          },
                        )
                      : _imagePlaceholder(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.productName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (product.category != null &&
                        product.category!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(product.category!),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 17,
                          color: stockColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Stok: ${product.stock}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: stockColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Minimum stok: ${product.minStock}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: stockColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  stockIcon,
                  size: 18,
                  color: stockColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    stockStatus,
                    style: TextStyle(
                      color: stockColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: context
                        .watch<InventoryProvider>()
                        .isSaving
                    ? null
                    : () => _showStockAdjustmentDialog(
                          product,
                          'IN',
                        ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Stok Masuk'),
              ),
              OutlinedButton.icon(
                onPressed: context
                        .watch<InventoryProvider>()
                        .isSaving
                    ? null
                    : () => _showStockAdjustmentDialog(
                          product,
                          'OUT',
                        ),
                icon: const Icon(Icons.remove, size: 18),
                label: const Text('Stok Keluar'),
              ),
              OutlinedButton.icon(
                onPressed: context
                        .watch<InventoryProvider>()
                        .isSaving
                    ? null
                    : () => _showStockAdjustmentDialog(
                          product,
                          'ADJUSTMENT',
                        ),
                icon: const Icon(Icons.tune, size: 18),
                label: const Text('Koreksi'),
              ),
              TextButton.icon(
                onPressed: () => _showMovementHistory(product),
                icon: const Icon(Icons.history, size: 18),
                label: const Text('Riwayat'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: Icon(
          Icons.inventory_2_outlined,
          size: 32,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Manajemen Stok',
        showBackButton: true,
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _loadProducts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.products.isEmpty) {
            return const AppLoading();
          }

          if (provider.products.isEmpty &&
              provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Coba Lagi',
                      onPressed: _loadProducts,
                    ),
                  ],
                ),
              ),
            );
          }

          if (provider.products.isEmpty) {
            return AppEmptyState(
              title: 'Belum Ada Produk',
              message:
                  'Tambahkan produk terlebih dahulu untuk mengelola stok.',
              icon: Icons.inventory_2_outlined,
            );
          }

          final lowStockCount = provider.products.where((product) {
            return product.stock > 0 &&
                product.stock <= product.minStock;
          }).length;

          return RefreshIndicator(
            onRefresh: _loadProducts,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    _buildSummaryCard(
                      title: 'Total Produk',
                      value: provider.products.length,
                      icon: Icons.inventory_2_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    _buildSummaryCard(
                      title: 'Stok Menipis',
                      value: lowStockCount,
                      icon: Icons.warning_amber_rounded,
                      color: Colors.orange,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Daftar Stok Produk',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...provider.products.map(_buildProductCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
