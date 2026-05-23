/// Monthly spending limit for a category
class Budget {
  final String id;
  final String userId;
  final String category; // ExpenseCategory.name
  final double amount;
  final int month;
  final int year;
  final DateTime createdAt;

  Budget({
    required this.id,
    required this.userId,
    required this.category,
    required this.amount,
    required this.month,
    required this.year,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        category: json['category'] as String,
        amount: (json['amount'] as num).toDouble(),
        month: json['month'] as int,
        year: json['year'] as int,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'category': category,
        'amount': amount,
        'month': month,
        'year': year,
      };
}
