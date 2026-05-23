class GoalContribution {
  final String id;
  final String userId;
  final String goalId;
  final double amount;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  const GoalContribution({
    required this.id,
    required this.userId,
    required this.goalId,
    required this.amount,
    this.note,
    required this.date,
    required this.createdAt,
  });

  factory GoalContribution.fromJson(Map<String, dynamic> json) {
    return GoalContribution(
      id: json['id'].toString(),
      userId: json['user_id'] as String,
      goalId: json['goal_id'].toString(),
      amount: (json['amount'] as num).toDouble(),
      note: json['note'] as String?,
      date: DateTime.parse(json['date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'goal_id': goalId,
        'amount': amount,
        'note': note,
        'date': date.toIso8601String().split('T').first,
      };
}
