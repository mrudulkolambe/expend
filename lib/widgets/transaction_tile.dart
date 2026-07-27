import 'package:expend/constants/colors.dart';
import 'package:expend/constants/size.dart';
import 'package:expend/model/transaction.model.dart';
import 'package:expend/utils/date.dart';
import 'package:expend/utils/decimal_text.dart';
import 'package:expend/utils/currency_formatter.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/services/wallet.service.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onRefresh;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPending = transaction.status == TransactionStatus.pending;
    final bool isFailed =
        transaction.status == TransactionStatus.failed ||
        transaction.status == TransactionStatus.cancelled;
    final bool isIncome =
        transaction.type == TransactionType.income && !isFailed;
    final bool isTransfer = transaction.type == TransactionType.transfer;

    final Color colorTheme = isFailed
        ? AppColor.ROSE_RED
        : (isPending
              ? const Color(0xFFFB923C)
              : (isTransfer
                    ? Colors.white.withValues(alpha: 0.5)
                    : (isIncome ? AppColor.MINT_GREEN : AppColor.ROSE_RED)));

    final Color amountColor = isFailed
        ? Colors.white.withValues(alpha: 0.95)
        : (isPending
              ? const Color(0xFFFB923C)
              : (isTransfer
                    ? Colors.white
                    : (isIncome
                          ? AppColor.MINT_GREEN
                          : Colors.white.withValues(alpha: 0.95))));

    final String iconAsset = isIncome
        ? 'assets/icons/expense.svg'
        : 'assets/icons/wallet.svg';

    final prefix = isIncome ? '+' : (isFailed ? '' : (isTransfer ? '' : '-'));
    final amountText =
        '$prefix${formatCurrency(transaction.amount, showDecimals: true)}';

    return GestureDetector(
      onTap:
          onTap ??
          () => {
            HapticFeedback.lightImpact(),
            _showTransactionDetailsBottomSheet(context),
          },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSize.SCREEN_PADDING),
        child: Container(
          decoration: BoxDecoration(
            color: AppColor.CARD_BACKGROUND_COLOR,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          child: Row(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorTheme.withValues(alpha: 0.08),
                  borderRadius: const BorderRadius.all(Radius.circular(14)),
                ),
                child: isTransfer
                    ? Icon(
                        Icons.swap_horiz_rounded,
                        color: colorTheme,
                        size: 24,
                      )
                    : SvgPicture.asset(
                        iconAsset,
                        width: 24,
                        height: 24,
                        colorFilter: ColorFilter.mode(
                          colorTheme,
                          BlendMode.srcIn,
                        ),
                      ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            transaction.description ?? 'Transaction',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          isTransfer
                              ? FutureBuilder<List<Wallet?>>(
                                  future: Future.wait([
                                    WalletService.instance.getWalletById(
                                      transaction.walletId,
                                    ),
                                    WalletService.instance.getWalletById(
                                      transaction.toWalletId ?? '',
                                    ),
                                  ]),
                                  builder: (context, snapshot) {
                                    final wallets = snapshot.data;
                                    final fromName =
                                        wallets?[0]?.name ?? 'Wallet';
                                    final toName =
                                        wallets?[1]?.name ?? 'Wallet';
                                    return Text(
                                      '$fromName → $toName',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.4,
                                        ),
                                        fontSize: 12,
                                        letterSpacing: -0.5,
                                      ),
                                    );
                                  },
                                )
                              : FutureBuilder<Wallet?>(
                                  future: WalletService.instance.getWalletById(
                                    transaction.walletId,
                                  ),
                                  builder: (context, snapshot) {
                                    final walletName =
                                        snapshot.data?.name ?? 'Wallet';
                                    return Text(
                                      walletName,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.4,
                                        ),
                                        fontSize: 12,
                                        letterSpacing: -0.5,
                                      ),
                                    );
                                  },
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildMutedDecimalText(
                          amountText,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.5,
                          baseColor: amountColor,
                          decimalColor: amountColor.withValues(alpha: 0.45),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateTimeUtils.formatTime(transaction.dateTime),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 12,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTransactionDetailsBottomSheet(BuildContext context) {
    Color themeColor;

    switch (transaction.type) {
      case TransactionType.transfer:
        themeColor = Colors.blue;
        break;
      case TransactionType.income:
        themeColor = AppColor.MINT_GREEN;
        break;
      case TransactionType.expense:
        themeColor = AppColor.ROSE_RED;
        break;
      case TransactionType.refund:
        themeColor = Colors.orange;
        break;
    }

    final isIncome = transaction.type == TransactionType.income;
    final isExpense = transaction.type == TransactionType.expense;
    final prefix = isIncome ? '+' : (isExpense ? '-' : '');
    final amountText =
        '$prefix${formatCurrency(transaction.amount, showDecimals: true)}';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 16,
            bottom: MediaQuery.of(context).padding.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: AppColor.CARD_BACKGROUND_COLOR,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 28),
                  const Text(
                    'Transaction Details',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      context
                          .push(
                            '/add-transaction',
                            extra: <String, dynamic>{
                              'transactionToEdit': transaction,
                            },
                          )
                          .then((result) {
                            if (result == true && onRefresh != null) {
                              onRefresh!();
                            }
                          });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.edit_rounded,
                        color: Colors.white.withValues(alpha: 0.8),
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.02),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      amountText,
                      style: TextStyle(
                        color: themeColor,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                      ),
                    ),
                    if (transaction.adjustment == true) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'BALANCE ADJUSTMENT',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildDetailRow(
                'Description',
                transaction.description ?? 'Transaction',
              ),
              _buildDivider(),
              _buildDetailRow(
                'Date & Time',
                '${DateTimeUtils.formatDate(transaction.dateTime)} • ${DateTimeUtils.formatTime(transaction.dateTime)}',
              ),
              _buildDivider(),
              FutureBuilder<Wallet?>(
                future: WalletService.instance.getWalletById(
                  transaction.walletId,
                ),
                builder: (context, snapshot) {
                  final walletName = snapshot.data?.name ?? 'Loading...';
                  return _buildDetailRow('Wallet', walletName);
                },
              ),
              _buildDivider(),
              _buildDetailRow(
                'Category',
                _formatCategory(transaction.categoryId),
              ),
              _buildDivider(),
              _buildDetailRow('Type', transaction.type.name.toUpperCase()),
              _buildDivider(),
              _buildDetailRow('Status', transaction.status.name.toUpperCase()),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  String _formatCategory(String? categoryId) {
    if (categoryId == null || categoryId.isEmpty) return 'Adjustment';

    String cleanId = categoryId.toLowerCase();
    if (cleanId.startsWith('default_')) {
      cleanId = cleanId.substring(8);
    }

    cleanId = cleanId.replaceAll('_', ' ');

    return cleanId
        .split(' ')
        .map((word) {
          if (word.isEmpty) return '';
          return word[0].toUpperCase() + word.substring(1);
        })
        .join(' ');
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.white.withValues(alpha: 0.05),
    );
  }
}
