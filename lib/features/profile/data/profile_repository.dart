
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  ProfileRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Mengambil profil pengguna yang sedang login.
  Future<Map<String, dynamic>> getMyProfile() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw const AuthException(
        'Pengguna belum login.',
      );
    }

    final response = await _client
        .from('profiles')
        .select('id, full_name, role')
        .eq('id', user.id)
        .single();

    return response;
  }

  /// Mengambil email pengguna dari Supabase Auth.
  String? get currentEmail => _client.auth.currentUser?.email;

  /// Mengambil ID pengguna yang sedang login.
  String? get currentUserId => _client.auth.currentUser?.id;


  /// Memperbarui nama lengkap pengguna yang sedang login.
  Future<void> updateMyName(String fullName) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw const AuthException(
        'Pengguna belum login.',
      );
    }

    await _client
        .from('profiles')
        .update({'full_name': fullName.trim()})
        .eq('id', user.id);
  }
}
