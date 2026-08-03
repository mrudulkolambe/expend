import 'package:expend/constants/colors.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/services/wallet.service.dart';
import 'package:expend/utils/currency_formatter.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:expend/utils/decimal_text.dart';
import 'package:expend/widgets/textfield.dart';
import 'package:expend/widgets/button.dart';
import 'package:expend/widgets/date_time_picker.dart';
import 'package:expend/widgets/calculator_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddWalletSheet extends StatefulWidget {
  final VoidCallback onAdded;
  final ScrollController? scrollController;
  final Wallet? wallet;

  const AddWalletSheet({
    super.key,
    required this.onAdded,
    this.scrollController,
    this.wallet,
  });

  @override
  State<AddWalletSheet> createState() => _AddWalletSheetState();
}

class _AddWalletSheetState extends State<AddWalletSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'My Card');
  final _balanceController = TextEditingController(text: '1000.00');
  double _balanceAmount = 1000.00;

  final _billingCycleController = TextEditingController(
    text: _AddWalletSheetState._formatDate(DateTime.now()),
  );
  final _outstandingController = TextEditingController(text: '0.00');
  final _limitController = TextEditingController(text: '5000.00');

  String _selectedType = 'Debit';
  int _selectedColorIndex = 0;
  int _selectedIconIndex = 0;
  DateTime _selectedBillingDate = DateTime.now();

  final List<List<Color>> _gradientPresets = [
    [const Color(0xFF0F172A), const Color(0xFF1E293B)],
    [const Color(0xFF171717), const Color(0xFF262626)],
    [const Color(0xFF1E3A8A), const Color(0xFF0D9488)],
    [const Color(0xFF4F46E5), const Color(0xFF7C3AED)],
    [const Color(0xFFDC2626), const Color(0xFFF97316)],
    [const Color(0xFF059669), const Color(0xFF10B981)],
  ];

  @override
  void initState() {
    super.initState();
    if (widget.wallet != null) {
      final w = widget.wallet!;
      _nameController.text = w.name;
      _selectedType = w.type == WalletType.creditCard
          ? 'Credit'
          : w.type == WalletType.debitCard
          ? 'Debit'
          : w.type == WalletType.bankAccount
          ? 'Bank'
          : 'Cash';
      _balanceAmount = w.openingBalance;
      _balanceController.text = w.openingBalance.toStringAsFixed(2);
      if (w.creditLimit != null) {
        _limitController.text = w.creditLimit!.toStringAsFixed(2);
      }
      if (w.outstandingBalance != null) {
        _outstandingController.text = w.outstandingBalance!.toStringAsFixed(2);
      }
      if (w.billingDate != null) {
        final now = DateTime.now();
        int day = w.billingDate!;
        int maxDays = DateUtils.getDaysInMonth(now.year, now.month);
        if (day > maxDays) day = maxDays;
        _selectedBillingDate = DateTime(now.year, now.month, day);
        _billingCycleController.text = _formatDate(_selectedBillingDate);
      }
      final iconEnum = FinanceIcon.values.firstWhere(
        (e) => e.name == w.icon,
        orElse: () => FinanceIcon.wallet,
      );
      _selectedIconIndex = FinanceIcon.values.indexOf(iconEnum);
    } else {
      _balanceAmount = double.tryParse(_balanceController.text) ?? 1000.00;
    }
    _nameController.addListener(_updateState);
    _balanceController.addListener(_updateState);
    _limitController.addListener(_updateState);
    _outstandingController.addListener(_updateState);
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
          initialAmount: _balanceAmount,
          onConfirmed: (val) {
            setState(() {
              _balanceAmount = val;
              _balanceController.text = val.toStringAsFixed(2);
            });
          },
        );
      },
    );
  }

  void _showOutstandingCalculatorSheet() {
    HapticFeedback.mediumImpact();
    final double initial =
        double.tryParse(_outstandingController.text.replaceAll(',', '')) ?? 0.0;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return CalculatorSheetContent(
          text: "Outstanding balance",
          initialAmount: initial,
          onConfirmed: (val) {
            setState(() {
              _outstandingController.text = val.toStringAsFixed(2);
            });
          },
        );
      },
    );
  }

  void _showLimitCalculatorSheet() {
    HapticFeedback.mediumImpact();
    final double initial =
        double.tryParse(_limitController.text.replaceAll(',', '')) ?? 5000.0;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return CalculatorSheetContent(
          text: "Credit limit",
          initialAmount: initial,
          onConfirmed: (val) {
            setState(() {
              _limitController.text = val.toStringAsFixed(2);
            });
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.removeListener(_updateState);
    _balanceController.removeListener(_updateState);
    _limitController.removeListener(_updateState);
    _outstandingController.removeListener(_updateState);
    _nameController.dispose();
    _balanceController.dispose();
    _billingCycleController.dispose();
    _outstandingController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  void _updateState() {
    setState(() {});
  }

  Widget _selectedIconWidget() {
    final financeIcon = FinanceIcon.values[_selectedIconIndex];
    return financeIcon.svg(
      width: 20,
      height: 20,
      color: Colors.white.withValues(alpha: 0.9),
    );
  }

  String _formatCurrencyText(String val) {
    final clean = val.replaceAll('₹', '').replaceAll(',', '');
    final parsed = double.tryParse(clean) ?? 0.0;
    return formatCurrency(parsed, showDecimals: true);
  }

  static String _formatDate(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  void _selectBillingCycleDate(BuildContext context) {
    AppDateTimePickerSheet.show(
      context: context,
      mode: AppDateTimePickerMode.date,
      initialDateTime: _selectedBillingDate,
      onDateTimeSelected: (DateTime selected) {
        setState(() {
          _selectedBillingDate = selected;
          _billingCycleController.text = _formatDate(selected);
        });
      },
    );
  }

  WalletType _walletTypeFrom(String label) {
    if (label == 'Credit') return WalletType.creditCard;
    if (label == 'Debit') return WalletType.debitCard;
    if (label == 'Bank') return WalletType.bankAccount;
    return WalletType.cash;
  }

  void _showIconSelectionSheet() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColor.CARD_BACKGROUND_COLOR,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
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
                'Select Card Icon',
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
                    children: FinanceIcon.values.asMap().entries.map((entry) {
                      final index = entry.key;
                      final financeIcon = entry.value;
                      final isSelected = index == _selectedIconIndex;

                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _selectedIconIndex = index;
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
        );
      },
    );
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();
      final isCredit = _selectedType == 'Credit';
      final rawBalance =
          double.tryParse(_balanceController.text.replaceAll(',', '')) ?? 0.0;
      final rawLimit =
          double.tryParse(_limitController.text.replaceAll(',', '')) ?? 0.0;
      final rawOutstanding =
          double.tryParse(_outstandingController.text.replaceAll(',', '')) ??
          0.0;

      if (widget.wallet != null) {
        // Edit mode
        // For balance, we should not allow adjustment here.
        final double openingBalance = isCredit
            ? (rawLimit - (widget.wallet!.outstandingBalance ?? 0.0))
            : widget.wallet!.openingBalance;

        final updatedWallet = widget.wallet!.copyWith(
          name: name,
          icon: FinanceIcon.values[_selectedIconIndex].name,
          openingBalance: openingBalance,
          creditLimit: isCredit ? rawLimit : null,
          billingDate: isCredit ? _selectedBillingDate.day : null,
        );

        await WalletService.instance.updateWallet(updatedWallet);
      } else {
        // Create mode
        final calculatedOpeningBalance = isCredit
            ? (rawLimit - rawOutstanding)
            : rawBalance;

        final wallet = Wallet(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          type: _walletTypeFrom(_selectedType),
          openingBalance: calculatedOpeningBalance,
          icon: FinanceIcon.values[_selectedIconIndex].name,
          creditLimit: isCredit ? rawLimit : null,
          outstandingBalance: isCredit ? rawOutstanding : null,
          billingDate: isCredit ? _selectedBillingDate.day : null,
        );

        await WalletService.instance.createWallet(wallet);
      }
      widget.onAdded();
    }
  }

  List<Color> _colorsForPreview() {
    return _gradientPresets[_selectedColorIndex];
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colorsForPreview();
    final title = _nameController.text.isEmpty
        ? 'New Wallet'
        : _nameController.text;
    final isCredit = _selectedType == 'Credit';
    final balance = isCredit
        ? formatCurrency(
            (double.tryParse(_limitController.text.replaceAll(',', '')) ??
                    0.0) -
                (double.tryParse(
                      _outstandingController.text.replaceAll(',', ''),
                    ) ??
                    0.0),
            showDecimals: true,
          )
        : _formatCurrencyText(_balanceController.text);

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColor.CARD_BACKGROUND_COLOR,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.wallet != null ? 'Edit Wallet' : 'Create New Wallet',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.95),
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                    width: 1.0,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: colors,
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
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    spacing: 10,
                                    children: [
                                      _selectedIconWidget(),
                                      Expanded(
                                        child: Text(
                                          title,
                                          style: TextStyle(
                                            color: Colors.white.withValues(
                                              alpha: 0.9,
                                            ),
                                            fontSize: 15,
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
                                const SizedBox(width: 8),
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
                                    _selectedType.toUpperCase(),
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.75,
                                      ),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 32,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFFE8C874),
                                        Color(0xFFC49030),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: CustomPaint(painter: _ChipPainter()),
                                ),
                                const SizedBox(height: 10),
                                buildMutedDecimalText(
                                  balance,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0,
                                  baseColor: Colors.white.withValues(
                                    alpha: 0.95,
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
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                controller: widget.scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.wallet == null) ...[
                        AppTabSelector(
                          selectedTab: _selectedType,
                          tabs: const ['Debit', 'Credit', 'Cash'],
                          onTabSelected: (val) {
                            setState(() {
                              _selectedType = val;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _nameController,
                              label: 'Card Name',
                              hint: 'e.g. Chase Sapphire',
                              validator: (val) =>
                                  val == null || val.trim().isEmpty
                                  ? 'Name is required'
                                  : null,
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
                              child: FinanceIcon.values[_selectedIconIndex].svg(
                                width: 18,
                                height: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (widget.wallet != null) ...[
                        if (_selectedType == 'Credit') ...[
                          AppTextField(
                            controller: _billingCycleController,
                            label: 'Next Billing Date',
                            hint: 'Select Date',
                            readOnly: true,
                            onTap: () => _selectBillingCycleDate(context),
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: _limitController,
                            label: 'Credit Limit (₹)',
                            hint: '5000.00',
                            readOnly: true,
                            onTap: _showLimitCalculatorSheet,
                          ),
                        ],
                      ] else ...[
                        AnimatedCrossFade(
                          firstChild: AppTextField(
                            controller: _balanceController,
                            label: 'Initial Balance (₹)',
                            hint: '0.00',
                            readOnly: true,
                            onTap: _showCalculatorSheet,
                            validator: (val) {
                              if (_selectedType == 'Credit') return null;
                              if (val == null || val.trim().isEmpty) {
                                return 'Balance is required';
                              }
                              final parsed = double.tryParse(
                                val.replaceAll(',', ''),
                              );
                              if (parsed == null) return 'Enter a valid number';
                              return null;
                            },
                          ),
                          secondChild: const SizedBox.shrink(),
                          crossFadeState: _selectedType == 'Credit'
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 260),
                        ),
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Column(
                              children: [
                                AppTextField(
                                  controller: _billingCycleController,
                                  label: 'Next Billing Date',
                                  hint: 'Select Date',
                                  readOnly: true,
                                  onTap: () => _selectBillingCycleDate(context),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: AppTextField(
                                        controller: _outstandingController,
                                        label: 'Outstanding (₹)',
                                        hint: '0.00',
                                        readOnly: true,
                                        onTap: _showOutstandingCalculatorSheet,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: AppTextField(
                                        controller: _limitController,
                                        label: 'Credit Limit (₹)',
                                        hint: '5000.00',
                                        readOnly: true,
                                        onTap: _showLimitCalculatorSheet,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          crossFadeState: _selectedType == 'Credit'
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 260),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        'Card Theme',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 38,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _gradientPresets.length,
                          itemBuilder: (context, index) {
                            final isSelected = _selectedColorIndex == index;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedColorIndex = index);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 12),
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: _gradientPresets[index],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: isSelected
                                    ? Center(
                                        child: Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        onPressed: _submit,
                        text: widget.wallet != null
                            ? 'Save Changes'
                            : 'Add Card',
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppTabSelector extends StatelessWidget {
  final String selectedTab;
  final List<String> tabs;
  final ValueChanged<String> onTabSelected;

  const AppTabSelector({
    super.key,
    required this.selectedTab,
    required this.tabs,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = tab == selectedTab;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTabSelected(tab),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tab,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.black
                        : Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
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
