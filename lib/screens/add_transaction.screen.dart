import 'dart:io';
import 'dart:ui';
import 'package:expend/constants/colors.dart';
import 'package:expend/repositories/category.repository.dart';
import 'package:expend/model/category.model.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/model/transaction.model.dart';
import 'package:expend/services/transaction.service.dart';
import 'package:expend/services/wallet.service.dart';
import 'package:expend/widgets/select.dart';
import 'package:expend/widgets/tab_selector.dart';
import 'package:expend/widgets/textfield.dart';
import 'package:expend/widgets/date_time_picker.dart';
import 'package:expend/widgets/button.dart';
import 'package:expend/widgets/calculator_sheet.dart';
import 'package:expend/utils/date.dart';
import 'package:expend/utils/currency_formatter.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:expend/widgets/category_select_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class LocalUpiApp {
  final String displayName;
  final String appUri;
  final String scheme;
  final IconData icon;

  const LocalUpiApp({
    required this.displayName,
    required this.appUri,
    required this.scheme,
    required this.icon,
  });
}

const List<LocalUpiApp> _knownUpiApps = [
  LocalUpiApp(
    displayName: 'Google Pay',
    appUri: 'com.google.android.apps.nbu.paisa.user',
    scheme: 'gpay',
    icon: Icons.g_mobiledata_rounded,
  ),
  LocalUpiApp(
    displayName: 'PhonePe',
    appUri: 'com.phonepe.app',
    scheme: 'phonepe',
    icon: Icons.payment_rounded,
  ),
  LocalUpiApp(
    displayName: 'Paytm',
    appUri: 'net.one97.paytm',
    scheme: 'paytmmp',
    icon: Icons.wallet_rounded,
  ),
  LocalUpiApp(
    displayName: 'BHIM',
    appUri: 'in.org.npci.upiapp',
    scheme: 'bhim',
    icon: Icons.account_balance_rounded,
  ),
  LocalUpiApp(
    displayName: 'Cred',
    appUri: 'com.dreamplug.androidapp',
    scheme: 'credpay',
    icon: Icons.credit_card_rounded,
  ),
];

class AddTransactionPage extends StatefulWidget {
  final double? initialAmount;
  final String? initialTitle;
  final String? initialNote;
  final String? upiUri;
  final Transaction? transactionToEdit;

  const AddTransactionPage({
    super.key,
    this.initialAmount,
    this.initialTitle,
    this.initialNote,
    this.upiUri,
    this.transactionToEdit,
  });

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  double selectedAmount = 0.0;
  DateTime selectedDateTime = DateTime.now();
  String title = "";
  String note = "";
  String tagsInput = "";
  String selectedType = "Expense";

  late final TextEditingController _titleController;
  late final TextEditingController _noteController;

  List<LocalUpiApp> installedUpiApps = [];
  bool isLoadingApps = true;

  String get formattedDate => DateTimeUtils.formatDate(selectedDateTime);
  String get formattedTime => DateTimeUtils.formatTime(selectedDateTime);

  int selectedWalletIdx = 0;
  int selectedDestWalletIdx = 1;

  Category? selectedCategory;

  String? _amountError;
  String? _nameError;
  String? _walletError;

  List<Wallet> _wallets = [];
  List<Category> _categories = [];
  bool _isLoadingWallets = true;
  bool _isLoadingCategories = true;

  Widget _buildInlineError(String? errorText) {
    if (errorText == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        errorText,
        style: const TextStyle(
          color: AppColor.ROSE_RED,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _noteController = TextEditingController();
    _resetState();
    _fetchInstalledUpiApps();
  }

  @override
  void didUpdateWidget(covariant AddTransactionPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.transactionToEdit != oldWidget.transactionToEdit) {
      _resetState();
    }
  }

  void _resetState() {
    if (widget.transactionToEdit != null) {
      final tx = widget.transactionToEdit!;
      selectedAmount = tx.amount;
      _titleController.text = tx.description ?? '';
      selectedDateTime = tx.dateTime;
      selectedType = tx.type == TransactionType.income
          ? 'Income'
          : (tx.type == TransactionType.expense ? 'Expense' : 'Transfer');
      final desc = tx.description ?? '';
      if (desc.contains(' - ')) {
        final parts = desc.split(' - ');
        _noteController.text = parts.sublist(1).join(' - ');
        _titleController.text = parts[0];
      } else {
        _noteController.text = '';
      }
    } else {
      selectedAmount = widget.initialAmount ?? 0.0;
      _titleController.text = widget.initialTitle ?? '';
      _noteController.text = widget.initialNote ?? '';
      selectedType = 'Expense';
      selectedDateTime = DateTime.now();
    }
    title = _titleController.text;
    note = _noteController.text;

    _loadWallets();
    _loadCategories();
  }

  Future<void> _loadWallets() async {
    final list = await WalletService.instance.getWallets();
    if (mounted) {
      setState(() {
        _wallets = list;
        _isLoadingWallets = false;
        if (widget.transactionToEdit != null) {
          final tx = widget.transactionToEdit!;
          final sourceIdx = list.indexWhere((w) => w.id == tx.walletId);
          if (sourceIdx != -1) {
            selectedWalletIdx = sourceIdx;
          }
          if (tx.type == TransactionType.transfer && tx.toWalletId != null) {
            final destIdx = list.indexWhere((w) => w.id == tx.toWalletId);
            if (destIdx != -1) {
              selectedDestWalletIdx = destIdx;
            }
          }
        } else {
          if (list.length > 1) {
            selectedDestWalletIdx = 1;
          } else {
            selectedDestWalletIdx = 0;
          }
        }
      });
    }
  }

  Future<void> _loadCategories() async {
    final list = await CategoryRepository.instance.getAllCategories();
    if (mounted) {
      setState(() {
        _categories = list;
        _isLoadingCategories = false;
        if (widget.transactionToEdit != null &&
            widget.transactionToEdit!.categoryId != null) {
          final catIdx = list.indexWhere(
            (c) => c.id == widget.transactionToEdit!.categoryId,
          );
          if (catIdx != -1) {
            selectedCategory = list[catIdx];
          } else {
            selectedCategory = list.first;
          }
        } else {
          try {
            selectedCategory = list.firstWhere(
              (c) => c.id == 'default_food',
              orElse: () => list.first,
            );
          } catch (_) {}
        }
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _fetchInstalledUpiApps() async {
    if (widget.upiUri == null) return;
    try {
      final List<LocalUpiApp> detected = [];
      for (final app in _knownUpiApps) {
        bool canLaunch = false;
        if (Platform.isAndroid) {
          final intentUri =
              'intent://pay#Intent;scheme=upi;package=${app.appUri};end';
          canLaunch = await canLaunchUrl(Uri.parse(intentUri));
        } else if (Platform.isIOS) {
          canLaunch = await canLaunchUrl(Uri.parse('${app.scheme}://'));
        }
        if (canLaunch) {
          detected.add(app);
        }
      }

      final apps = detected.isNotEmpty ? detected : _knownUpiApps;

      if (mounted) {
        setState(() {
          installedUpiApps = apps;
          isLoadingApps = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          installedUpiApps = _knownUpiApps;
          isLoadingApps = false;
        });
      }
    }
  }

  List<Color> _colorsFor(Wallet wallet) {
    final isCredit = wallet.type == WalletType.creditCard;
    return isCredit
        ? [const Color(0xFF1E242B), const Color(0xFF101317)]
        : wallet.type == WalletType.bankAccount
        ? [const Color(0xFF26262B), const Color(0xFF16161A)]
        : [const Color(0xFF242424), const Color(0xFF141414)];
  }

  void _selectWallet({required bool isSource}) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) {
        return Material(
          color: Colors.transparent,
          child: Container(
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
                  isSource
                      ? 'Select Funding Account'
                      : 'Select Destination Account',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ..._wallets.asMap().entries.map((entry) {
                  final index = entry.key;
                  final wallet = _wallets[index];
                  final isSelected = isSource
                      ? index == selectedWalletIdx
                      : index == selectedDestWalletIdx;

                  final isSameWallet =
                      selectedType == 'Transfer' &&
                      ((isSource && index == selectedDestWalletIdx) ||
                          (!isSource && index == selectedWalletIdx));

                  return GestureDetector(
                    onTap: isSameWallet
                        ? null
                        : () {
                            setState(() {
                              if (isSource) {
                                selectedWalletIdx = index;
                              } else {
                                selectedDestWalletIdx = index;
                              }
                            });
                            Navigator.of(context).pop();
                          },
                    child: Opacity(
                      opacity: isSameWallet ? 0.3 : 1.0,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColor.MINT_GREEN.withValues(alpha: 0.12)
                              : AppColor.CARD_BACKGROUND_COLOR,
                          borderRadius: BorderRadius.circular(14),
                          border: isSelected
                              ? Border.all(
                                  color: AppColor.MINT_GREEN.withValues(
                                    alpha: 0.3,
                                  ),
                                )
                              : null,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: _colorsFor(wallet),
                                ),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                wallet.name[0],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    wallet.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatCurrency(
                                wallet.openingBalance,
                                showDecimals: true,
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _selectDate() {
    AppDateTimePickerSheet.show(
      context: context,
      mode: AppDateTimePickerMode.date,
      initialDateTime: selectedDateTime,
      onDateTimeSelected: (DateTime newDate) {
        setState(() {
          selectedDateTime = DateTime(
            newDate.year,
            newDate.month,
            newDate.day,
            selectedDateTime.hour,
            selectedDateTime.minute,
          );
        });
      },
    );
  }

  void _selectTime() {
    AppDateTimePickerSheet.show(
      context: context,
      mode: AppDateTimePickerMode.time,
      initialDateTime: selectedDateTime,
      onDateTimeSelected: (DateTime newTime) {
        setState(() {
          selectedDateTime = DateTime(
            selectedDateTime.year,
            selectedDateTime.month,
            selectedDateTime.day,
            newTime.hour,
            newTime.minute,
          );
        });
      },
    );
  }

  Widget _categoryIcon(Category cat) {
    final financeIcon = FinanceIcon.values.firstWhere(
      (e) => e.name == cat.icon,
      orElse: () => FinanceIcon.wallet,
    );
    return financeIcon.svg(
      width: 16,
      height: 16,
      color: Colors.white.withValues(alpha: 0.9),
    );
  }

  void _selectCategory() {
    CategorySelectSheet.show(
      context: context,
      categories: _categories,
      selectedCategory: selectedCategory,
      selectedType: selectedType,
      onCategorySelected: (cat, type) {
        setState(() {
          selectedCategory = cat;
          final t = type.toLowerCase();
          if (t == 'income') {
            selectedType = 'Income';
          } else if (t == 'transfer') {
            selectedType = 'Transfer';
          } else {
            selectedType = 'Expense';
          }
        });
      },
    );
  }

  void _openCalculatorSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return CalculatorSheetContent(
          text: "Transaction amount",
          initialAmount: selectedAmount,
          onConfirmed: (amt) {
            setState(() {
              selectedAmount = amt;
            });
          },
        );
      },
    );
  }

  void _submit() async {
    setState(() {
      _amountError = null;
      _nameError = null;
      _walletError = null;
    });

    bool isValid = true;

    if (selectedAmount <= 0) {
      setState(() {
        _amountError = 'Please enter a valid amount';
      });
      isValid = false;
    }

    if (selectedType != 'Transfer' && title.trim().isEmpty) {
      setState(() {
        _nameError = 'Please enter a transaction name';
      });
      isValid = false;
    }

    if (!isValid) return;

    final activeWallet = _wallets[selectedWalletIdx];

    if (widget.upiUri != null) {
      try {
        final scannedUri = Uri.parse(widget.upiUri!);
        final Map<String, String> queryParams = Map.from(
          scannedUri.queryParameters,
        );
        queryParams['am'] = selectedAmount.toStringAsFixed(2);
        queryParams['pn'] = title.trim();
        queryParams['tn'] = note.trim();
        final updatedUri = Uri(
          scheme: 'upi',
          host: 'pay',
          queryParameters: queryParams,
        );
        _showUpiAppChooser(updatedUri.toString());
      } catch (_) {
        _showUpiAppChooser(widget.upiUri!);
      }
      return;
    }

    final List<String> tags = tagsInput
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    bool success = false;

    if (widget.transactionToEdit != null) {
      final oldTx = widget.transactionToEdit!;
      final destWallet = selectedType == "Transfer"
          ? _wallets[selectedDestWalletIdx]
          : null;

      final TransactionType tType;
      if (selectedType == "Income") {
        tType = TransactionType.income;
      } else if (selectedType == "Expense") {
        tType = TransactionType.expense;
      } else if (selectedType == "Transfer") {
        tType = TransactionType.transfer;
      } else {
        tType = TransactionType.expense;
      }

      final newTx = Transaction(
        id: oldTx.id,
        amount: selectedAmount,
        type: tType,
        status: oldTx.status,
        description: title.trim().isEmpty
            ? (selectedType == "Transfer"
                  ? 'Transfer to ${destWallet?.name}'
                  : 'Transaction')
            : title.trim() +
                  (note.trim().isNotEmpty ? ' - ${note.trim()}' : ''),
        dateTime: selectedDateTime,
        walletId: activeWallet.id,
        toWalletId: destWallet?.id,
        categoryId: selectedCategory?.id,
        adjustment: oldTx.adjustment,
        upiDetailsId: oldTx.upiDetailsId,
        linkedTransactionId: oldTx.linkedTransactionId,
      );

      success = await TransactionService.instance.updateTransaction(
        oldTx,
        newTx,
      );
    } else {
      if (selectedType == "Transfer") {
        final destWallet = _wallets[selectedDestWalletIdx];
        success = await TransactionService.instance.addTransfer(
          fromWalletId: activeWallet.id,
          toWalletId: destWallet.id,
          title: title.trim().isEmpty
              ? 'Transfer to ${destWallet.name}'
              : title.trim(),
          amount: selectedAmount,
          note: note.trim().isEmpty ? null : note.trim(),
          tags: tags,
          transactionDate: selectedDateTime,
        );
      } else {
        success = await TransactionService.instance.addTransaction(
          walletId: activeWallet.id,
          title: title.trim(),
          amount: selectedAmount,
          type: selectedType,
          categoryId: selectedCategory?.id ?? 'default_food',
          categoryName: selectedCategory?.title ?? 'Food & Dining',
          note: note.trim().isEmpty ? null : note.trim(),
          tags: tags,
          goal: null,
          transactionDate: selectedDateTime,
        );
      }
    }

    if (success && mounted) {
      context.pop(true);
    } else {
      setState(() {
        _walletError = 'Failed to save transaction. Check wallet balance.';
      });
    }
  }

  void _showUpiAppChooser(String finalCode) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(sheetContext).padding.bottom + 20,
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
                'Select App to Complete Payment',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (isLoadingApps)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.0),
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColor.MINT_GREEN,
                      ),
                    ),
                  ),
                )
              else if (installedUpiApps.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColor.CARD_BACKGROUND_COLOR,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: Colors.white38,
                        size: 24,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No UPI Apps Found',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'We couldn\'t detect any supported UPI apps. You can simulate a successful transaction for testing.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 11,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      AppButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _showPaymentSimulated(finalCode);
                        },
                        text: 'Simulate Payment Success',
                      ),
                    ],
                  ),
                ),
              ] else ...[
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const ClampingScrollPhysics(),
                    itemCount: installedUpiApps.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (ctx, index) {
                      final app = installedUpiApps[index];
                      final iconWidget = Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          app.icon,
                          color: AppColor.MINT_GREEN,
                          size: 16,
                        ),
                      );

                      return GestureDetector(
                        onTap: () async {
                          Navigator.of(sheetContext).pop();
                          try {
                            String targetUriString = finalCode;
                            if (Platform.isAndroid) {
                              final String queryPart = finalCode.substring(10);
                              targetUriString =
                                  'intent://pay$queryPart#Intent;scheme=upi;package=${app.appUri};end';
                            } else if (Platform.isIOS) {
                              final String cleanScheme = app.scheme.replaceAll(
                                '://',
                                '',
                              );
                              targetUriString = finalCode.replaceAll(
                                'upi://pay',
                                '$cleanScheme://upi/pay',
                              );
                            }

                            final success = await launchUrl(
                              Uri.parse(targetUriString),
                              mode: LaunchMode.externalApplication,
                            );

                            if (!success) {
                              throw 'launchUrl returned false';
                            }

                            _showPaymentSimulated(finalCode);
                          } catch (e) {
                            _showPaymentSimulated(finalCode);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.CARD_BACKGROUND_COLOR,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                          child: Row(
                            children: [
                              iconWidget,
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  app.displayName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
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
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showPaymentSimulated(String code) async {
    final activeWallet = _wallets[selectedWalletIdx];
    final List<String> tags = tagsInput
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (!tags.contains('qr-pay')) tags.add('qr-pay');
    if (!tags.contains('upi')) tags.add('upi');

    await TransactionService.instance.addTransaction(
      walletId: activeWallet.id,
      title: title.trim().isEmpty ? 'UPI Merchant' : title.trim(),
      amount: selectedAmount,
      type: 'Expense',
      categoryId: selectedCategory?.id ?? 'default_food',
      categoryName: selectedCategory?.title ?? 'Food & Dining',
      tags: tags,
      status: TransactionStatus.pending,
      transactionDate: selectedDateTime,
      goal: null,
    );

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: AppColor.CARD_BACKGROUND_COLOR,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColor.MINT_GREEN,
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Payment Successful',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Simulated payment using scanned QR code. Yet to confirm.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Paid to',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.4),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              title.trim().isEmpty
                                  ? 'UPI Merchant'
                                  : title.trim(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Amount',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.4),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              formatCurrency(
                                selectedAmount,
                                showDecimals: true,
                              ),
                              style: const TextStyle(
                                color: AppColor.MINT_GREEN,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      context.pop(true);
                    },
                    text: 'Done',
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingWallets || _isLoadingCategories) {
      return const Scaffold(
        backgroundColor: AppColor.BACKGROUND_COLOR,
        body: Center(child: CupertinoActivityIndicator(color: Colors.white)),
      );
    }

    if (_wallets.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColor.BACKGROUND_COLOR,
        body: Center(
          child: Text(
            'Create a wallet first.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final activeWallet = _wallets[selectedWalletIdx];
    final destWallet = _wallets.length > selectedDestWalletIdx
        ? _wallets[selectedDestWalletIdx]
        : _wallets.first;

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
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: statusBarHeight + 72 + 10,
              bottom: MediaQuery.of(context).padding.bottom + 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Transaction Amount card at the top
                GestureDetector(
                  onTap: _openCalculatorSheet,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 24,
                      horizontal: 16,
                    ),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.02),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _amountError != null
                            ? AppColor.ROSE_RED
                            : Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'TRANSACTION AMOUNT',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.35),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            const Text(
                              '₹',
                              style: TextStyle(
                                color: AppColor.MINT_GREEN,
                                fontSize: 32,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formatCurrency(
                                selectedAmount,
                                showDecimals: true,
                              ).replaceAll('₹', '').replaceAll('\$', ''),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 48,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1.0,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                _buildInlineError(_amountError),
                const SizedBox(height: 4),

                // 2. Transaction type segment tabs
                AppTabSelector(
                  selectedTab: selectedType,
                  tabs: const ['Expense', 'Income', 'Transfer'],
                  onTabSelected: (val) {
                    setState(() {
                      selectedType = val;
                      final list = _categories
                          .where(
                            (c) => c.type.toLowerCase() == val.toLowerCase(),
                          )
                          .toList();
                      if (list.isNotEmpty) {
                        selectedCategory = list.first;
                      }
                    });
                  },
                ),
                const SizedBox(height: 20),

                // 3. Information Card (Name, Category)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColor.CARD_BACKGROUND_COLOR,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.03),
                    ),
                  ),
                  child: Column(
                    spacing: 16,
                    children: [
                      AppTextField(
                        controller: _titleController,
                        label: 'Transaction Name',
                        hint: selectedType == 'Transfer'
                            ? 'e.g. Monthly Savings transfer'
                            : 'e.g. Starbucks Lunch',
                        onChanged: (val) => setState(() => title = val),
                        errorText: _nameError,
                      ),
                      if (selectedType != 'Transfer')
                        AppSelectField(
                          label: 'Category',
                          value: selectedCategory?.title ?? 'None',
                          prefixIcon: selectedCategory != null
                              ? _categoryIcon(selectedCategory!)
                              : null,
                          onTap: _selectCategory,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 4. Accounts & Dates Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColor.CARD_BACKGROUND_COLOR,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.03),
                    ),
                  ),
                  child: Column(
                    spacing: 16,
                    children: [
                      if (selectedType != 'Transfer') ...[
                        AppSelectField(
                          label: 'Funding Account',
                          value: activeWallet.name,
                          prefixIcon: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _colorsFor(activeWallet),
                              ),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              activeWallet.name[0],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          onTap: () => _selectWallet(isSource: true),
                          errorText: _walletError,
                        ),
                      ] else ...[
                        AppSelectField(
                          label: 'Source Account',
                          value: activeWallet.name,
                          prefixIcon: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _colorsFor(activeWallet),
                              ),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              activeWallet.name[0],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          onTap: () => _selectWallet(isSource: true),
                        ),
                        AppSelectField(
                          label: 'Destination Account',
                          value: destWallet.name,
                          prefixIcon: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _colorsFor(destWallet),
                              ),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              destWallet.name[0],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          onTap: () => _selectWallet(isSource: false),
                          errorText: _walletError,
                        ),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: AppSelectField(
                              label: 'Date',
                              value: formattedDate,
                              onTap: _selectDate,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppSelectField(
                              label: 'Time',
                              value: formattedTime,
                              onTap: _selectTime,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 5. Remarks, Goals & Tags Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColor.CARD_BACKGROUND_COLOR,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.03),
                    ),
                  ),
                  child: Column(
                    spacing: 16,
                    children: [
                      AppTextField(
                        controller: _noteController,
                        label: 'Notes / Remarks',
                        hint: 'e.g. Spent with John',
                        onChanged: (val) => setState(() => note = val),
                      ),
                      AppTextField(
                        label: 'Tags',
                        hint: 'e.g. food, travel, work',
                        onChanged: (val) => setState(() => tagsInput = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                AppButton(
                  onPressed: _submit,
                  text: widget.transactionToEdit != null
                      ? 'Save Changes'
                      : 'Save Transaction',
                ),
                const SizedBox(height: 20),
              ],
            ),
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
                    left: 20,
                    right: 20,
                    bottom: 14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            widget.transactionToEdit != null
                                ? 'Edit Transaction'
                                : 'Add Transaction',
                            style: const TextStyle(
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
