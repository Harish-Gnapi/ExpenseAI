class FinancialGoal {
  final String id;
  final String userId;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final DateTime deadline;
  final String iconName;   // material icon name stored as string
  final String colorHex;  // e.g. "7C3AED"
  final bool isCompleted;
  final DateTime createdAt;
  final String frequency; // 'weekly' or 'monthly'

  const FinancialGoal({
    required this.id,
    required this.userId,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.deadline,
    required this.iconName,
    required this.colorHex,
    this.isCompleted = false,
    required this.createdAt,
    this.frequency = 'monthly',
  });

  double get progressPercent =>
      targetAmount <= 0 ? 0 : (currentAmount / targetAmount).clamp(0.0, 1.0);

  bool get isOverdue => !isCompleted && DateTime.now().isAfter(deadline);

  int get daysRemaining => deadline.difference(DateTime.now()).inDays;

  double get remainingAmount =>
      (targetAmount - currentAmount).clamp(0.0, double.infinity);

  factory FinancialGoal.fromJson(Map<String, dynamic> json) {
    return FinancialGoal(
      id: json['id'].toString(),
      userId: json['user_id'] as String,
      title: json['title'] as String,
      targetAmount: ((json['target'] ?? json['target_amount'] ?? 0.0) as num).toDouble(),
      currentAmount: (json['current_amount'] as num?)?.toDouble() ?? 0.0,
      deadline: DateTime.parse(json['deadline'] as String),
      iconName: json['icon_name'] as String? ?? 'savings',
      colorHex: json['color_hex'] as String? ?? '7C3AED',
      isCompleted: json['is_completed'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      frequency: json['frequency'] as String? ?? 'monthly',
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'title': title,
        'target': targetAmount,
        'current_amount': currentAmount,
        'deadline': deadline.toIso8601String().split('T').first,
        'icon_name': iconName,
        'color_hex': colorHex,
        'is_completed': isCompleted,
        'frequency': frequency,
      };

  FinancialGoal copyWith({
    String? title,
    double? targetAmount,
    double? currentAmount,
    DateTime? deadline,
    String? iconName,
    String? colorHex,
    bool? isCompleted,
    String? frequency,
  }) {
    return FinancialGoal(
      id: id,
      userId: userId,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      deadline: deadline ?? this.deadline,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      frequency: frequency ?? this.frequency,
    );
  }
}
