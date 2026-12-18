import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/models/store.dart';

class StoreRepository {
  StoreRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const String _bucketName = 'store-images';
  static const int _maxImageSize = 5 * 1024 * 1024;

  User _requireCurrentUser() {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw const AuthException('Seller belum login.');
    }

    return user;
  }

  Future<Store?> getMyStore() async {
    final user = _requireCurrentUser();

    final response = await _client
        .from('stores')
        .select()
        .eq('owner_id', user.id)
        .maybeSingle();

    if (response == null) return null;

    return Store.fromJson(Map<String, dynamic>.from(response));
  }

  Future<Store> createMyStore(Store store) async {
    final user = _requireCurrentUser();

    final existingStore = await _client
        .from('stores')
        .select('id')
        .eq('owner_id', user.id)
        .maybeSingle();

    if (existingStore != null) {
      throw StateError('Seller sudah memiliki warung.');
    }

    final response = await _client
        .from('stores')
        .insert(store.toInsertMap(ownerId: user.id))
        .select()
        .single();

    return Store.fromJson(Map<String, dynamic>.from(response));
  }

  Future<Store> updateMyStore(Store store) async {
    final user = _requireCurrentUser();

    if (store.id.isEmpty) {
      throw ArgumentError('ID warung tidak boleh kosong.');
    }

    final response = await _client
        .from('stores')
        .update(store.toUpdateMap())
        .eq('id', store.id)
        .eq('owner_id', user.id)
        .select()
        .maybeSingle();

    if (response == null) {
      throw StateError(
        'Warung tidak ditemukan atau bukan milik Seller ini.',
      );
    }

    return Store.fromJson(Map<String, dynamic>.from(response));
  }

  Future<String> uploadStoreImage(XFile image) async {
    final user = _requireCurrentUser();

    final extension = image.name.split('.').last.toLowerCase();

    final contentType = switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => throw ArgumentError('Format foto tidak didukung.'),
    };

    final bytes = await image.readAsBytes();

    if (bytes.isEmpty) {
      throw StateError('File foto kosong.');
    }

    if (bytes.length > _maxImageSize) {
      throw StateError('Ukuran foto maksimal 5 MB.');
    }

    final path =
        '${user.id}/${DateTime.now().microsecondsSinceEpoch}.$extension';

    final storage = _client.storage.from(_bucketName);

    await storage.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(
        contentType: contentType,
        upsert: false,
      ),
    );

    return storage.getPublicUrl(path);
  }

  Future<void> deleteStoreImage(String? imageUrl) async {
    if (imageUrl == null || imageUrl.trim().isEmpty) return;

    final user = _requireCurrentUser();
    final uri = Uri.tryParse(imageUrl);

    if (uri == null) {
      throw FormatException('URL foto tidak valid.');
    }

    final segments = uri.pathSegments;
    final bucketIndex = segments.indexOf(_bucketName);

    if (bucketIndex < 0 || bucketIndex >= segments.length - 1) {
      return;
    }

    final path = segments.skip(bucketIndex + 1).join('/');
    final ownerId = path.split('/').first;

    if (ownerId != user.id) {
      throw StateError('Tidak dapat menghapus foto milik Seller lain.');
    }

    await _client.storage.from(_bucketName).remove([path]);
  }
}