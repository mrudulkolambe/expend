import 'package:expend/model/wallet.model.dart';
import 'package:expend/repositories/wallet.repository.dart';

class WalletService {
  WalletService._privateConstructor();
  static final WalletService instance = WalletService._privateConstructor();

  final WalletRepository _repository = WalletRepository.instance;

  Future<Wallet> createWallet(Wallet wallet) async {
    await _repository.saveWallet(wallet);
    return wallet;
  }

  Future<List<Wallet>> getWallets() async {
    return await _repository.loadWallets();
  }

  Future<Wallet?> getWalletById(String id) async {
    final wallets = await _repository.loadWallets();
    try {
      return wallets.firstWhere((w) => w.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Wallet> updateWallet(Wallet updatedWallet) async {
    await _repository.updateWallet(updatedWallet);
    return updatedWallet;
  }

  Future<bool> deleteWallet(String id) async {
    return await _repository.deleteWallet(id);
  }
}
