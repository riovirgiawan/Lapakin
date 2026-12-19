
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/models/store.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../providers/store_provider.dart';

class StoreSettingsScreen extends StatefulWidget {
  const StoreSettingsScreen({super.key});

  @override
  State<StoreSettingsScreen> createState() => _StoreSettingsScreenState();
}

class _StoreSettingsScreenState extends State<StoreSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _baseFeeController = TextEditingController();
  final _feePerKmController = TextEditingController();

  bool _isInitialLoading = true;
  bool _loadFailed = false;
  bool _deliveryEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSettings();
    });
  }

  Future<void> _loadSettings() async {
    if (!mounted) return;

    setState(() {
      _isInitialLoading = true;
      _loadFailed = false;
    });

    final provider = context.read<StoreProvider>();
    final success = await provider.loadMyStore();

    if (!mounted) return;

    if (success) {
      final store = provider.store;

      _baseFeeController.text = _formatFee(store?.baseDeliveryFee ?? 0);
      _feePerKmController.text =
          _formatFee(store?.deliveryFeePerKm ?? 0);
      _deliveryEnabled = store?.deliveryEnabled ?? false;
    }

    setState(() {
      _loadFailed = !success;
      _isInitialLoading = false;
    });
  }

  String _formatFee(double value) {
    if (value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toString();
  }

  double? _parseFee(String value) {
    final normalized = value.trim().replaceAll(',', '.');

    if (normalized.isEmpty) return 0;

    final fee = double.tryParse(normalized);

    if (fee == null || !fee.isFinite) return null;

    return fee;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _getStoreLocation() async {
    final provider = context.read<StoreProvider>();
    final success = await provider.getCurrentStoreLocation();

    if (!mounted) return;

    if (success) {
      _showMessage('Lokasi warung berhasil diperoleh.');
    } else {
      _showMessage(
        provider.errorMessage ?? 'Gagal mendapatkan lokasi warung.',
      );
    }
  }

  void _changeDeliveryStatus(bool enabled) {
    if (enabled) {
      final provider = context.read<StoreProvider>();
      final latitude = provider.latitude ?? provider.store?.latitude;
      final longitude = provider.longitude ?? provider.store?.longitude;
      final baseFee = _parseFee(_baseFeeController.text);
      final feePerKm = _parseFee(_feePerKmController.text);

      if (latitude == null || longitude == null) {
        _showMessage('Ambil lokasi GPS warung terlebih dahulu.');
        return;
      }

      if (baseFee == null || baseFee < 0) {
        _showMessage('Masukkan tarif dasar yang valid.');
        return;
      }

      if (feePerKm == null || feePerKm < 0) {
        _showMessage('Masukkan tarif per kilometer yang valid.');
        return;
      }
    }

    setState(() {
      _deliveryEnabled = enabled;
    });
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<StoreProvider>();
    final existingStore = provider.store;

    if (existingStore == null) {
      _showMessage('Buat profil warung terlebih dahulu.');
      return;
    }

    final latitude = provider.latitude ?? existingStore.latitude;
    final longitude = provider.longitude ?? existingStore.longitude;
    final baseFee = _parseFee(_baseFeeController.text);
    final feePerKm = _parseFee(_feePerKmController.text);

    if (baseFee == null || baseFee < 0) {
      _showMessage('Tarif dasar tidak valid.');
      return;
    }

    if (feePerKm == null || feePerKm < 0) {
      _showMessage('Tarif per kilometer tidak valid.');
      return;
    }

    if (_deliveryEnabled &&
        (latitude == null || longitude == null)) {
      _showMessage('Lokasi GPS warung belum tersedia.');
      return;
    }

    final updatedStore = Store(
      id: existingStore.id,
      ownerId: existingStore.ownerId,
      storeName: existingStore.storeName,
      description: existingStore.description,
      imageUrl: existingStore.imageUrl,
      address: existingStore.address,
      latitude: latitude,
      longitude: longitude,
      deliveryEnabled: _deliveryEnabled,
      baseDeliveryFee: baseFee,
      deliveryFeePerKm: feePerKm,
      createdAt: existingStore.createdAt,
      updatedAt: existingStore.updatedAt,
    );

    final success = await provider.saveStore(updatedStore);

    if (!mounted) return;

    _showMessage(
      success
          ? 'Pengaturan warung berhasil disimpan.'
          : provider.errorMessage ?? 'Gagal menyimpan pengaturan.',
    );
  }

  @override
  void dispose() {
    _baseFeeController.dispose();
    _feePerKmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoreProvider>();

    return Scaffold(
      appBar: const AppAppBar(
        title: 'Pengaturan Warung',
        showBackButton: true,
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(StoreProvider provider) {
    if (_isInitialLoading) {
      return const AppLoading(
        message: 'Memuat pengaturan warung...',
      );
    }

    if (_loadFailed) {
      return AppEmptyState(
        title: 'Gagal Memuat Pengaturan',
        message: provider.errorMessage ?? 'Terjadi kesalahan.',
        icon: Icons.error_outline,
        actionLabel: 'Coba Lagi',
        onAction: _loadSettings,
      );
    }

    if (provider.store == null) {
      return AppEmptyState(
        title: 'Profil Warung Belum Dibuat',
        message:
            'Buat profil warung terlebih dahulu sebelum mengatur Delivery.',
        icon: Icons.storefront_outlined,
        actionLabel: 'Kembali',
        onAction: () => Navigator.pop(context),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lokasi Warung',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Gunakan GPS untuk menentukan titik lokasi warung.',
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Latitude: ${provider.latitude?.toStringAsFixed(6) ?? provider.store?.latitude?.toStringAsFixed(6) ?? '-'}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Longitude: ${provider.longitude?.toStringAsFixed(6) ?? provider.store?.longitude?.toStringAsFixed(6) ?? '-'}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'Ambil Lokasi GPS',
                    icon: Icons.my_location,
                    variant: AppButtonVariant.outlined,
                    onPressed: provider.isGettingLocation
                        ? null
                        : _getStoreLocation,
                    isLoading: provider.isGettingLocation,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Layanan Pengantaran',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aktifkan Delivery'),
                    subtitle: Text(
                      _deliveryEnabled
                          ? 'Pembeli dapat memilih Delivery.'
                          : 'Pembeli hanya dapat memilih Pickup.',
                    ),
                    value: _deliveryEnabled,
                    onChanged: provider.isLoading
                        ? null
                        : _changeDeliveryStatus,
                  ),
                  const Divider(),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Tarif Dasar Pengantaran',
                    hint: 'Contoh: 3000',
                    controller: _baseFeeController,
                    enabled: !provider.isLoading,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      final fee = _parseFee(value ?? '');

                      if (fee == null || fee < 0) {
                        return 'Masukkan tarif dasar yang valid.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Tarif Pengantaran per Kilometer',
                    hint: 'Contoh: 2000',
                    controller: _feePerKmController,
                    enabled: !provider.isLoading,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      final fee = _parseFee(value ?? '');

                      if (fee == null || fee < 0) {
                        return 'Masukkan tarif per kilometer yang valid.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Ongkos Kirim = Tarif Dasar + '
                    '(Estimasi Jarak x Tarif per Kilometer)',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Simpan Pengaturan',
              icon: Icons.save_outlined,
              onPressed: _saveSettings,
              isLoading: provider.isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
