import 'dart:convert';

enum WalletType { cash, bankAccount, debitCard, creditCard }

class Wallet {
  final String id;
  final String name;
  final WalletType type;
  final double openingBalance;
  final String icon;
  final String? userId;

  final double? creditLimit;
  final double? outstandingBalance;
  final int? billingDate;

  const Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalance,
    required this.icon,
    this.userId,
    this.creditLimit,
    this.outstandingBalance,
    this.billingDate,
  });

  double get availableCredit =>
      (creditLimit ?? 0.0) - (outstandingBalance ?? 0.0);

  Wallet copyWith({
    String? id,
    String? name,
    WalletType? type,
    double? openingBalance,
    String? icon,
    String? userId,
    double? creditLimit,
    double? outstandingBalance,
    int? billingDate,
  }) {
    return Wallet(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      openingBalance: openingBalance ?? this.openingBalance,
      icon: icon ?? this.icon,
      userId: userId ?? this.userId,
      creditLimit: creditLimit ?? this.creditLimit,
      outstandingBalance: outstandingBalance ?? this.outstandingBalance,
      billingDate: billingDate ?? this.billingDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'openingBalance': openingBalance,
      'icon': icon,
      'userId': userId,
      'creditLimit': creditLimit,
      'outstandingBalance': outstandingBalance,
      'billingDate': billingDate,
    };
  }

  factory Wallet.fromMap(Map<String, dynamic> map) {
    WalletType type = WalletType.cash;
    try {
      type = WalletType.values.byName(map['type'] as String);
    } catch (_) {}

    return Wallet(
      id: map['id'] as String,
      name: map['name'] as String,
      type: type,
      openingBalance: (map['openingBalance'] as num).toDouble(),
      icon: map['icon'] as String,
      userId: map['userId'] as String?,
      creditLimit: map['creditLimit'] != null
          ? (map['creditLimit'] as num).toDouble()
          : null,
      outstandingBalance: map['outstandingBalance'] != null
          ? (map['outstandingBalance'] as num).toDouble()
          : null,
      billingDate: map['billingDate'] as int?,
    );
  }

  String toJson() => json.encode(toMap());

  factory Wallet.fromJson(String source) =>
      Wallet.fromMap(json.decode(source) as Map<String, dynamic>);
}
