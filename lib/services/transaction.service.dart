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

  Future<List<Transaction>> getTransactionsPaginated({
    required int page,
    required int limit,
    String? searchQuery,
    String? typeFilter,
    List<String>? selectedWalletIds,
    List<String>? selectedCategoryIds,
    double? minAmount,
    double? maxAmount,
  }) async {
    List<Transaction> list = await getTransactions();
    
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final query = searchQuery.trim().toLowerCase();
      list = list.where((t) => (t.description ?? '').toLowerCase().contains(query)).toList();
    }
    
    if (typeFilter != null && typeFilter != 'all') {
      list = list.where((t) => t.type.name.toLowerCase() == typeFilter.toLowerCase()).toList();
    }

    if (selectedWalletIds != null && selectedWalletIds.isNotEmpty) {
      list = list.where((t) => selectedWalletIds.contains(t.walletId) || (t.toWalletId != null && selectedWalletIds.contains(t.toWalletId!))).toList();
    }

    if (selectedCategoryIds != null && selectedCategoryIds.isNotEmpty) {
      list = list.where((t) => selectedCategoryIds.contains(t.categoryId ?? '')).toList();
    }

    if (minAmount != null) {
      list = list.where((t) => t.amount >= minAmount).toList();
    }

    if (maxAmount != null) {
      list = list.where((t) => t.amount <= maxAmount).toList();
    }

    list.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    final int offset = page * limit;
    if (offset >= list.length) return [];
    return list.skip(offset).take(limit).toList();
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

  Future<bool> updateTransaction(Transaction oldTx, Transaction newTx) async {
    final oldWallet = await WalletService.instance.getWalletById(oldTx.walletId);
    if (oldWallet != null) {
      double revertedBalance = oldWallet.openingBalance;
      double? revertedOutstanding = oldWallet.outstandingBalance;

      if (oldTx.type == TransactionType.expense) {
        revertedBalance += oldTx.amount;
        if (oldWallet.type == WalletType.creditCard) {
          revertedOutstanding = (revertedOutstanding ?? 0.0) - oldTx.amount;
        }
      } else if (oldTx.type == TransactionType.income) {
        revertedBalance -= oldTx.amount;
        if (oldWallet.type == WalletType.creditCard) {
          revertedOutstanding = (revertedOutstanding ?? 0.0) + oldTx.amount;
        }
      }

      await WalletService.instance.updateWallet(oldWallet.copyWith(
        openingBalance: revertedBalance,
        outstandingBalance: revertedOutstanding,
      ));
    }

    if (oldTx.type == TransactionType.transfer && oldTx.toWalletId != null) {
      final oldToWallet = await WalletService.instance.getWalletById(oldTx.toWalletId!);
      if (oldToWallet != null) {
        double revertedToBalance = oldToWallet.openingBalance - oldTx.amount;
        double? revertedToOutstanding = oldToWallet.outstandingBalance;
        if (oldToWallet.type == WalletType.creditCard) {
          revertedToOutstanding = (revertedToOutstanding ?? 0.0) + oldTx.amount;
        }
        await WalletService.instance.updateWallet(oldToWallet.copyWith(
          openingBalance: revertedToBalance,
          outstandingBalance: revertedToOutstanding,
        ));
      }
    }

    final newWallet = await WalletService.instance.getWalletById(newTx.walletId);
    if (newWallet == null) return false;

    double newBalance = newWallet.openingBalance;
    double? newOutstanding = newWallet.outstandingBalance;

    if (newTx.type == TransactionType.expense) {
      newBalance -= newTx.amount;
      if (newWallet.type == WalletType.creditCard) {
        newOutstanding = (newOutstanding ?? 0.0) + newTx.amount;
      }
    } else if (newTx.type == TransactionType.income) {
      newBalance += newTx.amount;
      if (newWallet.type == WalletType.creditCard) {
        newOutstanding = (newOutstanding ?? 0.0) - newTx.amount;
      }
    }

    await WalletService.instance.updateWallet(newWallet.copyWith(
      openingBalance: newBalance,
      outstandingBalance: newOutstanding,
    ));

    if (newTx.type == TransactionType.transfer && newTx.toWalletId != null) {
      final newToWallet = await WalletService.instance.getWalletById(newTx.toWalletId!);
      if (newToWallet != null) {
        double newToBalance = newToWallet.openingBalance + newTx.amount;
        double? newToOutstanding = newToWallet.outstandingBalance;
        if (newToWallet.type == WalletType.creditCard) {
          newToOutstanding = (newToOutstanding ?? 0.0) - newTx.amount;
        }
        await WalletService.instance.updateWallet(newToWallet.copyWith(
          openingBalance: newToBalance,
          outstandingBalance: newToOutstanding,
        ));
      }
    }

    final transactions = await _repository.loadTransactions();
    final index = transactions.indexWhere((t) => t.id == oldTx.id);
    if (index != -1) {
      transactions[index] = newTx;
      await _repository.saveTransactions(transactions);
      return true;
    }
    return false;
  }
}
