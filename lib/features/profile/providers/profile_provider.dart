
import 'package:flutter/foundation.dart';

import '../data/profile_repository.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._repository);

  final ProfileRepository _repository;

  Map<String, dynamic>? _profile;
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String? get email => _repository.currentEmail;

  
  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    _profile = null;
    notifyListeners();

    try {
      _profile = await _repository.getMyProfile();
    } catch (error) {
      _profile = null;
      _errorMessage = 'Gagal mengambil profil: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  
  Future<bool> updateName(String fullName) async {
    final trimmedName = fullName.trim();

    if (trimmedName.isEmpty) {
      _errorMessage = 'Nama lengkap tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    if (trimmedName.length < 3) {
      _errorMessage = 'Nama lengkap minimal 3 karakter.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.updateMyName(trimmedName);
      _profile = await _repository.getMyProfile();
      return true;
    } catch (error) {
      _errorMessage = 'Gagal memperbarui profil: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearProfile() {
    _profile = null;
    _errorMessage = null;
    notifyListeners();
  }
}
