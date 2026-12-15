import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the access and refresh tokens in the phone's secure storage
/// (Keychain on iOS, Keystore-encrypted prefs on Android, encrypted localStorage on web).
/// The access token is also cached in memory so every request doesn't hit storage.
class TokenStore {
  static const _accessKey = 'iran.accessToken';
  static const _refreshKey = 'iran.refreshToken';

  final _storage = const FlutterSecureStorage();
  String? _access;

  Future<String?> accessToken() async => _access ??= await _storage.read(key: _accessKey);

  Future<String?> refreshToken() => _storage.read(key: _refreshKey);

  Future<void> save(String access, String refresh) async {
    _access = access;
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  Future<void> clear() async {
    _access = null;
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
