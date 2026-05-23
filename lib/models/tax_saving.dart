class TaxSaving {
  final String id;
  final String userId;
  final String type; // PPF, ELSS, Insurance, HomeLoanPrincipal, ELSS_SIP etc.
  final double amount;
  final String financialYear; // e.g. "2025-26"
  final DateTime date;
  final String? note;
  final DateTime createdAt;

  const TaxSaving({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.financialYear,
    required this.date,
    this.note,
    required this.createdAt,
  });

  static const double section80CLimit = 150000.0;

  static String currentFinancialYear() {
    final now = DateTime.now();
    final year = now.month >= 4 ? now.year : now.year - 1;
    return '$year-${(year + 1).toString().substring(2)}';
  }

  static const List<String> investmentTypes = [
    'PPF',
    'ELSS',
    'ELSS SIP',
    'Life Insurance',
    'Home Loan Principal',
    'NSC',
    'Tax Saver FD',
    'NPS',
    'ULIP',
    'SSY',
  ];

  factory TaxSaving.fromJson(Map<String, dynamic> json) {
    return TaxSaving(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      financialYear: json['financial_year'] as String,
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'type': type,
        'amount': amount,
        'financial_year': financialYear,
        'date': date.toIso8601String().split('T').first,
        'note': note,
      };
}
