import 'package:expend/constants/colors.dart';
import 'package:expend/constants/size.dart';
import 'package:expend/layout/main.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/model/transaction.model.dart';
import 'package:expend/services/config.service.dart';
import 'package:expend/services/wallet.service.dart';
import 'package:expend/services/transaction.service.dart';
import 'package:expend/services/finance.service.dart';
import 'package:expend/repositories/wallet.repository.dart';
import 'package:expend/utils/currency_formatter.dart';
import 'package:expend/widgets/add_wallet_sheet.dart';
import 'package:expend/widgets/animated_amount.dart';
import 'package:expend/widgets/navbar.dart';
import 'package:expend/widgets/section_title.dart';
import 'package:expend/widgets/transaction_tile.dart';
import 'package:expend/widgets/wallet_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Wallet> _wallets = [];
  bool _isLoading = true;
  List<Transaction> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadWallets();
  }

  Future<void> _loadWallets() async {
    try {
      final wallets = await WalletService.instance.getWallets();
      final transactions = await TransactionService.instance.getTransactions();
      transactions.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      setState(() {
        _wallets = wallets;
        _transactions = transactions;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showResetConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColor.CARD_BACKGROUND_COLOR,
          title: const Text(
            'Reset App Data?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'This will clear all your profile details, configurations, and wallets. This action cannot be undone.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white30),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await AppConfigService().clearConfig();
                await WalletRepository.instance.clearWallets();
                if (context.mounted) {
                  context.go('/');
                }
              },
              child: const Text(
                'Reset',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNoWalletsUI() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        showCupertinoSheet(
          context: context,
          scrollableBuilder: (context, scrollController) => AddWalletSheet(
            scrollController: scrollController,
            onAdded: () {
              Navigator.pop(context);
              _loadWallets();
            },
          ),
        );
      },
      child: Container(
        width: 220,
        height: 139,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          color: AppColor.CARD_BACKGROUND_COLOR,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white70,
                size: 20,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Add Wallet',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoTransactionsUI() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      margin: const EdgeInsets.symmetric(horizontal: AppSize.SCREEN_PADDING),
      decoration: BoxDecoration(
        color: AppColor.CARD_BACKGROUND_COLOR,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Center(
        child: Text(
          'No transactions recorded yet',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.3),
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double assetsSum = 0;
    double liabilitiesSum = 0;
    for (final w in _wallets) {
      if (w.type == WalletType.creditCard) {
        liabilitiesSum += w.outstandingBalance ?? 0.0;
      } else {
        assetsSum += w.openingBalance;
      }
    }
    final double totalBalance = assetsSum - liabilitiesSum;

    return MainLayout(
      screen: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 10,
          bottom: 120,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.SCREEN_PADDING,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Welcome back!',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _isLoading = true;
                          });
                          _loadWallets();
                        },
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white30,
                          size: 24,
                        ),
                        tooltip: 'Refresh Dashboard',
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          _showResetConfirmation(context);
                        },
                        icon: const Icon(
                          Icons.restart_alt_rounded,
                          color: Colors.white30,
                          size: 24,
                        ),
                        tooltip: 'Reset App Data',
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          context.push('/settings');
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          child: Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Icon(
                                  Icons.person_rounded,
                                  color: Colors.white.withValues(alpha: 0.8),
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.SCREEN_PADDING,
              ),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSize.CARD_PADDING_HORIZONTAL,
                  vertical: AppSize.CARD_PADDING_VERTICAL,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    AppSize.CARD_BORDER_RADIUS,
                  ),
                  color: AppColor.CARD_BACKGROUND_COLOR,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Available balance",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Icon(
                          Icons.arrow_outward_rounded,
                          color: Colors.white.withValues(alpha: 0.4),
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    AnimatedAmountText(
                      key: ValueKey("main-$totalBalance"),
                      amount: formatCurrency(totalBalance, showDecimals: true),
                      fontSize: 36,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -1.0,
                      baseColor: Colors.white.withValues(alpha: 0.95),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        (() {
                          final delta = FinanceService.instance
                              .calculateYesterdayDelta(
                                currentBalance: totalBalance,
                                transactions: _transactions,
                              );

                          final Color deltaColor = delta.netChange > 0
                              ? AppColor.MINT_GREEN
                              : (delta.netChange < 0
                                    ? AppColor.ROSE_RED
                                    : Colors.white.withValues(alpha: 0.4));
                          final IconData deltaIcon = delta.netChange > 0
                              ? Icons.trending_up_rounded
                              : (delta.netChange < 0
                                    ? Icons.trending_down_rounded
                                    : Icons.trending_flat_rounded);
                          final String deltaSign = delta.netChange > 0
                              ? '+'
                              : '';
                          final String percentSign = delta.netChange > 0
                              ? '+'
                              : '';
                          final String deltaText =
                              '$deltaSign${formatCurrency(delta.netChange, showDecimals: true)} ($percentSign${delta.percentage.toStringAsFixed(2)}%)';

                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(deltaIcon, color: deltaColor, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                deltaText,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: deltaColor,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          );
                        })(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.SCREEN_PADDING,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildDashboardStatCard(
                      title: "Assets",
                      amount: formatCurrency(assetsSum, showDecimals: true),
                      icon: Icons.account_balance_wallet_rounded,
                      color: AppColor.MINT_GREEN,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDashboardStatCard(
                      title: "Liabilities",
                      amount: formatCurrency(
                        liabilitiesSum,
                        showDecimals: true,
                      ),
                      icon: Icons.trending_down_rounded,
                      color: AppColor.ROSE_RED,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSize.SECTION_GAP),
            const SectionTitle(title: "Wallets & Cards"),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white30),
                  ),
                ),
              )
            else if (_wallets.isEmpty)
              _buildNoWalletsUI()
            else
              SizedBox(
                width: MediaQuery.of(context).size.width,
                height: 139,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.SCREEN_PADDING,
                  ),
                  child: Row(
                    spacing: 16,
                    children: [
                      ..._wallets.map((wallet) {
                        final isCredit = wallet.type == WalletType.creditCard;
                        final typeLabel = wallet.type.name == 'bankAccount'
                            ? 'BANK'
                            : wallet.type.name == 'debitCard'
                            ? 'DEBIT'
                            : wallet.type.name == 'creditCard'
                            ? 'CREDIT'
                            : 'CASH';
                        final colors = isCredit
                            ? [const Color(0xFF1E242B), const Color(0xFF101317)]
                            : wallet.type == WalletType.bankAccount
                            ? [const Color(0xFF26262B), const Color(0xFF16161A)]
                            : [
                                const Color(0xFF242424),
                                const Color(0xFF141414),
                              ];
                        final heroTag = 'wallet-card-${wallet.id}';
                        return GestureDetector(
                          onTap: () async {
                            HapticFeedback.lightImpact();
                            final bool? reloaded = await context.push<bool>(
                              '/wallets/detail',
                              extra: {'wallet': wallet, 'heroTag': heroTag},
                            );
                            if (reloaded == true && mounted) {
                              _loadWallets();
                            }
                          },
                          child: Hero(
                            tag: heroTag,
                            child: WalletCard(
                              name: wallet.name,
                              balance: formatCurrency(
                                wallet.openingBalance,
                                showDecimals: true,
                              ),
                              typeLabel: typeLabel,
                              icon: wallet.icon,
                              colors: colors,
                            ),
                          ),
                        );
                      }),
                      _buildNoWalletsUI(),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: AppSize.SECTION_GAP),
            const SectionTitle(
              title: "Transactions",
              routePath: "/transactions",
            ),
            const SizedBox(height: 12),
            if (_transactions.isEmpty)
              _buildNoTransactionsUI()
            else
              Column(
                spacing: 12,
                children: _transactions
                    .take(5)
                    .map(
                      (tx) => TransactionTile(
                        transaction: tx,
                        onRefresh: _loadWallets,
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
      navbar: Navbar(index: 0, onAddTransaction: _loadWallets),
    );
  }

  Widget _buildDashboardStatCard({
    required String title,
    required String amount,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.CARD_BACKGROUND_COLOR,
        borderRadius: BorderRadius.circular(AppSize.CARD_BORDER_RADIUS),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  amount,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
