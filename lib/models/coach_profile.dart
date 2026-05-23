// ── filename: lib/models/coach_profile.dart ──

class CoachProfile {
  final String id;
  final String userId;
  final double? monthlyIncome;
  final double? foodEstimate;
  final double? transportEstimate;
  final double? entertainmentEstimate;
  final bool upgradedToActual;
  final DateTime createdAt;
  final int salaryDay;

  CoachProfile({
    required this.id,
    required this.userId,
    this.monthlyIncome,
    this.foodEstimate,
    this.transportEstimate,
    this.entertainmentEstimate,
    this.upgradedToActual = false,
    required this.createdAt,
    this.salaryDay = 31,
  });

  factory CoachProfile.fromJson(Map<String, dynamic> json) {
    return CoachProfile(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      monthlyIncome: json['monthly_income'] != null
          ? (json['monthly_income'] as num).toDouble()
          : null,
      foodEstimate: json['food_estimate'] != null
          ? (json['food_estimate'] as num).toDouble()
          : null,
      transportEstimate: json['transport_estimate'] != null
          ? (json['transport_estimate'] as num).toDouble()
          : null,
      entertainmentEstimate: json['entertainment_estimate'] != null
          ? (json['entertainment_estimate'] as num).toDouble()
          : null,
      upgradedToActual: json['upgraded_to_actual'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      salaryDay: json['salary_day'] as int? ?? 31,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'monthly_income': monthlyIncome,
      'food_estimate': foodEstimate,
      'transport_estimate': transportEstimate,
      'entertainment_estimate': entertainmentEstimate,
      'upgraded_to_actual': upgradedToActual,
      'created_at': createdAt.toIso8601String(),
      'salary_day': salaryDay,
    };
  }

  CoachProfile copyWith({
    String? id,
    String? userId,
    double? monthlyIncome,
    double? foodEstimate,
    double? transportEstimate,
    double? entertainmentEstimate,
    bool? upgradedToActual,
    DateTime? createdAt,
    int? salaryDay,
  }) {
    return CoachProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      foodEstimate: foodEstimate ?? this.foodEstimate,
      transportEstimate: transportEstimate ?? this.transportEstimate,
      entertainmentEstimate:
          entertainmentEstimate ?? this.entertainmentEstimate,
      upgradedToActual: upgradedToActual ?? this.upgradedToActual,
      createdAt: createdAt ?? this.createdAt,
      salaryDay: salaryDay ?? this.salaryDay,
    );
  }
}
