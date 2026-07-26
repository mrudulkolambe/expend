import 'dart:convert';

class AppConfig {
  final String? user;
  final String? deviceModel;
  final String? osVersion;
  final String? appVersion;
  final bool isOnboarded;
  final bool isFirstTimeCategoriesVisitor;

  const AppConfig({
    this.user,
    this.deviceModel,
    this.osVersion,
    this.appVersion,
    this.isOnboarded = false,
    this.isFirstTimeCategoriesVisitor = true,
  });

  AppConfig copyWith({
    String? user,
    String? deviceModel,
    String? osVersion,
    String? appVersion,
    bool? isOnboarded,
    bool? isFirstTimeCategoriesVisitor,
  }) {
    return AppConfig(
      user: user ?? this.user,
      deviceModel: deviceModel ?? this.deviceModel,
      osVersion: osVersion ?? this.osVersion,
      appVersion: appVersion ?? this.appVersion,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      isFirstTimeCategoriesVisitor:
          isFirstTimeCategoriesVisitor ?? this.isFirstTimeCategoriesVisitor,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user': user,
      'deviceModel': deviceModel,
      'osVersion': osVersion,
      'appVersion': appVersion,
      'isOnboarded': isOnboarded,
      'isFirstTimeCategoriesVisitor': isFirstTimeCategoriesVisitor,
    };
  }

  factory AppConfig.fromMap(Map<String, dynamic> map) {
    return AppConfig(
      user: map['user'] as String?,
      deviceModel: map['deviceModel'] as String?,
      osVersion: map['osVersion'] as String?,
      appVersion: map['appVersion'] as String?,
      isOnboarded: (map['isOnboarded'] as bool?) ?? false,
      isFirstTimeCategoriesVisitor:
          (map['isFirstTimeCategoriesVisitor'] as bool?) ?? true,
    );
  }

  String toJson() => json.encode(toMap());

  factory AppConfig.fromJson(String source) =>
      AppConfig.fromMap(json.decode(source) as Map<String, dynamic>);
}
