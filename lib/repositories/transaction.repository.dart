import 'package:expend/model/transaction.model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransactionRepository {
  TransactionRepository._privateConstructor();
  static final TransactionRepository instance = TransactionRepository._privateConstructor();

  Future<void> saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = transactions.map((t) => t.toJson()).toList();
    await prefs.setStringList('expend_transactions', jsonList);
  }

  Future<void> saveTransaction(Transaction transaction) async {
    final transactions = await loadTransactions();
    transactions.add(transaction);
    await saveTransactions(transactions);
  }

  Future<List<Transaction>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList('expend_transactions');
    if (jsonList == null) {
      return [];
    }
    return jsonList.map((jsonStr) => Transaction.fromJson(jsonStr)).toList();
  }

  Future<void> clearTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('expend_transactions');
  }
}
