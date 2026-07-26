import 'dart:convert';

class UpiAccount {
  final String id;
  final String name;
  final String payeeVpa;
  final String payeeName;
  final double? amount;
  final String? transactionNote;
  final String? rawUri;
  final String? transactionId;
  final String? participantId;

  const UpiAccount({
    required this.id,
    required this.name,
    required this.payeeVpa,
    required this.payeeName,
    this.amount,
    this.transactionNote,
    this.rawUri,
    this.transactionId,
    this.participantId,
  });

  UpiAccount copyWith({
    String? id,
    String? name,
    String? payeeVpa,
    String? payeeName,
    double? amount,
    String? transactionNote,
    String? rawUri,
    String? transactionId,
    String? participantId,
  }) {
    return UpiAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      payeeVpa: payeeVpa ?? this.payeeVpa,
      payeeName: payeeName ?? this.payeeName,
      amount: amount ?? this.amount,
      transactionNote: transactionNote ?? this.transactionNote,
      rawUri: rawUri ?? this.rawUri,
      transactionId: transactionId ?? this.transactionId,
      participantId: participantId ?? this.participantId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'payeeVpa': payeeVpa,
      'payeeName': payeeName,
      'amount': amount,
      'transactionNote': transactionNote,
      'rawUri': rawUri,
      'transactionId': transactionId,
      'participantId': participantId,
    };
  }

  factory UpiAccount.fromMap(Map<String, dynamic> map) {
    return UpiAccount(
      id: map['id'] as String,
      name: map['name'] as String,
      payeeVpa: map['payeeVpa'] as String,
      payeeName: map['payeeName'] as String,
      amount: map['amount'] != null ? (map['amount'] as num).toDouble() : null,
      transactionNote: map['transactionNote'] as String?,
      rawUri: map['rawUri'] as String?,
      transactionId: map['transactionId'] as String?,
      participantId: map['participantId'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory UpiAccount.fromJson(String source) =>
      UpiAccount.fromMap(json.decode(source) as Map<String, dynamic>);
}
