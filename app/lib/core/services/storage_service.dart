import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/storage_keys.dart';

/// Wrapper untuk flutter_secure_storage dengan fallback in-memory.
/// Fallback diperlukan saat Flutter Web diakses melalui HTTP non-localhost
/// (misal IP LAN di HP), di mana Web Crypto API (`crypto.subtle`) tidak aktif.
class StorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static final Map<String, String> _memoryFallback = {};

  // ── Token ────────────────────────────────────────────────

  Future<void> saveToken(String token) async {
    _memoryFallback[StorageKeys.accessToken] = token;
    try {
      await _storage.write(key: StorageKeys.accessToken, value: token);
    } catch (_) {}
  }

  Future<String?> getToken() async {
    try {
      final val = await _storage.read(key: StorageKeys.accessToken);
      if (val != null) return val;
    } catch (_) {}
    return _memoryFallback[StorageKeys.accessToken];
  }

  Future<void> deleteToken() async {
    _memoryFallback.remove(StorageKeys.accessToken);
    try {
      await _storage.delete(key: StorageKeys.accessToken);
    } catch (_) {}
  }

  // ── User Role ────────────────────────────────────────────

  Future<void> saveRole(String role) async {
    _memoryFallback[StorageKeys.userRole] = role;
    try {
      await _storage.write(key: StorageKeys.userRole, value: role);
    } catch (_) {}
  }

  Future<String?> getRole() async {
    try {
      final val = await _storage.read(key: StorageKeys.userRole);
      if (val != null) return val;
    } catch (_) {}
    return _memoryFallback[StorageKeys.userRole];
  }

  // ── Semua sesi ───────────────────────────────────────────

  Future<void> clearAll() async {
    _memoryFallback.clear();
    try {
      await _storage.deleteAll();
    } catch (_) {}
  }
}

/// Provider global StorageService.
final storageServiceProvider = Provider<StorageService>(
  (_) => StorageService(),
);
