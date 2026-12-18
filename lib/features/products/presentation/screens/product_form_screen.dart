
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../shared/models/product.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../providers/product_provider.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({
    super.key,
    this.product,
  });

  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;
  late final TextEditingController _costPriceController;
  late final TextEditingController _sellingPriceController;
  late final TextEditingController _stockController;
  late final TextEditingController _minStockController;

  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();

    final product = widget.product;
    _isActive = product?.isActive ?? true;

    _nameController = TextEditingController(
      text: product?.productName ?? '',
    );
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    _categoryController = TextEditingController(
      text: product?.category ?? '',
    );
    _costPriceController = TextEditingController(
      text: _formatNumber(product?.costPrice),
    );
    _sellingPriceController = TextEditingController(
      text: _formatNumber(product?.sellingPrice),
    );
    _stockController = TextEditingController(
      text: (product?.stock ?? 0).toString(),
    );
    _minStockController = TextEditingController(
      text: (product?.minStock ?? 0).toString(),
    );
  }

  String _formatNumber(double? value) {
    if (value == null) return '';

    if (value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toString();
  }

  double? _parseDouble(String value) {
    return double.tryParse(
      value.trim().replaceAll(',', '.'),
    );
  }

  String? _validatePrice(String? value, String label) {
    final normalized = (value ?? '').trim().replaceAll(',', '.');
    final price = _parseDouble(normalized);

    if (price == null || !price.isFinite || price < 0) {
      return 'Masukkan $label yang valid.';
    }

    if (price > 9999999999.99) {
      return '$label melebihi batas maksimum.';
    }

    final decimalPart = normalized.split('.');
    if (decimalPart.length > 1 && decimalPart[1].length > 2) {
      return '$label maksimal memiliki 2 angka desimal.';
    }

    return null;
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
        _showMessage('Foto produk tidak dapat dibaca.');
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
      _showMessage('Gagal memilih foto produk: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final costPrice = _parseDouble(_costPriceController.text);
    final sellingPrice = _parseDouble(_sellingPriceController.text);
    final previousProduct = widget.product;

    final stock = previousProduct == null
        ? int.tryParse(_stockController.text.trim())
        : previousProduct.stock;

    final minStock = int.tryParse(_minStockController.text.trim());

    if (costPrice == null ||
        sellingPrice == null ||
        stock == null ||
        minStock == null) {
      return;
    }

    final product = Product(
      id: previousProduct?.id ?? '',
      storeId: previousProduct?.storeId ?? '',
      productName: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? null
          : _categoryController.text.trim(),
      imageUrl: previousProduct?.imageUrl,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      stock: stock,
      minimumStock: minStock,
      isActive: _isActive,
      createdAt: previousProduct?.createdAt,
      updatedAt: previousProduct?.updatedAt,
    );

    final provider = context.read<ProductProvider>();

    final success = previousProduct == null
        ? await provider.createMyProduct(
            product,
            image: _selectedImage,
          )
        : await provider.updateMyProduct(
            product,
            image: _selectedImage,
          );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      _showMessage(
        provider.errorMessage ?? 'Gagal menyimpan produk.',
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final isEditing = widget.product != null;

    return Scaffold(
      appBar: AppAppBar(
        title: isEditing ? 'Edit Produk' : 'Tambah Produk',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Foto Produk',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 180,
                      height: 160,
                      child: _buildImagePreview(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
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
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Nama Produk',
                  hint: 'Masukkan nama produk',
                  controller: _nameController,
                  enabled: !provider.isLoading,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama produk wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Deskripsi Produk',
                  hint: 'Masukkan deskripsi produk',
                  controller: _descriptionController,
                  enabled: !provider.isLoading,
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Kategori Produk',
                  hint: 'Contoh: Makanan atau Minuman',
                  controller: _categoryController,
                  enabled: !provider.isLoading,
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Produk Aktif'),
                  subtitle: Text(
                    _isActive
                        ? 'Produk dapat ditampilkan dalam katalog.'
                        : 'Produk tidak ditampilkan dalam katalog publik.',
                  ),
                  value: _isActive,
                  onChanged: provider.isLoading
                      ? null
                      : (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Harga Modal',
                  hint: 'Masukkan harga modal',
                  controller: _costPriceController,
                  enabled: !provider.isLoading,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) =>
                      _validatePrice(value, 'harga modal'),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Harga Jual',
                  hint: 'Masukkan harga jual',
                  controller: _sellingPriceController,
                  enabled: !provider.isLoading,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) =>
                      _validatePrice(value, 'harga jual'),
                ),
                if (!isEditing) ...[
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Jumlah Stok',
                    hint: 'Masukkan jumlah stok',
                    controller: _stockController,
                    enabled: !provider.isLoading,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final stock = int.tryParse(value?.trim() ?? '');

                      if (stock == null || stock < 0) {
                        return 'Masukkan jumlah stok yang valid.';
                      }

                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Batas Minimum Stok',
                  hint: 'Masukkan batas minimum stok',
                  controller: _minStockController,
                  enabled: !provider.isLoading,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final minStock = int.tryParse(value?.trim() ?? '');

                    if (minStock == null || minStock < 0) {
                      return 'Masukkan minimum stok yang valid.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: isEditing ? 'Simpan Perubahan' : 'Tambah Produk',
                  icon: Icons.save_outlined,
                  onPressed: _saveProduct,
                  isLoading: provider.isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_selectedImageBytes != null) {
      return Image.memory(
        _selectedImageBytes!,
        fit: BoxFit.cover,
        width: 180,
        height: 160,
      );
    }

    final imageUrl = widget.product?.imageUrl;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: 180,
        height: 160,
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
          Icons.inventory_2_outlined,
          size: 56,
        ),
      ),
    );
  }
}
