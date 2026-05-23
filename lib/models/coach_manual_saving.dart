// ── filename: lib/models/coach_manual_saving.dart ──

class CoachManualSaving {
  final String id;
  final String userId;
  final String goalId;
  final double amount;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  const CoachManualSaving({
    required this.id,
    required this.userId,
    required this.goalId,
    required this.amount,
    this.note,
    required this.date,
    required this.createdAt,
  });

  factory CoachManualSaving.fromJson(Map<String, dynamic> json) {
    return CoachManualSaving(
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
        'id': id,
        'user_id': userId,
        'goal_id': goalId,
        'amount': amount,
        'note': note,
        'date': '${date.year}-${_p(date.month)}-${_p(date.day)}',
        'created_at': createdAt.toIso8601String(),
      };

  CoachManualSaving copyWith({
    String? id,
    String? userId,
    String? goalId,
    double? amount,
    String? note,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return CoachManualSaving(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      goalId: goalId ?? this.goalId,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static String _p(int n) => n.toString().padLeft(2, '0');
}
