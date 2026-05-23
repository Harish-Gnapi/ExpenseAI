import 'package:uuid/uuid.dart';
import '../models/expense.dart';
import '../models/category.dart';
import 'supabase_service.dart';

/// Expense CRUD via Supabase
class ExpenseService {
  static const _uuid = Uuid();

  String? get _userId => SupabaseService.client.auth.currentUser?.id;

  // ── Read ─────────────────────────────────────────────────────────────────

  Future<List<Expense>> getExpenses() async {
    final userId = _userId;
    if (userId == null) return [];
    try {
      final res = await SupabaseService.client
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);
      return res.map((e) => Expense.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  // ── Create ───────────────────────────────────────────────────────────────

  Future<Expense> addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
    String? id,
    String? notes,
    String? customCategoryId,
    String? merchant,
  }) async {
    final userId = _userId!;
    final expenseId = id ?? _uuid.v4();

    await SupabaseService.client.from('transactions').insert({
      'id': expenseId,
      'user_id': userId,
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': '${date.year}-${_p(date.month)}-${_p(date.day)}',
      'notes': notes,
      'custom_category_id': customCategoryId,
      'merchant': merchant,
    }).timeout(const Duration(seconds: 5));

    return Expense(
      id: expenseId,
      title: title,
      amount: amount,
      category: category,
      date: date,
      notes: notes,
      customCategoryId: customCategoryId,
      merchant: merchant,
    );
  }

  // ── Update ───────────────────────────────────────────────────────────────

  Future<void> updateExpense(Expense expense) async {
    await SupabaseService.client.from('transactions').update({
      'title': expense.title,
      'amount': expense.amount,
      'category': expense.category.name,
      'date': '${expense.date.year}-${_p(expense.date.month)}-${_p(expense.date.day)}',
      'notes': expense.notes,
      'custom_category_id': expense.customCategoryId,
      'merchant': expense.merchant,
    }).eq('id', expense.id).timeout(const Duration(seconds: 5));
  }

  // ── Delete ───────────────────────────────────────────────────────────────

  Future<void> deleteExpense(String id) async {
    await SupabaseService.client
        .from('transactions')
        .delete()
        .eq('id', id)
        .timeout(const Duration(seconds: 5));
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  static String _p(int n) => n.toString().padLeft(2, '0');
}
