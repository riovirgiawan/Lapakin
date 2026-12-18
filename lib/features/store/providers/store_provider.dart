import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/services/location_service.dart';
import '../../../shared/models/store.dart';
import '../data/store_repository.dart';

class StoreProvider extends ChangeNotifier {
  StoreProvider(
    this._repository, {
    LocationService? locationService,
  }) : _locationService = locationService ?? LocationService();

  final StoreRepository _repository;
  final LocationService _locationService;

  Store? _store;
  bool _isLoading = false;
  bool _isGettingLocation = false;
  String? _errorMessage;
  double? _latitude;
  double? _longitude;

  Store? get store => _store;
  bool get isLoading => _isLoading;
  bool get isGettingLocation => _isGettingLocation;
  String? get errorMessage => _errorMessage;
  double? get latitude => _latitude;
  double? get longitude => _longitude;

  Future<bool> loadMyStore() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _store = await _repository.getMyStore();
      _latitude = _store?.latitude;
      _longitude = _store?.longitude;
      return true;
    } catch (error) {
      _errorMessage = 'Gagal mengambil data warung: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> getCurrentStoreLocation() async {
    _isGettingLocation = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final position = await _locationService.getCurrentPosition();
      _latitude = position.latitude;
      _longitude = position.longitude;
      return true;
    } catch (error) {
      _errorMessage = 'Gagal mendapatkan lokasi warung: $error';
      return false;
    } finally {
      _isGettingLocation = false;
      notifyListeners();
    }
  }

  Future<bool> createMyStore(Store store) async {
    if (store.storeName.trim().isEmpty) {
      _errorMessage = 'Nama warung harus diisi.';
      notifyListeners();
      return false;
    }

    if (store.address.trim().isEmpty) {
      _errorMessage = 'Alamat warung harus diisi.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _store = await _repository.createMyStore(store);
      _latitude = _store?.latitude;
      _longitude = _store?.longitude;
      return true;
    } catch (error) {
      _errorMessage = 'Gagal membuat warung: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateMyStore(Store store) async {
    if (store.storeName.trim().isEmpty) {
      _errorMessage = 'Nama warung harus diisi.';
      notifyListeners();
      return false;
    }

    if (store.address.trim().isEmpty) {
      _errorMessage = 'Alamat warung harus diisi.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _store = await _repository.updateMyStore(store);
      _latitude = _store?.latitude;
      _longitude = _store?.longitude;
      return true;
    } catch (error) {
      _errorMessage = 'Gagal memperbarui warung: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveStore(
    Store store, {
    XFile? image,
  }) async {
    if (store.storeName.trim().isEmpty) {
      _errorMessage = 'Nama warung harus diisi.';
      notifyListeners();
      return false;
    }

    if (store.address.trim().isEmpty) {
      _errorMessage = 'Alamat warung harus diisi.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    String? uploadedImageUrl;
    final previousImageUrl = _store?.imageUrl ?? store.imageUrl;

    try {
      if (image != null) {
        uploadedImageUrl = await _repository.uploadStoreImage(image);
      }

      final storeToSave = Store(
        id: store.id,
        ownerId: store.ownerId,
        storeName: store.storeName,
        address: store.address,
        description: store.description,
        imageUrl: uploadedImageUrl ?? store.imageUrl,
        latitude: store.latitude,
        longitude: store.longitude,
        deliveryEnabled: store.deliveryEnabled,
        baseDeliveryFee: store.baseDeliveryFee,
        deliveryFeePerKm: store.deliveryFeePerKm,
        createdAt: store.createdAt,
        updatedAt: store.updatedAt,
      );

      final savedStore = storeToSave.id == null
          ? await _repository.createMyStore(storeToSave)
          : await _repository.updateMyStore(storeToSave);

      _store = savedStore;
      _latitude = savedStore.latitude;
      _longitude = savedStore.longitude;

      if (uploadedImageUrl != null &&
          previousImageUrl != null &&
          previousImageUrl != uploadedImageUrl) {
        try {
          await _repository.deleteStoreImage(previousImageUrl);
        } catch (error) {
          _errorMessage =
              'Profil tersimpan, tetapi foto lama gagal dihapus: $error';
        }
      }

      return true;
    } catch (error) {
      if (uploadedImageUrl != null) {
        try {
          await _repository.deleteStoreImage(uploadedImageUrl);
        } catch (_) {}
      }

      _errorMessage = 'Gagal menyimpan profil warung: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}