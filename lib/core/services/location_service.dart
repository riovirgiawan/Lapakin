import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationServiceException implements Exception {
  const LocationServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocationService {
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  Future<Position> getCurrentPosition() async {
    final serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw const LocationServiceException(
        'GPS tidak aktif. Aktifkan layanan lokasi terlebih dahulu.',
      );
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationServiceException(
        'Izin lokasi ditolak.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        'Izin lokasi ditolak permanen. Aktifkan izin lokasi melalui pengaturan perangkat.',
      );
    }

    if (permission == LocationPermission.unableToDetermine) {
      throw const LocationServiceException(
        'Status izin lokasi tidak dapat diketahui.',
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on TimeoutException {
      throw const LocationServiceException(
        'Pengambilan lokasi terlalu lama. Silakan coba lagi.',
      );
    } on LocationServiceDisabledException {
      throw const LocationServiceException(
        'Layanan GPS tidak aktif.',
      );
    } on PermissionDeniedException {
      throw const LocationServiceException(
        'Aplikasi tidak memiliki izin mengakses lokasi.',
      );
    } catch (error) {
      throw LocationServiceException(
        'Gagal mendapatkan lokasi: $error',
      );
    }
  }
}