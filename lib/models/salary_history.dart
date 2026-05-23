class SalaryHistory {
  final String id;
  final String userId;
  final double amount;
  final int month;
  final int year;
  final DateTime detectedAt;

  const SalaryHistory({
    required this.id,
    required this.userId,
    required this.amount,
    required this.month,
    required this.year,
    required this.detectedAt,
  });

  String get monthYearLabel {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[month - 1]} $year';
  }

  factory SalaryHistory.fromJson(Map<String, dynamic> json) {
    return SalaryHistory(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      month: json['month'] as int,
      year: json['year'] as int,
      detectedAt: DateTime.parse(json['detected_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'amount': amount,
        'month': month,
        'year': year,
      };
}
