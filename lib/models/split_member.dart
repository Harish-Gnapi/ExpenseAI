import 'package:uuid/uuid.dart';

class SplitMember {
  final String id;
  final String name;
  final String? upiId;
  final String? phone;

  SplitMember({
    String? id,
    required this.name,
    this.upiId,
    this.phone,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'upi_id': upiId,
      'phone': phone,
    };
  }

  factory SplitMember.fromMap(Map<String, dynamic> map) {
    return SplitMember(
      id: map['id'],
      name: map['name'],
      upiId: map['upi_id'],
      phone: map['phone'],
    );
  }
}
