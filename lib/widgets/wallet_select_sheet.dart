import 'package:expend/constants/colors.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:expend/widgets/button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WalletSelectSheet extends StatefulWidget {
  final List<Wallet> wallets;
  final List<String> selectedWalletIds;
  final ValueChanged<List<String>> onSelected;

  const WalletSelectSheet({
    super.key,
    required this.wallets,
    required this.selectedWalletIds,
    required this.onSelected,
  });

  static void show({
    required BuildContext context,
    required List<Wallet> wallets,
    required List<String> selectedWalletIds,
    required ValueChanged<List<String>> onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return WalletSelectSheet(
          wallets: wallets,
          selectedWalletIds: selectedWalletIds,
          onSelected: onSelected,
        );
      },
    );
  }

  @override
  State<WalletSelectSheet> createState() => _WalletSelectSheetState();
}

class _WalletSelectSheetState extends State<WalletSelectSheet> {
  late List<String> _tempSelectedIds;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tempSelectedIds = List.from(widget.selectedWalletIds);
  }

  Widget _walletIcon(Wallet wallet, bool isSelected) {
    final financeIcon = FinanceIcon.values.firstWhere(
      (e) => e.name == wallet.icon,
      orElse: () => FinanceIcon.wallet,
    );
    return financeIcon.svg(
      width: 20,
      height: 20,
      color: isSelected ? Colors.white : Colors.white60,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredWallets = widget.wallets
        .where((w) => w.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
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
          const Text(
            'Select Wallets',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          
          // Search Input
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  color: Colors.white.withValues(alpha: 0.3),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search wallets...',
                      hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.25),
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.45,
            ),
            child: filteredWallets.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32.0),
                    child: Center(
                      child: Text(
                        'No wallets found',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: filteredWallets.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final wallet = filteredWallets[index];
                      final isSelected = _tempSelectedIds.contains(wallet.id);
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            if (isSelected) {
                              _tempSelectedIds.remove(wallet.id);
                            } else {
                              _tempSelectedIds.add(wallet.id);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.1)
                                : AppColor.CARD_BACKGROUND_COLOR,
                            borderRadius: BorderRadius.circular(14),
                            border: isSelected
                                ? Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                  )
                                : Border.all(
                                    color: Colors.white.withValues(alpha: 0.03),
                                  ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColor.MINT_GREEN.withValues(alpha: 0.2)
                                      : Colors.white.withValues(alpha: 0.06),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: _walletIcon(wallet, isSelected),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      wallet.name,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9),
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      wallet.type.name.toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white60,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColor.MINT_GREEN,
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 16),
          AppButton(
            onPressed: () {
              widget.onSelected(_tempSelectedIds);
              Navigator.of(context).pop();
            },
            text: 'Confirm Selection',
          ),
        ],
      ),
    );
  }
}
