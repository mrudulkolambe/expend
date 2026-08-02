import 'dart:ui';
import 'package:expend/constants/colors.dart';
import 'package:expend/constants/size.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/services/wallet.service.dart';
import 'package:expend/services/transaction.service.dart';
import 'package:expend/widgets/calculator_sheet.dart';
import 'package:expend/utils/currency_formatter.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:expend/utils/decimal_text.dart';
import 'package:expend/widgets/animated_amount.dart';
import 'package:expend/widgets/confirm_dialog.dart';
import 'package:expend/widgets/button.dart';
import 'package:expend/widgets/textfield.dart';
import 'package:expend/widgets/add_wallet_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WalletDetailPage extends StatefulWidget {
  final Wallet wallet;
  final String heroTag;

  const WalletDetailPage({
    super.key,
    required this.wallet,
    required this.heroTag,
  });

  @override
  State<WalletDetailPage> createState() => _WalletDetailPageState();
}

class _WalletDetailPageState extends State<WalletDetailPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  late Wallet _wallet;
  String _filter = 'All';
  String _searchQuery = '';
  bool _isEdited = false;

  @override
  void initState() {
    super.initState();
    _wallet = widget.wallet;
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut));

    Future.delayed(const Duration(milliseconds: 380), () {
      if (mounted) _fadeCtrl.forward();
    });

    _loadWallet();
  }

  Future<void> _loadWallet() async {
    final w = await WalletService.instance.getWalletById(widget.wallet.id);
    if (w != null && mounted) {
      setState(() {
        _wallet = w;
      });
    }
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  List<Color> _colorsFor(Wallet wallet) {
    final isCredit = wallet.type == WalletType.creditCard;
    return isCredit
        ? [const Color(0xFF1E242B), const Color(0xFF101317)]
        : wallet.type == WalletType.bankAccount
        ? [const Color(0xFF26262B), const Color(0xFF16161A)]
        : [const Color(0xFF242424), const Color(0xFF141414)];
  }

  String _typeLabelFor(Wallet wallet) {
    return wallet.type == WalletType.creditCard
        ? 'CREDIT'
        : wallet.type == WalletType.debitCard
        ? 'DEBIT'
        : wallet.type == WalletType.bankAccount
        ? 'BANK'
        : 'CASH';
  }

  Widget _iconFor(Wallet wallet) {
    final financeIcon = FinanceIcon.values.firstWhere(
      (e) => e.name == wallet.icon,
      orElse: () => FinanceIcon.wallet,
    );
    return financeIcon.svg(
      width: 20,
      height: 20,
      color: Colors.white.withValues(alpha: 0.9),
    );
  }

  Widget _buildHeroCard(Wallet w, {double detailsOpacity = 1.0}) {
    return AspectRatio(
      aspectRatio: 1.586,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _colorsFor(w),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Stack(
            children: [
              Positioned(
                right: -30,
                bottom: -40,
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.04),
                  ),
                ),
              ),
              Positioned(
                right: 30,
                bottom: -15,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.04),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          spacing: 8,
                          children: [
                            _iconFor(w),
                            Text(
                              w.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _typeLabelFor(w),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Opacity(
                      opacity: detailsOpacity,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildChip(),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              spacing: 3,
                              children: [
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColor.MINT_GREEN,
                                  ),
                                ),
                                const Text(
                                  '3.5%',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildChip() => Container(
    width: 32,
    height: 24,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE8C874), Color(0xFFC49030)],
      ),
      borderRadius: BorderRadius.circular(4),
    ),
    child: CustomPaint(painter: _ChipPainter()),
  );

  Widget _buildSpendsSummary(String balanceStr) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSize.SCREEN_PADDING,
            28,
            AppSize.SCREEN_PADDING,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SPENDS SUMMARY',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColor.CARD_BACKGROUND_COLOR,
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Jun statement',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '17 days to next statement',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.4),
                              fontSize: 12,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          spacing: 2,
                          children: [
                            buildMutedDecimalText(
                              balanceStr,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                              baseColor: Colors.white.withValues(alpha: 0.95),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white.withValues(alpha: 0.3),
                              size: 16,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '01 Jun – 30 Jun',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 12,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Text(
                        'JUN STATEMENT  •  GENERATED',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.35),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      buildMutedDecimalText(
                        balanceStr,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        baseColor: Colors.white.withValues(alpha: 0.65),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white.withValues(alpha: 0.3),
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label) {
    final bool selected = _filter == label;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _filter = label);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withValues(alpha: 0.11)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white.withValues(alpha: 0.92)
                : Colors.white.withValues(alpha: 0.38),
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }

  void _showEditWalletBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AddWalletSheet(
          wallet: _wallet,
          onAdded: () {
            setState(() {
              _isEdited = true;
            });
            Navigator.pop(context);
            _loadWallet();
          },
        );
      },
    );
  }

  void _showWalletMenuSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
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
              Text(
                _wallet.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                  _showEditWalletBottomSheet();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4FA0F9).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit_note_rounded,
                          color: Color(0xFF4FA0F9),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Edit Wallet Details',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                  _showAdjustBalanceBottomSheet();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColor.MINT_GREEN.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          color: AppColor.MINT_GREEN,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Adjust Balance',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                  _showDeleteConfirmationDialog();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColor.ROSE_RED.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColor.ROSE_RED,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Delete Wallet',
                        style: TextStyle(
                          color: AppColor.ROSE_RED,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAdjustBalanceBottomSheet() {
    double adjustedAmount = _wallet.openingBalance;
    bool addAsTransaction = true;
    final TextEditingController titleController = TextEditingController(
      text: 'Balance Adjustment',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void openCalculator() {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) {
                  return CalculatorSheetContent(
                    text: "New Balance Amount",
                    initialAmount: adjustedAmount,
                    onConfirmed: (amt) {
                      setSheetState(() {
                        adjustedAmount = amt;
                      });
                    },
                  );
                },
              );
            }

            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 16,
                bottom:
                    MediaQuery.of(context).padding.bottom +
                    20 +
                    MediaQuery.of(context).viewInsets.bottom,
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
                    'Adjust Balance',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: openCalculator,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'New Balance',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                formatCurrency(
                                  adjustedAmount,
                                  showDecimals: true,
                                ),
                                style: const TextStyle(
                                  color: AppColor.MINT_GREEN,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.calculate_outlined,
                                color: Colors.white.withValues(alpha: 0.4),
                                size: 18,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Add as ledger transaction',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      CupertinoSwitch(
                        value: addAsTransaction,
                        onChanged: (bool value) {
                          setSheetState(() {
                            addAsTransaction = value;
                          });
                        },
                        activeColor: AppColor.MINT_GREEN,
                      ),
                    ],
                  ),
                  if (addAsTransaction) ...[
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Adjustment Title (Optional)',
                      hint: 'Balance Adjustment',
                      controller: titleController,
                    ),
                  ],
                  const SizedBox(height: 28),
                  AppButton(
                    text: 'Save Changes',
                    height: 48,
                    onPressed: () async {
                      final double diff =
                          adjustedAmount - _wallet.openingBalance;
                      if (addAsTransaction && diff != 0) {
                        final String finalTitle =
                            titleController.text.trim().isEmpty
                            ? 'Balance Adjustment'
                            : titleController.text.trim();
                        await TransactionService.instance.addTransaction(
                          walletId: _wallet.id,
                          title: finalTitle,
                          amount: diff.abs(),
                          type: diff > 0 ? 'Income' : 'Expense',
                          categoryId: 'adjustment',
                          categoryName: 'Adjustment',
                          transactionDate: DateTime.now(),
                          adjustment: true,
                        );
                      } else {
                        double? updatedOutstanding = _wallet.outstandingBalance;
                        if (_wallet.type == WalletType.creditCard &&
                            _wallet.creditLimit != null) {
                          updatedOutstanding =
                              _wallet.creditLimit! - adjustedAmount;
                        }
                        final updated = _wallet.copyWith(
                          openingBalance: adjustedAmount,
                          outstandingBalance: updatedOutstanding,
                        );
                        await WalletService.instance.updateWallet(updated);
                      }
                      _loadWallet();
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmationDialog() async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Delete Wallet',
        content:
            'Are you sure you want to delete "${_wallet.name}"? This action cannot be undone.',
        confirmText: 'Delete',
        variant: ConfirmDialogVariant.danger,
        onConfirm: () => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ),
    );

    if (shouldDelete == true) {
      final success = await WalletService.instance.deleteWallet(_wallet.id);
      if (success && mounted) {
        Navigator.pop(context, true);
      }
    }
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

    final String currentBalance = formatCurrency(
      _wallet.openingBalance,
      showDecimals: true,
    );
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColor.BACKGROUND_COLOR,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: SizedBox(height: statusBarHeight + 64)),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSize.SCREEN_PADDING,
                      4,
                      AppSize.SCREEN_PADDING,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Row(
                                spacing: 4,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  AnimatedAmountText(
                                    key: ValueKey("detail-$currentBalance"),
                                    amount: currentBalance,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0,
                                    baseColor: Colors.white.withValues(
                                      alpha: 0.95,
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Colors.white.withValues(alpha: 0.3),
                                    size: 22,
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => HapticFeedback.lightImpact(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Text(
                                  'Pay more',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          spacing: 4,
                          children: [
                            Icon(
                              Icons.autorenew_rounded,
                              color: Colors.white.withValues(alpha: 0.3),
                              size: 13,
                            ),
                            Text(
                              'card eligible for autopay  ',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.35),
                                fontSize: 12,
                                letterSpacing: -0.2,
                              ),
                            ),
                            Text(
                              'enable now >',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.SCREEN_PADDING,
                  ),
                  child: Hero(
                    tag: widget.heroTag,
                    flightShuttleBuilder:
                        (
                          flightContext,
                          animation,
                          flightDirection,
                          fromHeroContext,
                          toHeroContext,
                        ) {
                          final cardWidth =
                              MediaQuery.of(flightContext).size.width -
                              2 * AppSize.SCREEN_PADDING;
                          final fullCardHeight = cardWidth / 1.586;

                          return AnimatedBuilder(
                            animation: animation,
                            builder: (context, _) {
                              final animVal = CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeInOut,
                              ).value;

                              final double currentHeight = Tween<double>(
                                begin: fullCardHeight,
                                end: 125.0,
                              ).transform(animVal);

                              final double detailsOpacity =
                                  flightDirection == HeroFlightDirection.pop
                                  ? animVal
                                  : 0.0;

                              return Material(
                                color: Colors.transparent,
                                child: SizedBox(
                                  height: currentHeight,
                                  child: ClipRect(
                                    child: OverflowBox(
                                      maxHeight: fullCardHeight,
                                      alignment: Alignment.topCenter,
                                      child: _buildHeroCard(
                                        _wallet,
                                        detailsOpacity: detailsOpacity,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                    child: AnimatedBuilder(
                      animation: _fadeAnim,
                      builder: (context, child) {
                        return Material(
                          color: Colors.transparent,
                          child: SizedBox(
                            height: 125,
                            child: ClipRect(
                              child: OverflowBox(
                                maxHeight:
                                    (MediaQuery.of(context).size.width -
                                        2 * AppSize.SCREEN_PADDING) /
                                    1.586,
                                alignment: Alignment.topCenter,
                                child: _buildHeroCard(
                                  _wallet,
                                  detailsOpacity: _fadeAnim.value,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _buildSpendsSummary(currentBalance)),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSize.SCREEN_PADDING,
                        0,
                        AppSize.SCREEN_PADDING,
                        12,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Transactions',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const Spacer(),
                          ...['All', 'Income', 'Expense', 'Fail'].map(
                            (f) => Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: _filterChip(f),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSize.SCREEN_PADDING,
                    0,
                    AppSize.SCREEN_PADDING,
                    16,
                  ),
                  child: CupertinoSearchTextField(
                    placeholder: 'Search tags, payee, or title...',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    placeholderStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40, bottom: 40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          color: Colors.white.withValues(alpha: 0.12),
                          size: 44,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _searchQuery.isEmpty
                              ? 'No transactions found'
                              : 'No matches for "$_searchQuery"',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.28),
                            fontSize: 14,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: statusBarHeight + 64,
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
                        onTap: () => Navigator.of(context).pop(_isEdited),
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
                            'Card Details',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _showWalletMenuSheet();
                        },
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.more_horiz_rounded,
                            color: Colors.white.withValues(alpha: 0.55),
                            size: 20,
                          ),
                        ),
                      ),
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

class _ChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0x44000000)
      ..strokeWidth = 0.6
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      p,
    );
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.28, size.height * 0.18),
      Offset(size.width * 0.28, size.height * 0.82),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.72, size.height * 0.18),
      Offset(size.width * 0.72, size.height * 0.82),
      p,
    );
  }

  @override
  bool shouldRepaint(_ChipPainter oldDelegate) => false;
}
