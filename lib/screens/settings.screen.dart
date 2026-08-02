import 'dart:ui';
import 'dart:convert';

import 'package:expend/constants/colors.dart';
import 'package:expend/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _seedMockData(BuildContext context) async {
    HapticFeedback.mediumImpact();
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('expend_user_name', 'Mrudul');
      await prefs.setBool('expend_is_onboarded', true);
      await prefs.setBool('expend_is_first_time_categories_visitor', false);

      final wallets = [
        {
          "id": "wallet_cash_01",
          "name": "Cash Wallet",
          "type": "cash",
          "openingBalance": 2450.0,
          "icon": "banknote",
        },
        {
          "id": "wallet_bank_01",
          "name": "HDFC Bank",
          "type": "bankAccount",
          "openingBalance": 45200.5,
          "icon": "landmark",
        },
        {
          "id": "wallet_debit_01",
          "name": "ICICI Debit",
          "type": "debitCard",
          "openingBalance": 8750.0,
          "icon": "creditCard",
        },
        {
          "id": "wallet_credit_01",
          "name": "SBI SimplyClick",
          "type": "creditCard",
          "openingBalance": 42000.0,
          "creditLimit": 50000.0,
          "outstandingBalance": 8000.0,
          "billingDate": 15,
          "icon": "creditCard",
        },
        {
          "id": "wallet_bank_02",
          "name": "Axis Bank Savings",
          "type": "bankAccount",
          "openingBalance": 128900.0,
          "icon": "landmark",
        },
        {
          "id": "wallet_credit_02",
          "name": "HDFC Regalia",
          "type": "creditCard",
          "openingBalance": 65000.0,
          "creditLimit": 200000.0,
          "outstandingBalance": 23400.0,
          "billingDate": 3,
          "icon": "creditCard",
        },
        {
          "id": "wallet_wallet_01",
          "name": "Paytm Wallet",
          "type": "debitCard",
          "openingBalance": 620.0,
          "icon": "wallet",
        },
        {
          "id": "wallet_invest_01",
          "name": "Groww (Mutual Funds)",
          "type": "bankAccount",
          "openingBalance": 187500.0,
          "icon": "chartLine",
        },
      ];

      final walletJsonList = wallets.map((w) => jsonEncode(w)).toList();
      await prefs.setStringList('expend_wallets', walletJsonList);

      final transactions = [
        // ── Cash Wallet ──
        {
          "id": "tx_cash_01",
          "amount": 1000.0,
          "type": "income",
          "status": "completed",
          "description": "Pocket money",
          "dateTime": "2026-08-01T10:00:00.000Z",
          "walletId": "wallet_cash_01",
          "categoryId": "default_gifts",
        },
        {
          "id": "tx_cash_02",
          "amount": 250.0,
          "type": "expense",
          "status": "completed",
          "description": "Groceries at local kirana store",
          "dateTime": "2026-08-01T15:30:00.000Z",
          "walletId": "wallet_cash_01",
          "categoryId": "default_food",
        },
        {
          "id": "tx_cash_03",
          "amount": 150.0,
          "type": "expense",
          "status": "completed",
          "description": "Auto rickshaw fare",
          "dateTime": "2026-07-29T09:15:00.000Z",
          "walletId": "wallet_cash_01",
          "categoryId": "default_transport",
        },
        {
          "id": "tx_cash_04",
          "amount": 500.0,
          "type": "expense",
          "status": "completed",
          "description": "Diwali gift to niece",
          "dateTime": "2026-07-27T12:00:00.000Z",
          "walletId": "wallet_cash_01",
          "categoryId": "default_gifts",
        },

        // ── HDFC Bank ──
        {
          "id": "tx_bank_01",
          "amount": 35000.0,
          "type": "income",
          "status": "completed",
          "description": "Monthly Salary",
          "dateTime": "2026-08-01T08:00:00.000Z",
          "walletId": "wallet_bank_01",
          "categoryId": "default_salary",
        },
        {
          "id": "tx_bank_02",
          "amount": 5000.0,
          "type": "transfer",
          "status": "completed",
          "description": "Card funding transfer",
          "dateTime": "2026-07-28T09:00:00.000Z",
          "walletId": "wallet_bank_01",
          "toWalletId": "wallet_debit_01",
        },
        {
          "id": "tx_bank_03",
          "amount": 18000.0,
          "type": "expense",
          "status": "completed",
          "description": "House rent - July",
          "dateTime": "2026-07-31T07:00:00.000Z",
          "walletId": "wallet_bank_01",
          "categoryId": "default_bills",
        },
        {
          "id": "tx_bank_04",
          "amount": 2199.0,
          "type": "expense",
          "status": "completed",
          "description": "Airtel Broadband bill",
          "dateTime": "2026-07-26T11:20:00.000Z",
          "walletId": "wallet_bank_01",
          "categoryId": "default_bills",
        },
        {
          "id": "tx_bank_05",
          "amount": 3200.0,
          "type": "expense",
          "status": "completed",
          "description": "LIC premium payment",
          "dateTime": "2026-07-25T10:00:00.000Z",
          "walletId": "wallet_bank_01",
          "categoryId": "default_health",
        },
        {
          "id": "tx_bank_06",
          "amount": 12000.0,
          "type": "income",
          "status": "completed",
          "description": "Freelance UI/UX project payment",
          "dateTime": "2026-07-24T16:45:00.000Z",
          "walletId": "wallet_bank_01",
          "categoryId": "default_freelance",
        },
        {
          "id": "tx_bank_07",
          "amount": 8000.0,
          "type": "transfer",
          "status": "completed",
          "description": "Credit card bill payment - SBI SimplyClick",
          "dateTime": "2026-07-14T09:30:00.000Z",
          "walletId": "wallet_bank_01",
          "toWalletId": "wallet_credit_01",
        },

        // ── ICICI Debit ──
        {
          "id": "tx_debit_01",
          "amount": 1200.0,
          "type": "expense",
          "status": "completed",
          "description": "Dinner at Barbeque Nation",
          "dateTime": "2026-08-01T21:00:00.000Z",
          "walletId": "wallet_debit_01",
          "categoryId": "default_food",
        },
        {
          "id": "tx_debit_02",
          "amount": 899.0,
          "type": "expense",
          "status": "completed",
          "description": "BigBasket grocery order",
          "dateTime": "2026-07-30T18:00:00.000Z",
          "walletId": "wallet_debit_01",
          "categoryId": "default_food",
        },
        {
          "id": "tx_debit_03",
          "amount": 649.0,
          "type": "expense",
          "status": "completed",
          "description": "Netflix + Prime subscription",
          "dateTime": "2026-07-20T00:00:00.000Z",
          "walletId": "wallet_debit_01",
          "categoryId": "default_entertainment",
        },
        {
          "id": "tx_debit_04",
          "amount": 450.0,
          "type": "expense",
          "status": "completed",
          "description": "Apollo Pharmacy - medicines",
          "dateTime": "2026-07-19T13:10:00.000Z",
          "walletId": "wallet_debit_01",
          "categoryId": "default_health",
        },
        {
          "id": "tx_debit_05",
          "amount": 320.0,
          "type": "expense",
          "status": "pending",
          "description": "Ola cab to airport",
          "dateTime": "2026-08-02T05:45:00.000Z",
          "walletId": "wallet_debit_01",
          "categoryId": "default_transport",
        },

        // ── SBI SimplyClick Credit Card ──
        {
          "id": "tx_credit_01",
          "amount": 4500.0,
          "type": "expense",
          "status": "completed",
          "description": "Amazon Shopping",
          "dateTime": "2026-07-30T14:00:00.000Z",
          "walletId": "wallet_credit_01",
          "categoryId": "default_shopping",
        },
        {
          "id": "tx_credit_02",
          "amount": 3500.0,
          "type": "expense",
          "status": "completed",
          "description": "Fuel Refill - Indian Oil",
          "dateTime": "2026-07-31T18:30:00.000Z",
          "walletId": "wallet_credit_01",
          "categoryId": "default_transport",
        },
        {
          "id": "tx_credit_03",
          "amount": 1899.0,
          "type": "expense",
          "status": "completed",
          "description": "PVR Cinemas - movie tickets",
          "dateTime": "2026-07-27T20:00:00.000Z",
          "walletId": "wallet_credit_01",
          "categoryId": "default_entertainment",
        },

        // ── Axis Bank Savings ──
        {
          "id": "tx_bank2_01",
          "amount": 50000.0,
          "type": "income",
          "status": "completed",
          "description": "Consulting income - client invoice",
          "dateTime": "2026-07-22T11:00:00.000Z",
          "walletId": "wallet_bank_02",
          "categoryId": "default_business",
        },
        {
          "id": "tx_bank2_02",
          "amount": 15000.0,
          "type": "transfer",
          "status": "completed",
          "description": "SIP investment to Groww",
          "dateTime": "2026-07-05T06:00:00.000Z",
          "walletId": "wallet_bank_02",
          "toWalletId": "wallet_invest_01",
        },
        {
          "id": "tx_bank2_03",
          "amount": 1250.0,
          "type": "expense",
          "status": "completed",
          "description": "Electricity bill - Tata Power",
          "dateTime": "2026-07-18T09:00:00.000Z",
          "walletId": "wallet_bank_02",
          "categoryId": "default_bills",
        },

        // ── HDFC Regalia Credit Card ──
        {
          "id": "tx_credit2_01",
          "amount": 7200.0,
          "type": "expense",
          "status": "completed",
          "description": "Myntra - clothing haul",
          "dateTime": "2026-07-21T17:00:00.000Z",
          "walletId": "wallet_credit_02",
          "categoryId": "default_shopping",
        },
        {
          "id": "tx_credit2_02",
          "amount": 4300.0,
          "type": "expense",
          "status": "completed",
          "description": "Flipkart - electronics accessory",
          "dateTime": "2026-07-15T12:30:00.000Z",
          "walletId": "wallet_credit_02",
          "categoryId": "default_shopping",
        },

        // ── Paytm Wallet ──
        {
          "id": "tx_wallet_01",
          "amount": 199.0,
          "type": "expense",
          "status": "completed",
          "description": "Swiggy food delivery",
          "dateTime": "2026-08-01T13:00:00.000Z",
          "walletId": "wallet_wallet_01",
          "categoryId": "default_food",
        },
        {
          "id": "tx_wallet_02",
          "amount": 349.0,
          "type": "expense",
          "status": "completed",
          "description": "Zomato order",
          "dateTime": "2026-07-29T20:15:00.000Z",
          "walletId": "wallet_wallet_01",
          "categoryId": "default_food",
        },
        {
          "id": "tx_wallet_03",
          "amount": 99.0,
          "type": "expense",
          "status": "completed",
          "description": "Mobile recharge - Jio",
          "dateTime": "2026-07-23T08:00:00.000Z",
          "walletId": "wallet_wallet_01",
          "categoryId": "default_bills",
        },

        // ── Investment Account ──
        {
          "id": "tx_invest_01",
          "amount": 15000.0,
          "type": "income",
          "status": "completed",
          "description": "SIP contribution - Groww Mutual Fund",
          "dateTime": "2026-07-05T06:05:00.000Z",
          "walletId": "wallet_invest_01",
          "categoryId": "default_investment",
        },
        {
          "id": "tx_invest_02",
          "amount": 2100.0,
          "type": "income",
          "status": "completed",
          "description": "Dividend payout",
          "dateTime": "2026-07-10T09:00:00.000Z",
          "walletId": "wallet_invest_01",
          "categoryId": "default_investment",
        },
      ];
      final transactionJsonList = transactions
          .map((t) => jsonEncode(t))
          .toList();
      await prefs.setStringList('expend_transactions', transactionJsonList);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mock data seeded successfully!'),
            backgroundColor: AppColor.MINT_GREEN,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error seeding mock data: $e'),
            backgroundColor: AppColor.ROSE_RED,
          ),
        );
      }
    }
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.CARD_BACKGROUND_COLOR,
          borderRadius: BorderRadius.circular(AppSize.CARD_BORDER_RADIUS),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withValues(alpha: 0.3),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColor.BACKGROUND_COLOR,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: SizedBox(height: statusBarHeight + 72)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSize.SCREEN_PADDING,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 12),
                    _buildSettingsTile(
                      context: context,
                      icon: Icons.category_outlined,
                      title: 'Categories',
                      subtitle: 'Manage custom income and expense categories',
                      onTap: () {
                        HapticFeedback.lightImpact();
                        context.push('/settings/categories');
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildSettingsTile(
                      context: context,
                      icon: Icons.settings_backup_restore_rounded,
                      title: 'Seed Mock Data',
                      subtitle:
                          'Load dummy wallets and transactions for testing',
                      onTap: () => _seedMockData(context),
                    ),
                  ]),
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: statusBarHeight + 72,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.72),
                        Colors.black.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                  padding: EdgeInsets.only(
                    top: statusBarHeight + 14,
                    left: AppSize.SCREEN_PADDING,
                    right: AppSize.SCREEN_PADDING,
                    bottom: 14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          context.pop();
                        },
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white.withValues(alpha: 0.75),
                            size: 15,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Settings',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 38),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
