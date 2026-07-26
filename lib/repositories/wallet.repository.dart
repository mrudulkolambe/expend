import 'package:expend/constants/preferences_keys.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WalletRepository {
  WalletRepository._privateConstructor();
  static final WalletRepository instance = WalletRepository._privateConstructor();

  Future<void> saveWallets(List<Wallet> wallets) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = wallets.map((wallet) => wallet.toJson()).toList();
    await prefs.setStringList(PrefKeys.wallets, jsonList);
  }

  Future<void> saveWallet(Wallet wallet) async {
    final wallets = await loadWallets();
    final index = wallets.indexWhere((w) => w.id == wallet.id);
    if (index != -1) {
      wallets[index] = wallet;
    } else {
      wallets.add(wallet);
    }
    await saveWallets(wallets);
  }

  Future<void> updateWallet(Wallet wallet) async {
    final wallets = await loadWallets();
    final index = wallets.indexWhere((w) => w.id == wallet.id);
    if (index != -1) {
      wallets[index] = wallet;
      await saveWallets(wallets);
    } else {
      throw Exception('Wallet not found');
    }
  }

  Future<bool> deleteWallet(String id) async {
    final wallets = await loadWallets();
    final initialLength = wallets.length;
    wallets.removeWhere((w) => w.id == id);
    if (wallets.length < initialLength) {
      await saveWallets(wallets);
      return true;
    }
    return false;
  }

  Future<List<Wallet>> loadWallets() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(PrefKeys.wallets);
    if (jsonList == null) {
      return [];
    }
    return jsonList.map((jsonStr) => Wallet.fromJson(jsonStr)).toList();
  }

  Future<void> clearWallets() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(PrefKeys.wallets);
  }
}
