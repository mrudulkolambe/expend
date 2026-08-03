import 'package:expend/constants/colors.dart';
import 'package:expend/constants/size.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/services/config.service.dart';
import 'package:expend/services/wallet.service.dart';
import 'package:expend/utils/currency_formatter.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:expend/widgets/calculator_sheet.dart';
import 'package:expend/widgets/textfield.dart';
import 'package:expend/widgets/button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  String _walletName = "";
  double _startingBalance = 0;
  FinanceIcon _selectedIcon = FinanceIcon.wallet;
  late final TextEditingController _startingBalanceController;

  @override
  void initState() {
    super.initState();
    _startingBalanceController = TextEditingController(text: "");
  }

  @override
  void dispose() {
    _startingBalanceController.dispose();
    super.dispose();
  }

  void _nextStep() async {
    HapticFeedback.mediumImpact();
    final wallet = Wallet(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _walletName.trim().isEmpty ? 'Cash' : _walletName.trim(),
      type: WalletType.cash,
      openingBalance: _startingBalance,
      icon: _selectedIcon.name,
    );
    await WalletService.instance.createWallet(wallet);
    await AppConfigService().updateOnboarding(true);
    if (context.mounted) {
      context.go('/dashboard');
    }
  }

  void _prevStep() {
    HapticFeedback.mediumImpact();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/setup/nickname');
    }
  }

  void _showIconSelectionSheet() {
    HapticFeedback.mediumImpact();
    showCupertinoSheet(
      context: context,
      scrollableBuilder: (BuildContext context, ScrollController controller) {
        Widget widgetBuilder(BuildContext context) {
          return Material(
            child: Container(
              color: AppColor.CARD_BACKGROUND_COLOR,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Select Wallet Icon',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: FinanceIcon.values.map((financeIcon) {
                          final isSelected = financeIcon == _selectedIcon;

                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() {
                                _selectedIcon = financeIcon;
                              });
                              Navigator.pop(context);
                            },
                            child: Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF2A2E3D)
                                    : Colors.white.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF4FA0F9)
                                      : Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                              child: Center(
                                child: financeIcon.svg(
                                  width: 18,
                                  height: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return widgetBuilder(context);
      },
    );
  }

  void _showCalculatorSheet() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return CalculatorSheetContent(
          text: "Starting balance",
          initialAmount: _startingBalance,
          onConfirmed: (val) {
            setState(() {
              _startingBalance = val;
              _startingBalanceController.text = val == 0
                  ? ''
                  : val.toStringAsFixed(0);
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColor.BACKGROUND_COLOR,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.SCREEN_PADDING,
                    vertical: 24.0,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      const Text(
                        'Create your first wallet',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Wallets help you group and track balances.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 36),

                      Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.05),
                            width: 1.0,
                          ),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF242424), Color(0xFF141414)],
                          ),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    _selectedIcon.svg(
                                      width: 18,
                                      height: 18,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _walletName.isEmpty
                                          ? 'Cash'
                                          : _walletName,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.5,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'CASH',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.7,
                                      ),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Balance',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.4),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  formatCurrency(_startingBalance),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),

                      AppTextField(
                        label: 'Wallet Name',
                        hint: 'e.g. Cash',
                        onChanged: (val) {
                          setState(() {
                            _walletName = val;
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: _showCalculatorSheet,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Starting Balance',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.4,
                                      ),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    height: 54,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColor.CARD_BACKGROUND_COLOR,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.05,
                                        ),
                                      ),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      formatCurrency(_startingBalance),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: _showIconSelectionSheet,
                            child: Container(
                              height: 54,
                              width: 54,
                              decoration: BoxDecoration(
                                color: AppColor.CARD_BACKGROUND_COLOR,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: _selectedIcon.svg(
                                width: 18,
                                height: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      TextButton(
                        onPressed: () async {
                          HapticFeedback.lightImpact();
                          await AppConfigService().updateOnboarding(true);
                          if (context.mounted) {
                            context.go('/dashboard');
                          }
                        },
                        child: Text(
                          'Skip For Now',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _buildBottomControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.SCREEN_PADDING,
        vertical: 24.0,
      ),
      child: Row(
        children: [
          Expanded(
            child: AppButton(
              text: 'Previous',
              onPressed: _prevStep,
              variant: AppButtonVariant.outline,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton(text: 'Save & Finish', onPressed: _nextStep),
          ),
        ],
      ),
    );
  }
}
