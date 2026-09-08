import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SecureSessionStorage extends LocalStorage {
  SecureSessionStorage(this.legacyKey);
  final String legacyKey;
  static const storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false, migrateWithBackup: true),
  );
  String get key => 'secure_$legacyKey';
  @override
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final old = prefs.getString(legacyKey);
    if (old == null) return;
    if (await storage.read(key: key) == null)
      await storage.write(key: key, value: old);
    if (await storage.read(key: key) == null)
      throw StateError('Session storage unavailable');
    if (!await prefs.remove(legacyKey))
      throw StateError('Session cleanup failed');
  }

  @override
  Future<String?> accessToken() => storage.read(key: key);
  @override
  Future<bool> hasAccessToken() async => await accessToken() != null;
  @override
  Future<void> persistSession(String persistSessionString) =>
      storage.write(key: key, value: persistSessionString);
  @override
  Future<void> removePersistedSession() async {
    // Remove old session first so it can never be resurrected after a crash.
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(legacyKey) && !await prefs.remove(legacyKey))
      throw StateError('Session cleanup failed');
    await storage.delete(key: key);
  }
}

class SecurePkceStorage extends GotrueAsyncStorage {
  @override
  Future<String?> getItem({required String key}) =>
      SecureSessionStorage.storage.read(key: 'pkce_$key');
  @override
  Future<void> setItem({required String key, required String value}) =>
      SecureSessionStorage.storage.write(key: 'pkce_$key', value: value);
  @override
  Future<void> removeItem({required String key}) =>
      SecureSessionStorage.storage.delete(key: 'pkce_$key');
}
