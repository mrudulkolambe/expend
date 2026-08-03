import 'package:expend/screens/dashboard.screen.dart';
import 'package:expend/screens/setup/welcome.screen.dart';
import 'package:expend/screens/setup/nickname.screen.dart';
import 'package:expend/screens/setup/wallet.screen.dart';
import 'package:expend/screens/splash.screen.dart';
import 'package:expend/screens/wallets.screen.dart';
import 'package:expend/screens/settings.screen.dart';
import 'package:expend/screens/categories.screen.dart';
import 'package:expend/screens/wallet_detail.screen.dart';
import 'package:expend/screens/add_transaction.screen.dart';
import 'package:expend/screens/analytics.screen.dart';
import 'package:expend/screens/transactions.screen.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/model/transaction.model.dart';
import 'package:go_router/go_router.dart';

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) {
        return const SplashScreen();
      },
    ),
    GoRoute(
      path: '/welcome',
      builder: (context, state) {
        return const WelcomeScreen();
      },
    ),
    GoRoute(
      path: '/setup/nickname',
      builder: (context, state) {
        return const NicknameScreen();
      },
    ),
    GoRoute(
      path: '/setup/wallet',
      builder: (context, state) {
        return const WalletScreen();
      },
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) {
        return const DashboardScreen();
      },
    ),
    GoRoute(
      path: '/analytics',
      builder: (context, state) {
        return const AnalyticsScreen();
      },
    ),
    GoRoute(
      path: '/wallets',
      builder: (context, state) {
        return const WalletsScreen();
      },
    ),
    GoRoute(
      path: '/wallets/detail',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final wallet = extra['wallet'] as Wallet;
        final heroTag = extra['heroTag'] as String;
        return WalletDetailPage(wallet: wallet, heroTag: heroTag);
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) {
        return const SettingsScreen();
      },
    ),
    GoRoute(
      path: '/settings/categories',
      builder: (context, state) {
        return const CategoriesScreen();
      },
    ),
    GoRoute(
      path: '/add-transaction',
      builder: (context, state) {
        final extra = state.extra as Map?;
        return AddTransactionPage(
          initialAmount: extra?['initialAmount'] as double?,
          initialTitle: extra?['initialTitle'] as String?,
          initialNote: extra?['initialNote'] as String?,
          upiUri: extra?['upiUri'] as String?,
          transactionToEdit: extra?['transactionToEdit'] as Transaction?,
        );
      },
    ),
    GoRoute(
      path: '/transactions',
      builder: (context, state) {
        return const TransactionsScreen();
      },
    ),
  ],
);
