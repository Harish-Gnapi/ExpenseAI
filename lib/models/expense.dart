import 'category.dart';

enum ExpenseSource { manual, notification, receipt }

enum ExpenseReviewStatus { confirmed, needsReview }

/// Expense data model
class Expense {
  final int revision;
  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? notes;
  final DateTime createdAt;
  final ExpenseSource source;
  final ExpenseReviewStatus reviewStatus;

  /// Merchant name extracted from auto-detected notifications.
  /// Null for manually entered expenses.
  final String? merchant;

  /// Non-null when a custom category (not from ExpenseCategory enum) is used.
  /// [category] will be [ExpenseCategory.other] in that case.
  final String? customCategoryId;

  Expense({
    this.revision = 0,
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.notes,
    DateTime? createdAt,
    this.merchant,
    this.customCategoryId,
    this.source = ExpenseSource.manual,
    this.reviewStatus = ExpenseReviewStatus.confirmed,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      revision: (json['revision'] as num?)?.toInt() ?? 0,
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
      source: _sourceFromJson(json),
      reviewStatus: _reviewStatusFromJson(json),
    );
  }

  static ExpenseSource _sourceFromJson(Map<String, dynamic> json) {
    final value = json['source'] as String?;
    if (value != null) {
      return ExpenseSource.values.firstWhere(
        (source) => source.name == value,
        orElse: () => ExpenseSource.manual,
      );
    }
    return json['notes'] == 'Auto-detected from notification'
        ? ExpenseSource.notification
        : ExpenseSource.manual;
  }

  static ExpenseReviewStatus _reviewStatusFromJson(Map<String, dynamic> json) {
    final value = json['review_status'] as String?;
    if (value == null) {
      final isUncertainNotification =
          _sourceFromJson(json) == ExpenseSource.notification &&
          ((json['merchant'] as String?)?.toLowerCase() == 'unknown' ||
              json['category'] == ExpenseCategory.other.name);
      return isUncertainNotification
          ? ExpenseReviewStatus.needsReview
          : ExpenseReviewStatus.confirmed;
    }
    return ExpenseReviewStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => ExpenseReviewStatus.confirmed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'revision': revision,
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': date.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'merchant': merchant,
      'custom_category_id': customCategoryId,
      'source': source.name,
      'review_status': reviewStatus.name,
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
    ExpenseSource? source,
    ExpenseReviewStatus? reviewStatus,
  }) {
    return Expense(
      revision: revision,
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      merchant: merchant ?? this.merchant,
      customCategoryId: clearCustomCategory
          ? null
          : (customCategoryId ?? this.customCategoryId),
      source: source ?? this.source,
      reviewStatus: reviewStatus ?? this.reviewStatus,
    );
  }

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount, category: ${category.name})';
}
