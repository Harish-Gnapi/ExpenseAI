// ── filename: lib/models/group.dart ──
import 'package:uuid/uuid.dart';
import 'split_member.dart';

class Group {
  final String id;
  final String name;
  final String? description;
  final String createdByUserId;
  final List<SplitMember> members;
  final DateTime createdAt;
  final String? emoji; // e.g. '🏕️', '🍕', '🏠'

  Group({
    String? id,
    required this.name,
    this.description,
    required this.createdByUserId,
    required this.members,
    DateTime? createdAt,
    this.emoji,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  bool isAdmin(String userId) => createdByUserId == userId;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'created_by_user_id': createdByUserId,
        'members': members.map((m) => m.toMap()).toList(),
        'created_at': createdAt.toIso8601String(),
        'emoji': emoji,
      };

  factory Group.fromMap(Map<String, dynamic> map) => Group(
        id: map['id'],
        name: map['name'],
        description: map['description'],
        createdByUserId: map['created_by_user_id'],
        members: (map['members'] as List)
            .map((m) => SplitMember.fromMap(Map<String, dynamic>.from(m)))
            .toList(),
        createdAt: DateTime.parse(map['created_at']),
        emoji: map['emoji'],
      );

  Group copyWith({
    String? name,
    String? description,
    List<SplitMember>? members,
    String? emoji,
  }) =>
      Group(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        createdByUserId: createdByUserId,
        members: members ?? this.members,
        createdAt: createdAt,
        emoji: emoji ?? this.emoji,
      );
}
