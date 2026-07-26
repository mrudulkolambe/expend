import 'package:expend/model/transaction.model.dart';
import 'package:expend/repositories/transaction.repository.dart';
import 'package:expend/services/wallet.service.dart';
import 'package:expend/model/wallet.model.dart';

class TransactionService {
  TransactionService._privateConstructor();
  static final TransactionService instance =
      TransactionService._privateConstructor();

  final TransactionRepository _repository = TransactionRepository.instance;

  Future<List<Transaction>> getTransactions() async {
    return await _repository.loadTransactions();
  }

  Future<List<Transaction>> getTransactionsForWallet(String walletId) async {
    final list = await getTransactions();
    return list
        .where((t) => t.walletId == walletId || t.toWalletId == walletId)
        .toList();
  }

  Future<bool> addTransaction({
    required String walletId,
    required String title,
    required double amount,
    required String type,
    required String categoryId,
    required String categoryName,
    String? note,
    List<String>? tags,
    String? goal,
    required DateTime transactionDate,
    TransactionStatus status = TransactionStatus.completed,
    bool? adjustment,
  }) async {
    final wallet = await WalletService.instance.getWalletById(walletId);
    if (wallet == null) return false;

    double newBalance = wallet.openingBalance;
    double? newOutstanding = wallet.outstandingBalance;
    final tType = type.toLowerCase() == 'income'
        ? TransactionType.income
        : TransactionType.expense;

    if (tType == TransactionType.expense) {
      newBalance -= amount;
      if (wallet.type == WalletType.creditCard) {
        newOutstanding = (newOutstanding ?? 0.0) + amount;
      }
    } else {
      newBalance += amount;
      if (wallet.type == WalletType.creditCard) {
        newOutstanding = (newOutstanding ?? 0.0) - amount;
      }
    }

    final updatedWallet = wallet.copyWith(
      openingBalance: newBalance,
      outstandingBalance: newOutstanding,
    );
    await WalletService.instance.updateWallet(updatedWallet);

    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount,
      type: tType,
      status: status,
      description: title + (note != null && note.isNotEmpty ? ' - $note' : ''),
      dateTime: transactionDate,
      walletId: walletId,
      categoryId: categoryId,
      adjustment: adjustment,
    );

    await _repository.saveTransaction(transaction);
    return true;
  }

  Future<bool> addTransfer({
    required String fromWalletId,
    required String toWalletId,
    required String title,
    required double amount,
    String? note,
    List<String>? tags,
    required DateTime transactionDate,
  }) async {
    final fromWallet = await WalletService.instance.getWalletById(fromWalletId);
    final toWallet = await WalletService.instance.getWalletById(toWalletId);
    if (fromWallet == null || toWallet == null) return false;

    double? updatedFromOutstanding = fromWallet.outstandingBalance;
    if (fromWallet.type == WalletType.creditCard) {
      updatedFromOutstanding = (updatedFromOutstanding ?? 0.0) + amount;
    }
    double? updatedToOutstanding = toWallet.outstandingBalance;
    if (toWallet.type == WalletType.creditCard) {
      updatedToOutstanding = (updatedToOutstanding ?? 0.0) - amount;
    }

    final updatedFrom = fromWallet.copyWith(
      openingBalance: fromWallet.openingBalance - amount,
      outstandingBalance: updatedFromOutstanding,
    );
    final updatedTo = toWallet.copyWith(
      openingBalance: toWallet.openingBalance + amount,
      outstandingBalance: updatedToOutstanding,
    );

    await WalletService.instance.updateWallet(updatedFrom);
    await WalletService.instance.updateWallet(updatedTo);

    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount,
      type: TransactionType.transfer,
      status: TransactionStatus.completed,
      description: title + (note != null && note.isNotEmpty ? ' - $note' : ''),
      dateTime: transactionDate,
      walletId: fromWalletId,
      toWalletId: toWalletId,
    );

    await _repository.saveTransaction(transaction);
    return true;
  }
}
