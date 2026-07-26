import 'dart:convert';

class Participant {
  final String id;
  final String name;
  final String? upiId;
  final String? userId;

  const Participant({
    required this.id,
    required this.name,
    this.upiId,
    this.userId,
  });

  Participant copyWith({
    String? id,
    String? name,
    String? upiId,
    String? userId,
  }) {
    return Participant(
      id: id ?? this.id,
      name: name ?? this.name,
      upiId: upiId ?? this.upiId,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'upiId': upiId, 'userId': userId};
  }

  factory Participant.fromMap(Map<String, dynamic> map) {
    return Participant(
      id: map['id'] as String,
      name: map['name'] as String,
      upiId: map['upiId'] as String?,
      userId: map['userId'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory Participant.fromJson(String source) =>
      Participant.fromMap(json.decode(source) as Map<String, dynamic>);
}
