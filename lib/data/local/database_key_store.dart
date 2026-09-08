import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DatabaseKeyUnavailable implements Exception {
  const DatabaseKeyUnavailable();

  @override
  String toString() => 'The existing database key is unavailable.';
}

/// No delete operation: signing out must not destroy pending local records.
abstract interface class DatabaseKeyStore {
  Future<String?> read(String account);
  Future<void> write(String account, String key);
}

class SecureDatabaseKeyStore implements DatabaseKeyStore {
  const SecureDatabaseKeyStore();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      resetOnError: false,
      migrateWithBackup: true,
      storageNamespace: 'expenseai_database_v1',
      preferencesKeyPrefix:
          'VGhpcyBpcyB0aGUgcHJlZml4IGZvciBhIHNlY3VyZSBzdG9yYWdlCg',
    ),
  );
  static const _legacyStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      resetOnError: false,
      migrateWithBackup: true,
      storageNamespace: 'expenseai_database_v1',
      preferencesKeyPrefix: 'expenseai',
    ),
  );

  @override
  Future<String?> read(String account) async {
    final key = 'expense_database_v1_$account';
    final current = await _storage.read(key: key);
    if (current != null) return current;

    // Older builds used a custom prefix in this same encrypted preference
    // store. Search only for this account's exact logical key, then copy the
    // value without deleting the legacy entry so an interrupted migration is
    // recoverable.
    final recovered = await _legacyStorage.read(key: key);
    if (recovered == null) return null;
    await _storage.write(key: key, value: recovered);
    if (await _storage.read(key: key) != recovered) {
      throw const DatabaseKeyUnavailable();
    }
    return recovered;
  }

  @override
  Future<void> write(String account, String key) =>
      _storage.write(key: 'expense_database_v1_$account', value: key);
}

String databaseAccountId(String userId) {
  if (userId.isEmpty) throw ArgumentError('An account is required');
  return sha256.convert(utf8.encode(userId)).toString();
}

/// Call within serialized database initialization for this account.
Future<String> obtainDatabaseKey({
  required DatabaseKeyStore store,
  required String account,
  required bool databaseExists,
}) async {
  final existing = await store.read(account);
  if (existing != null) {
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(existing)) {
      throw const DatabaseKeyUnavailable();
    }
    return existing;
  }
  if (databaseExists) throw const DatabaseKeyUnavailable();
  final random = Random.secure();
  final key = List.generate(
    32,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  await store.write(account, key);
  // Fail before creating a database if secure storage did not persist the key.
  if (await store.read(account) != key) throw const DatabaseKeyUnavailable();
  return key;
}
