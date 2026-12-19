
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../shared/models/store.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../providers/store_provider.dart';

class StoreProfileScreen extends StatefulWidget {
  const StoreProfileScreen({super.key});

  @override
  State<StoreProfileScreen> createState() => _StoreProfileScreenState();
}

class _StoreProfileScreenState extends State<StoreProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _imagePicker = ImagePicker();

  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;

  bool _isInitialLoading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStore();
    });
  }

  Future<void> _loadStore() async {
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

      _storeNameController.text = store?.storeName ?? '';
      _descriptionController.text = store?.description ?? '';
      _addressController.text = store?.address ?? '';
      _selectedImage = null;
      _selectedImageBytes = null;
    }

    setState(() {
      _loadFailed = !success;
      _isInitialLoading = false;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.isEmpty) {
        _showMessage('Foto tidak dapat dibaca.');
        return;
      }

      if (bytes.length > 5 * 1024 * 1024) {
        _showMessage('Ukuran foto maksimal 5 MB.');
        return;
      }

      setState(() {
        _selectedImage = image;
        _selectedImageBytes = bytes;
      });
    } catch (error) {
      if (!mounted) return;
      _showMessage('Gagal memilih foto: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _saveStore() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<StoreProvider>();
    final existingStore = provider.store;

    final store = Store(
      id: existingStore?.id ?? '',
      ownerId: existingStore?.ownerId ?? '',
      storeName: _storeNameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      imageUrl: existingStore?.imageUrl,
      address: _addressController.text.trim(),
      latitude: existingStore?.latitude,
      longitude: existingStore?.longitude,
      deliveryEnabled: existingStore?.deliveryEnabled ?? false,
      baseDeliveryFee: existingStore?.baseDeliveryFee ?? 0,
      deliveryFeePerKm: existingStore?.deliveryFeePerKm ?? 0,
      isActive: existingStore?.isActive ?? true,
      createdAt: existingStore?.createdAt,
      updatedAt: existingStore?.updatedAt,
    );

    final success = await provider.saveStore(
      store,
      image: _selectedImage,
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _selectedImage = null;
        _selectedImageBytes = null;
      });
    }

    _showMessage(
      success
          ? provider.errorMessage ?? 'Profil warung berhasil disimpan.'
          : provider.errorMessage ?? 'Gagal menyimpan profil warung.',
    );
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoreProvider>();

    return Scaffold(
      appBar: const AppAppBar(
        title: 'Profil Warung',
        showBackButton: true,
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(StoreProvider provider) {
    if (_isInitialLoading) {
      return const AppLoading(
        message: 'Memuat data warung...',
      );
    }

    if (_loadFailed) {
      return AppEmptyState(
        title: 'Gagal Memuat Warung',
        message: provider.errorMessage ??
            'Terjadi kesalahan saat memuat data.',
        icon: Icons.error_outline,
        actionLabel: 'Coba Lagi',
        onAction: _loadStore,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informasi Warung',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              Center(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: 144,
                        height: 144,
                        child: _buildImagePreview(provider.store?.imageUrl),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Foto Warung'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: provider.isLoading
                                ? null
                                : () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Kamera'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: provider.isLoading
                                ? null
                                : () => _pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Galeri'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: 'Nama Warung',
                hint: 'Masukkan nama warung',
                controller: _storeNameController,
                enabled: !provider.isLoading,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama warung wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Deskripsi Warung',
                hint: 'Ceritakan tentang warung kamu',
                controller: _descriptionController,
                enabled: !provider.isLoading,
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Alamat Warung',
                hint: 'Masukkan alamat lengkap warung',
                controller: _addressController,
                enabled: !provider.isLoading,
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Alamat warung wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              AppButton(
                label: provider.store == null
                    ? 'Buat Warung'
                    : 'Simpan Perubahan',
                onPressed: _saveStore,
                isLoading: provider.isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview(String? imageUrl) {
    if (_selectedImageBytes != null) {
      return Image.memory(
        _selectedImageBytes!,
        fit: BoxFit.cover,
        width: 144,
        height: 144,
      );
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: 144,
        height: 144,
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder();
        },
      );
    }

    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: Icon(
          Icons.storefront_outlined,
          size: 56,
        ),
      ),
    );
  }
}
