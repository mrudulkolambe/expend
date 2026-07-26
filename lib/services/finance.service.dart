import 'package:expend/model/transaction.model.dart';

class BalanceDelta {
  final double netChange;
  final double percentage;

  const BalanceDelta({
    required this.netChange,
    required this.percentage,
  });
}

class FinanceService {
  FinanceService._privateConstructor();
  static final FinanceService instance = FinanceService._privateConstructor();

  BalanceDelta calculateYesterdayDelta({
    required double currentBalance,
    required List<Transaction> transactions,
  }) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));
    final yesterdayEnd = todayStart;

    double yesterdayNet = 0.0;
    for (final tx in transactions) {
      if (tx.dateTime.isAfter(yesterdayStart) && tx.dateTime.isBefore(yesterdayEnd)) {
        if (tx.type == TransactionType.income) {
          yesterdayNet += tx.amount;
        } else if (tx.type == TransactionType.expense) {
          yesterdayNet -= tx.amount;
        }
      }
    }

    final double previousBalance = currentBalance - yesterdayNet;
    final double percentage = previousBalance != 0 
        ? (yesterdayNet / previousBalance.abs()) * 100 
        : 0.0;

    return BalanceDelta(
      netChange: yesterdayNet,
      percentage: percentage,
    );
  }
}
