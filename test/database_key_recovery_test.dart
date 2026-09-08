import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/data/local/database_key_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  test(
    'legacy recovery reads exact key without enumerating or deleting storage',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final calls = <String>[];
      String? migrated;
      final savedKey = 'a' * 64;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            final args = Map<String, dynamic>.from(call.arguments as Map);
            final options = Map<String, dynamic>.from(args['options'] as Map);
            expect(options['resetOnError'], 'false');
            expect(options['storageNamespace'], 'expenseai_database_v1');
            expect(args['key'], 'expense_database_v1_account');
            if (call.method == 'read') {
              return options['preferencesKeyPrefix'] == 'expenseai'
                  ? savedKey
                  : migrated;
            }
            if (call.method == 'write') {
              migrated = args['value'] as String;
              return null;
            }
            throw StateError('Unexpected storage operation');
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      expect(await const SecureDatabaseKeyStore().read('account'), savedKey);
      expect(calls, ['read', 'read', 'write', 'read']);
    },
  );
}
