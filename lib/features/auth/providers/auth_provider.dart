
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  User? get currentUser => _repository.currentUser;

  Stream<AuthState> get authStateChanges =>
      _repository.authStateChanges;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    _errorMessage = null;

    if (!['buyer', 'seller'].contains(role)) {
      _errorMessage = 'Role pendaftaran tidak valid.';
      notifyListeners();
      return false;
    }

    _setLoading(true);

    try {
      await _repository.register(
        fullName: fullName,
        email: email,
        password: password,
        role: role,
      );
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = 'Terjadi kesalahan: $error';
      return false;
    } finally {
      _setLoading(false);
    }
  }


  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    _setLoading(true);

    try {
      await _repository.login(
        email: email,
        password: password,
      );
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = 'Terjadi kesalahan: $error';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> logout() async {
    _errorMessage = null;
    _setLoading(true);

    try {
      await _repository.logout();
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = 'Terjadi kesalahan: $error';
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
