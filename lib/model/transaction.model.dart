import 'dart:convert';

enum TransactionType { income, expense, transfer, refund }

enum TransactionStatus { completed, pending, failed, cancelled, refunded }

class Transaction {
  final String id;
  final double amount;
  final TransactionType type;
  final TransactionStatus status;
  final String? description;
  final DateTime dateTime;
  final String? userId;

  final String walletId;
  final String? toWalletId;

  final String? categoryId;

  final String? upiDetailsId;
  final String? linkedTransactionId;
  final bool? adjustment;

  const Transaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.status,
    this.description,
    required this.dateTime,
    this.userId,
    required this.walletId,
    this.toWalletId,
    this.categoryId,
    this.upiDetailsId,
    this.linkedTransactionId,
    this.adjustment,
  }) : assert(
         type != TransactionType.transfer || toWalletId != null,
         'toWalletId must be provided for transfer transactions',
       ),
       assert(
         type != TransactionType.refund || linkedTransactionId != null,
         'refundedTransactionId must be provided for refund transactions',
       );

  Transaction copyWith({
    String? id,
    double? amount,
    TransactionType? type,
    TransactionStatus? status,
    String? description,
    DateTime? dateTime,
    String? userId,
    String? walletId,
    String? toWalletId,
    String? categoryId,
    String? upiDetailsId,
    String? linkedTransactionId,
    bool? adjustment,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      status: status ?? this.status,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      userId: userId ?? this.userId,
      walletId: walletId ?? this.walletId,
      toWalletId: toWalletId ?? this.toWalletId,
      categoryId: categoryId ?? this.categoryId,
      upiDetailsId: upiDetailsId ?? this.upiDetailsId,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      adjustment: adjustment ?? this.adjustment,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'type': type.name,
      'status': status.name,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'userId': userId,
      'walletId': walletId,
      'toWalletId': toWalletId,
      'categoryId': categoryId,
      'upiDetailsId': upiDetailsId,
      'linkedTransactionId': linkedTransactionId,
      'adjustment': adjustment,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values.byName(map['type'] as String),
      status: TransactionStatus.values.byName(map['status'] as String),
      description: map['description'] as String?,
      dateTime: DateTime.parse(map['dateTime'] as String),
      userId: map['userId'] as String?,
      walletId: map['walletId'] as String,
      toWalletId: map['toWalletId'] as String?,
      categoryId: map['categoryId'] as String?,
      upiDetailsId: map['upiDetailsId'] as String?,
      linkedTransactionId: map['linkedTransactionId'] as String?,
      adjustment: map['adjustment'] as bool?,
    );
  }

  String toJson() => json.encode(toMap());

  factory Transaction.fromJson(String source) =>
      Transaction.fromMap(json.decode(source) as Map<String, dynamic>);
}
