class Emi {
  final String id;
  final String userId;
  final String name;
  final String? lender;
  final double monthlyAmount;
  final int totalMonths;
  final int paidMonths;
  final DateTime startDate;
  final bool active;
  final DateTime createdAt;

  const Emi({
    required this.id,
    required this.userId,
    required this.name,
    this.lender,
    required this.monthlyAmount,
    required this.totalMonths,
    required this.paidMonths,
    required this.startDate,
    this.active = true,
    required this.createdAt,
  });

  int get remainingMonths => (totalMonths - paidMonths).clamp(0, totalMonths);
  double get progressPercent =>
      totalMonths <= 0 ? 0 : (paidMonths / totalMonths).clamp(0.0, 1.0);
  double get totalAmount => monthlyAmount * totalMonths;
  double get paidAmount => monthlyAmount * paidMonths;
  double get remainingAmount => monthlyAmount * remainingMonths;
  DateTime get endDate =>
      DateTime(startDate.year, startDate.month + totalMonths, startDate.day);

  factory Emi.fromJson(Map<String, dynamic> json) {
    return Emi(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      lender: json['lender'] as String?,
      monthlyAmount: (json['monthly_amount'] as num).toDouble(),
      totalMonths: json['total_months'] as int,
      paidMonths: json['paid_months'] as int? ?? 0,
      startDate: DateTime.parse(json['start_date'] as String),
      active: json['active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'name': name,
        'lender': lender,
        'monthly_amount': monthlyAmount,
        'total_months': totalMonths,
        'paid_months': paidMonths,
        'start_date': startDate.toIso8601String().split('T').first,
        'active': active,
      };

  Emi copyWith({
    String? name,
    String? lender,
    double? monthlyAmount,
    int? totalMonths,
    int? paidMonths,
    DateTime? startDate,
    bool? active,
  }) {
    return Emi(
      id: id,
      userId: userId,
      name: name ?? this.name,
      lender: lender ?? this.lender,
      monthlyAmount: monthlyAmount ?? this.monthlyAmount,
      totalMonths: totalMonths ?? this.totalMonths,
      paidMonths: paidMonths ?? this.paidMonths,
      startDate: startDate ?? this.startDate,
      active: active ?? this.active,
      createdAt: createdAt,
    );
  }
}
