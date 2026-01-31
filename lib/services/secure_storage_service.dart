import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final _storage = const FlutterSecureStorage();

  // Keys
  static const _keyUserId = 'user_id';
  static const _keyEmail = 'email';

  Future<void> saveUser({
    required String userId,
    required String email,
  }) async {
    await _storage.write(key: _keyUserId, value: userId);
    await _storage.write(key: _keyEmail, value: email);
  }

  Future<Map<String, String?>> getUser() async {
    final userId = await _storage.read(key: _keyUserId);
    final email = await _storage.read(key: _keyEmail);

    return {
      'userId': userId,
      'email': email,
    };
  }

  Future<void> clear() async {
    await _storage.deleteAll();
  }
}
