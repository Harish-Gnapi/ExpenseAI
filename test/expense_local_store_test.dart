import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/services/expense_local_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists the ledger and pending outbox across restarts', () async {
    final store = ExpenseLocalStore();
    final expense = Expense(
      id: 'expense-1',
      title: 'Metro card',
      amount: 750,
      category: ExpenseCategory.transport,
      date: DateTime(2026, 9, 5),
      createdAt: DateTime(2026, 9, 5, 9, 30),
      merchant: 'Namma Metro',
      source: ExpenseSource.notification,
      reviewStatus: ExpenseReviewStatus.needsReview,
    );
    final operation = ExpenseSyncOperation(
      id: 'operation-1',
      type: ExpenseSyncOperationType.upsert,
      expenseId: expense.id,
      expense: expense,
      queuedAt: DateTime(2026, 9, 5, 9, 31),
    );

    await store.save(
      userId: 'user-1',
      expenses: [expense],
      pendingOperations: [operation],
    );
    final restored = await ExpenseLocalStore().load('user-1');

    expect(restored.expenses, hasLength(1));
    expect(restored.expenses.single.id, expense.id);
    expect(restored.expenses.single.merchant, expense.merchant);
    expect(restored.expenses.single.source, ExpenseSource.notification);
    expect(
        restored.expenses.single.reviewStatus, ExpenseReviewStatus.needsReview);
    expect(restored.pendingOperations, hasLength(1));
    expect(restored.pendingOperations.single.type,
        ExpenseSyncOperationType.upsert);
    expect(restored.pendingOperations.single.expense?.amount, 750);
  });

  test('recognizes uncertain legacy auto-captured transactions', () {
    final expense = Expense.fromJson({
      'id': 'legacy-auto',
      'title': 'Unknown',
      'amount': 499,
      'category': 'other',
      'date': '2026-09-05',
      'notes': 'Auto-detected from notification',
      'merchant': 'Unknown',
    });

    expect(expense.source, ExpenseSource.notification);
    expect(expense.reviewStatus, ExpenseReviewStatus.needsReview);
  });

  test('keeps cached data isolated between signed-in users', () async {
    final store = ExpenseLocalStore();
    final expense = Expense(
      id: 'expense-1',
      title: 'Lunch',
      amount: 250,
      category: ExpenseCategory.food,
      date: DateTime(2026, 9, 5),
    );

    await store.save(
      userId: 'user-a',
      expenses: [expense],
      pendingOperations: const [],
    );

    expect((await store.load('user-a')).expenses, hasLength(1));
    expect((await store.load('user-b')).expenses, isEmpty);
  });
}
