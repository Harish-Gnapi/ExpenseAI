// ── filename: lib/models/coach_goal.dart ──

class CoachGoal {
  final String id;
  final String userId;
  final String goalName;
  final double targetAmount;
  final DateTime deadline;
  final double? monthlySavingsTarget;
  final int currentStreak;
  final DateTime? lastStreakCheckedAt;
  final String? dataSource; // 'actual' | 'partial' | 'self_reported'
  final DateTime createdAt;

  CoachGoal({
    required this.id,
    required this.userId,
    required this.goalName,
    required this.targetAmount,
    required this.deadline,
    this.monthlySavingsTarget,
    this.currentStreak = 0,
    this.lastStreakCheckedAt,
    this.dataSource,
    required this.createdAt,
  });

  factory CoachGoal.fromJson(Map<String, dynamic> json) {
    return CoachGoal(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      goalName: json['goal_name'] as String,
      targetAmount: (json['target_amount'] as num).toDouble(),
      deadline: DateTime.parse(json['deadline'] as String),
      monthlySavingsTarget: json['monthly_savings_target'] != null
          ? (json['monthly_savings_target'] as num).toDouble()
          : null,
      currentStreak: json['current_streak'] as int? ?? 0,
      lastStreakCheckedAt: json['last_streak_checked_at'] != null
          ? DateTime.parse(json['last_streak_checked_at'] as String)
          : null,
      dataSource: json['data_source'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'goal_name': goalName,
      'target_amount': targetAmount,
      'deadline': '${deadline.year}-${_p(deadline.month)}-${_p(deadline.day)}',
      'monthly_savings_target': monthlySavingsTarget,
      'current_streak': currentStreak,
      'last_streak_checked_at': lastStreakCheckedAt?.toIso8601String(),
      'data_source': dataSource,
      'created_at': createdAt.toIso8601String(),
    };
  }

  CoachGoal copyWith({
    String? id,
    String? userId,
    String? goalName,
    double? targetAmount,
    DateTime? deadline,
    double? monthlySavingsTarget,
    int? currentStreak,
    DateTime? lastStreakCheckedAt,
    String? dataSource,
    DateTime? createdAt,
  }) {
    return CoachGoal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      goalName: goalName ?? this.goalName,
      targetAmount: targetAmount ?? this.targetAmount,
      deadline: deadline ?? this.deadline,
      monthlySavingsTarget: monthlySavingsTarget ?? this.monthlySavingsTarget,
      currentStreak: currentStreak ?? this.currentStreak,
      lastStreakCheckedAt: lastStreakCheckedAt ?? this.lastStreakCheckedAt,
      dataSource: dataSource ?? this.dataSource,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static String _p(int n) => n.toString().padLeft(2, '0');
}
