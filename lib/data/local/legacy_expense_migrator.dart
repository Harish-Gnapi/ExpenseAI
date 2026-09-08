import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../models/expense.dart';
import '../../services/expense_local_store.dart';
import 'app_database.dart';

class LegacyMigrationException implements Exception {
  const LegacyMigrationException();
  @override
  String toString() => 'Existing records could not be migrated safely.';
}

int expenseAmountPaise(double amount) {
  if (!amount.isFinite || amount.abs() > 90071992547409) {
    throw const LegacyMigrationException();
  }
  final scaled = amount * 100;
  if ((scaled - scaled.round()).abs() > 0.000001) {
    throw const LegacyMigrationException();
  }
  return scaled.round();
}

/// Caller serializes startup and blocks all writes until this finishes.
/// Cleanup can fail independently; the committed marker makes retries safe.
class LegacyExpenseMigrator {
  LegacyExpenseMigrator(this.database);
  final AppDatabase database;
  static const version = 'shared_prefs_v1';

  Future<void> migrate({
    required Future<String?> Function() readLegacy,
    required Future<void> Function() deleteLegacy,
  }) async {
    final completed = await (database.select(
      database.migrationRuns,
    )..where((row) => row.version.equals(version))).getSingleOrNull();
    if (completed != null) {
      await deleteLegacy();
      return;
    }
    final raw = await readLegacy();
    final expenses = <String, Expense>{};
    final operations = <ExpenseSyncOperation>[];
    try {
      if (raw != null) {
        final root = jsonDecode(raw) as Map<String, dynamic>;
        // An incomplete envelope is not an empty ledger.
        for (final value in root['expenses'] as List) {
          final json = Map<String, dynamic>.from(value as Map);
          if (json['created_at'] == null) {
            throw const LegacyMigrationException();
          }
          final expense = Expense.fromJson(json);
          expenseAmountPaise(expense.amount);
          if (expense.id.isEmpty || expenses.containsKey(expense.id)) {
            throw const LegacyMigrationException();
          }
          expenses[expense.id] = expense;
        }
        final ids = <String>{};
        for (final value in root['pending_operations'] as List) {
          final operationJson = Map<String, dynamic>.from(value as Map);
          final nested = operationJson['expense'];
          if (nested is Map && nested['created_at'] == null) {
            throw const LegacyMigrationException();
          }
          final operation = ExpenseSyncOperation.fromJson(operationJson);
          if (operation.id.isEmpty ||
              operation.expenseId.isEmpty ||
              !ids.add(operation.id)) {
            throw const LegacyMigrationException();
          }
          if (operation.type == ExpenseSyncOperationType.upsert) {
            final expense = operation.expense;
            if (expense == null || expense.id != operation.expenseId) {
              throw const LegacyMigrationException();
            }
            expenseAmountPaise(expense.amount);
            expenses[expense.id] = expense;
          } else {
            expenses.remove(operation.expenseId);
          }
          operations.add(operation);
        }
      }
    } catch (_) {
      throw const LegacyMigrationException();
    }

    await database.transaction(() async {
      // Never overlay an unexplained partial database.
      if ((await database.select(database.localTransactions).get())
              .isNotEmpty ||
          (await database.select(database.localOutbox).get()).isNotEmpty) {
        throw const LegacyMigrationException();
      }
      for (final expense in expenses.values) {
        await database
            .into(database.localTransactions)
            .insert(
              LocalTransactionsCompanion.insert(
                id: expense.id,
                amountPaise: expenseAmountPaise(expense.amount),
                payload: jsonEncode(expense.toJson()),
              ),
            );
      }
      for (var index = 0; index < operations.length; index++) {
        final operation = operations[index];
        await database
            .into(database.localOutbox)
            .insert(
              LocalOutboxCompanion.insert(
                id: operation.id,
                expenseId: operation.expenseId,
                payload: jsonEncode(operation.toJson()),
                sequence: index,
              ),
            );
      }
      final rows = await database.select(database.localTransactions).get();
      final queue = await database.select(database.localOutbox).get();
      if (rows.length != expenses.length ||
          queue.length != operations.length ||
          rows.any(
            (row) =>
                row.payload != jsonEncode(expenses[row.id]!.toJson()) ||
                row.amountPaise != expenseAmountPaise(expenses[row.id]!.amount),
          ) ||
          queue.any(
            (row) =>
                row.payload != jsonEncode(operations[row.sequence].toJson()),
          )) {
        throw const LegacyMigrationException();
      }
      await database
          .into(database.migrationRuns)
          .insert(
            MigrationRunsCompanion.insert(
              version: version,
              sourceDigest: sha256.convert(utf8.encode(raw ?? '')).toString(),
              transactionCount: rows.length,
              operationCount: queue.length,
              completedAt: DateTime.now().toUtc(),
            ),
          );
    });
    // Read back after commit before removing the only legacy copy.
    final marker = await (database.select(
      database.migrationRuns,
    )..where((row) => row.version.equals(version))).getSingle();
    if (marker.transactionCount != expenses.length ||
        marker.operationCount != operations.length) {
      throw const LegacyMigrationException();
    }
    final persistedRows = await database
        .select(database.localTransactions)
        .get();
    final persistedQueue = await database.select(database.localOutbox).get();
    if (persistedRows.length != expenses.length ||
        persistedQueue.length != operations.length ||
        persistedRows.any(
          (row) => row.payload != jsonEncode(expenses[row.id]!.toJson()),
        ) ||
        persistedQueue.any(
          (row) => row.payload != jsonEncode(operations[row.sequence].toJson()),
        )) {
      throw const LegacyMigrationException();
    }
    await deleteLegacy();
  }
}
