import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static Future<void> logout() async {
    await _storage.delete(key: 'token');
    await _storage.delete(key: 'email');
  }
}