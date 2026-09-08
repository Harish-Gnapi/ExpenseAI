import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/data/local/app_database.dart';
import 'package:expense_tracker/data/local/database_key_store.dart';
import 'package:expense_tracker/data/local/legacy_expense_migrator.dart';

class MemoryKeys implements DatabaseKeyStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String account) async => values[account];
  @override
  Future<void> write(String account, String key) async => values[account] = key;
}

Map<String, Object?> expense(String id, num amount) => {
  'id': id,
  'title': 'Lunch',
  'amount': amount,
  'category': 'food',
  'date': '2026-09-05',
  'created_at': '2026-09-05T12:00:00.000',
};

void main() {
  test('account file identities cannot collide through path traversal', () {
    expect(databaseAccountId('../a'), matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(databaseAccountId('a'), isNot(databaseAccountId('b')));
    expect(() => databaseAccountId(''), throwsArgumentError);
  });

  test('paise conversion accepts cents but rejects excess precision', () {
    expect(expenseAmountPaise(12.34), 1234);
    expect(expenseAmountPaise(0.29), 29);
    expect(
      () => expenseAmountPaise(12.345),
      throwsA(isA<LegacyMigrationException>()),
    );
    expect(
      () => expenseAmountPaise(double.infinity),
      throwsA(isA<LegacyMigrationException>()),
    );
  });

  test('duplicate IDs leave legacy data intact', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var deleted = false;
    await expectLater(
      LegacyExpenseMigrator(db).migrate(
        readLegacy: () async => jsonEncode({
          'expenses': [expense('same', 10), expense('same', 20)],
          'pending_operations': [],
        }),
        deleteLegacy: () async {
          deleted = true;
        },
      ),
      throwsA(isA<LegacyMigrationException>()),
    );
    expect(deleted, isFalse);
    expect(await db.select(db.migrationRuns).get(), isEmpty);
  });

  test(
    'key is reused per account and missing existing key fails closed',
    () async {
      final keys = MemoryKeys();
      final key = await obtainDatabaseKey(
        store: keys,
        account: 'a',
        databaseExists: false,
      );
      expect(key, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(
        await obtainDatabaseKey(
          store: keys,
          account: 'a',
          databaseExists: true,
        ),
        key,
      );
      expect(
        await obtainDatabaseKey(
          store: keys,
          account: 'b',
          databaseExists: false,
        ),
        isNot(key),
      );
      await expectLater(
        obtainDatabaseKey(store: keys, account: 'lost', databaseExists: true),
        throwsA(isA<DatabaseKeyUnavailable>()),
      );
      expect(keys.values.containsKey('lost'), isFalse);
    },
  );

  test(
    'migration preserves pending intent and skips reimport after cleanup crash',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final raw = jsonEncode({
        'expenses': [expense('a', 250), expense('b', 100)],
        'pending_operations': [
          {
            'id': 'op1',
            'expense_id': 'a',
            'type': 'upsert',
            'queued_at': '2026-09-05T12:01:00',
            'expense': expense('a', 200),
          },
          {
            'id': 'op2',
            'expense_id': 'b',
            'type': 'delete',
            'queued_at': '2026-09-05T12:02:00',
          },
        ],
      });
      final migrator = LegacyExpenseMigrator(db);
      await expectLater(
        migrator.migrate(
          readLegacy: () async => raw,
          deleteLegacy: () async => throw StateError('simulated crash'),
        ),
        throwsStateError,
      );
      var deleted = false;
      await migrator.migrate(
        readLegacy: () async => throw StateError('must not import twice'),
        deleteLegacy: () async {
          deleted = true;
        },
      );
      expect(deleted, isTrue);
      final rows = await db.select(db.localTransactions).get();
      expect(rows, hasLength(1));
      expect(rows.single.id, 'a');
      expect(rows.single.amountPaise, 20000);
      expect(await db.select(db.localOutbox).get(), hasLength(2));
      expect(await db.select(db.migrationRuns).get(), hasLength(1));
    },
  );

  test(
    'malformed legacy data does not delete data or mark migration complete',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      var deleted = false;
      for (final raw in [
        'broken json',
        '{}',
        jsonEncode({
          'expenses': [expense('a', 12.345)],
          'pending_operations': [],
        }),
      ]) {
        await expectLater(
          LegacyExpenseMigrator(db).migrate(
            readLegacy: () async => raw,
            deleteLegacy: () async {
              deleted = true;
            },
          ),
          throwsA(isA<LegacyMigrationException>()),
        );
      }
      expect(deleted, isFalse);
      expect(await db.select(db.migrationRuns).get(), isEmpty);
      expect(await db.select(db.localTransactions).get(), isEmpty);
    },
  );

  test(
    'failed SQL import rolls back records and marker, then retries',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.customStatement(
        '''CREATE TRIGGER reject_outbox BEFORE INSERT ON local_outbox
      BEGIN SELECT RAISE(ABORT, 'simulated disk failure'); END''',
      );
      final raw = jsonEncode({
        'expenses': [expense('a', 50)],
        'pending_operations': [
          {
            'id': 'op',
            'expense_id': 'a',
            'type': 'upsert',
            'queued_at': '2026-09-05T12:00:00',
            'expense': expense('a', 50),
          },
        ],
      });
      var deleted = false;
      Future<void> migrate() => LegacyExpenseMigrator(db).migrate(
        readLegacy: () async => raw,
        deleteLegacy: () async {
          deleted = true;
        },
      );
      await expectLater(migrate(), throwsA(anything));
      expect(await db.select(db.localTransactions).get(), isEmpty);
      expect(await db.select(db.migrationRuns).get(), isEmpty);
      expect(deleted, isFalse);
      await db.customStatement('DROP TRIGGER reject_outbox');
      await migrate();
      expect(deleted, isTrue);
      expect(await db.select(db.localOutbox).get(), hasLength(1));
    },
  );

  test(
    'encrypted file survives reopen and rejects missing or wrong key',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'expenseai_cipher_test_',
      );
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/ledger.sqlite');
      final key = List.filled(64, 'a').join();
      var db = AppDatabase(AppDatabase.encryptedExecutor(file, key));
      await LegacyExpenseMigrator(db).migrate(
        readLegacy: () async => jsonEncode({
          'expenses': [expense('private', 125)],
          'pending_operations': [],
        }),
        deleteLegacy: () async {},
      );
      await db.close();
      expect(
        utf8.decode(await file.readAsBytes(), allowMalformed: true),
        isNot(contains('Lunch')),
      );
      db = AppDatabase(AppDatabase.encryptedExecutor(file, key));
      expect(
        (await db.select(db.localTransactions).get()).single.id,
        'private',
      );
      await db.close();
      final wrong = AppDatabase(
        AppDatabase.encryptedExecutor(file, List.filled(64, 'b').join()),
      );
      await expectLater(
        wrong.select(wrong.localTransactions).get(),
        throwsA(anything),
      );
      await wrong.close();
      final noKey = AppDatabase(NativeDatabase(file));
      await expectLater(
        noKey.select(noKey.localTransactions).get(),
        throwsA(anything),
      );
      await noKey.close();
    },
  );
}
