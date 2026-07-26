import 'package:expend/utils/decimal_text.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:flutter/material.dart';

class WalletCard extends StatelessWidget {
  final List<Color>? colors;
  final String name;
  final String balance;
  final String typeLabel;
  final dynamic icon;

  const WalletCard({
    super.key,
    this.colors,
    this.name = "Main Wallet",
    this.balance = "₹25,000.50",
    this.typeLabel = "BANK",
    this.icon = Icons.account_balance_wallet_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final gradientColors =
        colors ?? [const Color(0xFF242424), const Color(0xFF141414)];

    return Container(
      width: 220,
      height: 139,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1.0,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  spacing: 8,
                  children: [
                    if (icon is IconData)
                      Icon(
                        icon,
                        color: Colors.white.withValues(alpha: 0.9),
                        size: 18,
                      )
                    else if (icon is String)
                      () {
                        final financeIcon = FinanceIcon.values.firstWhere(
                          (e) => e.name == icon,
                          orElse: () => FinanceIcon.wallet,
                        );
                        return financeIcon.svg(
                          width: 18,
                          height: 18,
                          color: Colors.white.withValues(alpha: 0.9),
                        );
                      }(),
                    Expanded(
                      child: Text(
                        name,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  typeLabel,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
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
              buildMutedDecimalText(
                balance,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
                baseColor: Colors.white.withValues(alpha: 0.95),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
