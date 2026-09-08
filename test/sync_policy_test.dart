import 'dart:async';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:expense_tracker/data/expense_repository.dart';
import 'package:expense_tracker/data/local/app_database.dart';
import 'package:expense_tracker/domain/sync/retry_policy.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/models/category.dart';

void main() {
  test(
    'retry budget distinguishes offline, auth, conflicts and permanent errors',
    () {
      expect(
        classifySyncFailure(const SocketException('offline'), 4).consumeAttempt,
        false,
      );
      expect(
        classifySyncFailure(const AuthException('expired'), 4).status,
        'auth',
      );
      expect(
        classifySyncFailure(
          const PostgrestException(message: 'conflict', code: 'P0001'),
          0,
        ).status,
        'conflict',
      );
      expect(
        classifySyncFailure(
          const PostgrestException(message: 'forbidden', code: '42501'),
          0,
        ).status,
        'attention',
      );
      expect(
        classifySyncFailure(TimeoutException('timeout'), 4).status,
        'attention',
      );
    },
  );
  test(
    'blocked entity does not prevent unrelated delivery; expected revision is frozen',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = ExpenseRepository('a', db);
      addTearDown(repo.close);
      Expense e(String id) => Expense(
        id: id,
        title: 'Test',
        amount: 1,
        category: ExpenseCategory.food,
        date: DateTime.now(),
      );
      await repo.save(e('a'));
      await repo.save(e('b'));
      final now = DateTime.now().toUtc();
      final first = (await repo.nextReady(now))!;
      expect(await repo.prepare(first), 0);
      await repo.recordFailure(
        first,
        const PostgrestException(message: 'forbidden', code: '42501'),
        now,
      );
      expect((await repo.nextReady(now))!.expenseId, 'b');
      expect(await repo.attentionCount(), 1);
      await repo.retryPending();
      expect((await repo.nextReady(now))!.expenseId, 'a');
      expect(await repo.prepare((await repo.nextReady(now))!), 0);
    },
  );
  test('native replay creates one ledger record and one operation', () async {
    final repo = ExpenseRepository('a', AppDatabase(NativeDatabase.memory()));
    addTearDown(repo.close);
    final expense = Expense(
      id: 'first',
      title: 'Test',
      amount: 1,
      category: ExpenseCategory.food,
      date: DateTime.now(),
    );
    await repo.capture(expense, 'event');
    await repo.capture(expense.copyWith(id: 'second'), 'event');
    expect((await repo.read()).expenses, hasLength(1));
    expect((await repo.read()).pendingOperations, hasLength(1));
  });
}
