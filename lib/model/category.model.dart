import 'dart:convert';

class Category {
  final String id;
  final String title;
  final String description;
  final String icon;
  final bool isDefault;
  final String type;
  final String? userId;
  final DateTime? deletedAt;

  const Category({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.isDefault = false,
    required this.type,
    this.userId,
    this.deletedAt,
  });

  Category copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    bool? isDefault,
    String? type,
    String? userId,
    DateTime? deletedAt,
  }) {
    return Category(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      isDefault: isDefault ?? this.isDefault,
      type: type ?? this.type,
      userId: userId ?? this.userId,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'isDefault': isDefault,
      'type': type,
      'userId': userId,
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      icon: map['icon'] as String,
      isDefault: (map['isDefault'] as bool?) ?? false,
      type: (map['type'] as String?) ?? 'expense',
      userId: map['userId'] as String?,
      deletedAt: map['deletedAt'] != null ? DateTime.tryParse(map['deletedAt'] as String) : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory Category.fromJson(String source) =>
      Category.fromMap(json.decode(source) as Map<String, dynamic>);
}
