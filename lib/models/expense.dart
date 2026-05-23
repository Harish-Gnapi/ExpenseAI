import 'category.dart';

/// Expense data model
class Expense {
  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? notes;
  final DateTime createdAt;

  /// Merchant name extracted from auto-detected notifications.
  /// Null for manually entered expenses.
  final String? merchant;

  /// Non-null when a custom category (not from ExpenseCategory enum) is used.
  /// [category] will be [ExpenseCategory.other] in that case.
  final String? customCategoryId;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.notes,
    DateTime? createdAt,
    this.merchant,
    this.customCategoryId,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: ExpenseCategory.fromString(json['category'] as String),
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      merchant: json['merchant'] as String?,
      customCategoryId: json['custom_category_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': date.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'merchant': merchant,
      'custom_category_id': customCategoryId,
    };
  }

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? notes,
    String? merchant,
    String? customCategoryId,
    bool clearCustomCategory = false,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      merchant: merchant ?? this.merchant,
      customCategoryId:
          clearCustomCategory ? null : (customCategoryId ?? this.customCategoryId),
    );
  }

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount, category: ${category.name})';
}
