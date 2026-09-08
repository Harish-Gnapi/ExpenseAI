import 'package:shared_preferences/shared_preferences.dart';
import 'secure_session_storage.dart';

/// Preserve deferred financial data without assigning unscoped data to a user.
class SecureLegacyPreferences {
  static Future<String?> read(String key) async {
    final secureKey = 'legacy_private_$key';
    final prefs = await SharedPreferences.getInstance();
    var value = await SecureSessionStorage.storage.read(key: secureKey);
    if (value == null && prefs.containsKey(key)) {
      value = prefs.get(key).toString();
      await write(key, value);
    }
    if (value != null && prefs.containsKey(key)) {
      if (!await prefs.remove(key))
        throw StateError('Private data cleanup failed');
    }
    return value;
  }

  static Future<void> write(String key, String value) async {
    final target = 'legacy_private_$key';
    await SecureSessionStorage.storage.write(key: target, value: value);
    if (await SecureSessionStorage.storage.read(key: target) != value)
      throw StateError('Private storage failed');
  }

  static Future<void> migrate() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().where(
      (k) => k.startsWith('salary_day_') || k == 'net_worth_starting_balance',
    )) {
      await read(key);
    }
  }
}
