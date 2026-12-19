import 'package:flutter/material.dart';

class DeliveryLocationResult {
  final double latitude;
  final double longitude;

  const DeliveryLocationResult({
    required this.latitude,
    required this.longitude,
  });
}

class DeliveryLocationScreen extends StatefulWidget {
  const DeliveryLocationScreen({
    super.key,
    required this.storeName,
    this.initialLatitude,
    this.initialLongitude,
    this.storeLatitude,
    this.storeLongitude,
  });

  final String storeName;
  final double? initialLatitude;
  final double? initialLongitude;
  final double? storeLatitude;
  final double? storeLongitude;

  @override
  State<DeliveryLocationScreen> createState() => _DeliveryLocationScreenState();
}

class _DeliveryLocationScreenState extends State<DeliveryLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _latController;
  late final TextEditingController _lngController;

  @override
  void initState() {
    super.initState();
    final defaultLat = widget.initialLatitude ?? widget.storeLatitude ?? -8.1165;
    final defaultLng = widget.initialLongitude ?? widget.storeLongitude ?? 115.0882;
    _latController = TextEditingController(text: defaultLat.toStringAsFixed(6));
    _lngController = TextEditingController(text: defaultLng.toStringAsFixed(6));
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _applyPreset(double lat, double lng) {
    setState(() {
      _latController.text = lat.toStringAsFixed(6);
      _lngController.text = lng.toStringAsFixed(6);
    });
  }

  void _saveLocation() {
    if (!_formKey.currentState!.validate()) return;
    final lat = double.parse(_latController.text.trim());
    final lng = double.parse(_lngController.text.trim());
    Navigator.of(context).pop(
      DeliveryLocationResult(latitude: lat, longitude: lng),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Lokasi Delivery'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.storeName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Masukkan koordinat lokasi pengantaran. '
                      'Jika tim sudah menambahkan package GPS/peta (geolocator / flutter_map), '
                      'halaman ini siap dihubungkan ke peta interaktif.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _latController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Latitude',
                hintText: 'Contoh: -8.116500',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final v = double.tryParse((value ?? '').trim());
                if (v == null || v < -90 || v > 90) {
                  return 'Latitude harus berupa angka antara -90 sampai 90.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lngController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Longitude',
                hintText: 'Contoh: 115.088200',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final v = double.tryParse((value ?? '').trim());
                if (v == null || v < -180 || v > 180) {
                  return 'Longitude harus berupa angka antara -180 sampai 180.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Preset Cepat (Uji Coba)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: const Text('Titik Kampus (Undiksha)'),
                  onPressed: () => _applyPreset(-8.1165, 115.0882),
                ),
                if (widget.storeLatitude != null &&
                    widget.storeLongitude != null)
                  ActionChip(
                    label: const Text('Dekat Warung'),
                    onPressed: () => _applyPreset(
                      widget.storeLatitude! + 0.002,
                      widget.storeLongitude! + 0.002,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveLocation,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Gunakan Lokasi Ini'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}