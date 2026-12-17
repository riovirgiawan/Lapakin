
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  AuthRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Mendaftarkan pengguna baru sebagai Buyer atau Seller.
  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    return await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'full_name': fullName.trim(),
        'role': role,
      },
    );
  }

  /// Login menggunakan email dan password.
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Logout pengguna yang sedang masuk.
  Future<void> logout() async {
    await _client.auth.signOut();
  }

  /// Mengambil pengguna yang sedang login.
  User? get currentUser => _client.auth.currentUser;

  /// Memantau perubahan status autentikasi.
  Stream<AuthState> get authStateChanges =>
      _client.auth.onAuthStateChange;
}
