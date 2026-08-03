import 'dart:ui';
import 'package:expend/constants/colors.dart';
import 'package:expend/constants/size.dart';
import 'package:expend/layout/main.dart';
import 'package:expend/widgets/navbar.dart';
import 'package:expend/utils/decimal_text.dart';
import 'package:expend/utils/currency_formatter.dart';
import 'package:expend/services/wallet.service.dart';
import 'package:expend/services/transaction.service.dart';
import 'package:expend/repositories/category.repository.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/model/transaction.model.dart';
import 'package:expend/model/category.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<Wallet> _wallets = [];
  List<Transaction> _transactions = [];
  List<Category> _categories = [];
  bool _isLoading = true;
  int selectedDay = DateTime.now().day;
  TransactionType _selectedType = TransactionType.expense;

  // Default range is last 7 days
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 6)),
    end: DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    selectedDay = DateTime.now().day;
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final wallets = await WalletService.instance.getWallets();
      final transactions = await TransactionService.instance.getTransactions();
      final categories = await CategoryRepository.instance.getAllCategories();
      setState(() {
        _wallets = wallets;
        _transactions = transactions;
        _categories = categories;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  String _getWeekdayNameShort(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _formatDateRangeLabel(DateTimeRange range) {
    final startLabel =
        "${_getMonthName(range.start.month).substring(0, 3)} ${range.start.day}";
    final endLabel =
        "${_getMonthName(range.end.month).substring(0, 3)} ${range.end.day}";
    return "$startLabel - $endLabel";
  }

  IconData _getCategoryIcon(String iconName) {
    switch (iconName) {
      case 'shoppingCart':
        return Icons.shopping_cart_rounded;
      case 'arrowLeftRight':
        return Icons.swap_horiz_rounded;
      case 'shoppingBag':
        return Icons.shopping_bag_rounded;
      case 'receipt':
        return Icons.receipt_long_rounded;
      case 'coins':
        return Icons.monetization_on_rounded;
      case 'wallet':
        return Icons.account_balance_wallet_rounded;
      case 'landmark':
        return Icons.account_balance_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  Future<void> _selectDateRange() async {
    HapticFeedback.mediumImpact();
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: _dateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: _selectedType == TransactionType.expense
                  ? AppColor.ROSE_RED
                  : AppColor.MINT_GREEN,
              onPrimary: Colors.black,
              surface: AppColor.CARD_BACKGROUND_COLOR,
              onSurface: Colors.white,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _dateRange) {
      setState(() {
        _dateRange = picked;
        // Default selected day in heatmap to the start day of the range
        selectedDay = picked.start.day;
      });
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

    if (_isLoading) {
      return MainLayout(
        navbar: const Navbar(index: 1),
        screen: Scaffold(
          backgroundColor: AppColor.BACKGROUND_COLOR,
          body: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white30),
            ),
          ),
        ),
      );
    }

    final Color activeColor = _selectedType == TransactionType.expense
        ? AppColor.ROSE_RED
        : AppColor.MINT_GREEN;

    // 1. Calculate Available Balance (Overall)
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

    // 2. Calculate Daily Spending/Income for the selected Date Range
    final int daysCount = _dateRange.duration.inDays + 1;
    final List<double> spendings = List.filled(daysCount, 0.0);

    for (int i = 0; i < daysCount; i++) {
      final DateTime day = _dateRange.start.add(Duration(days: i));
      double daySum = 0.0;
      for (final tx in _transactions) {
        if (tx.type == _selectedType &&
            tx.dateTime.year == day.year &&
            tx.dateTime.month == day.month &&
            tx.dateTime.day == day.day) {
          daySum += tx.amount;
        }
      }
      spendings[i] = daySum;
    }

    final double maxSpending = spendings.fold(
      0.0,
      (max, val) => val > max ? val : max,
    );

    // Calculate total spending/income in this date range
    final double totalRangeSpending = spendings.fold(
      0.0,
      (sum, val) => sum + val,
    );

    final List<Map<String, dynamic>> chartData = [];
    final DateTime now = DateTime.now();

    for (int i = 0; i < daysCount; i++) {
      final DateTime day = _dateRange.start.add(Duration(days: i));
      final double fraction = maxSpending > 0
          ? (spendings[i] / maxSpending)
          : 0.0;
      final bool isToday =
          day.year == now.year && day.month == now.month && day.day == now.day;

      chartData.add({
        'label': "${_getWeekdayNameShort(day.weekday)} ${day.day}",
        'value': fraction.clamp(0.02, 1.0),
        'type': isToday ? 'gradient' : 'stripes',
        'amount': spendings[i],
      });
    }

    // 3. Category Split Calculations for selected Date Range
    final Map<String, double> categorySpendings = {};
    for (final tx in _transactions) {
      if (tx.type == _selectedType &&
          tx.dateTime.isAfter(
            _dateRange.start.subtract(const Duration(seconds: 1)),
          ) &&
          tx.dateTime.isBefore(_dateRange.end.add(const Duration(days: 1)))) {
        final String catId = tx.categoryId ?? 'uncategorized';
        categorySpendings[catId] =
            (categorySpendings[catId] ?? 0.0) + tx.amount;
      }
    }

    final List<Map<String, dynamic>> categorySplit = [];
    categorySpendings.forEach((catId, totalSpent) {
      final Category? category = _categories.firstWhere(
        (c) => c.id == catId,
        orElse: () => _categories.firstWhere((c) => c.id == 'default_food'),
      );
      categorySplit.add({
        'id': catId,
        'title':
            category?.title ??
            (catId == 'uncategorized' ? 'Uncategorized' : 'Other'),
        'icon': category?.icon ?? 'shoppingCart',
        'amount': totalSpent,
      });
    });

    // Sort categorySplit by amount descending
    categorySplit.sort(
      (a, b) => (b['amount'] as double).compareTo(a['amount'] as double),
    );

    final List<Color> themePalette = [
      const Color(0xFFFF7B52), // Peach (from PRIMARY_GRADIENT)
      const Color(0xFF4FA0F9), // Cyan (from PRIMARY_GRADIENT)
      AppColor.MINT_GREEN,
      AppColor.ROSE_RED,
      const Color(0xFF9E9E9E), // Muted grey
    ];

    // 4. Heatmap Calculations (Reflected to start month of selected range)
    final DateTime heatmapRefDate = _dateRange.start;
    final int daysInMonth = DateTime(
      heatmapRefDate.year,
      heatmapRefDate.month + 1,
      0,
    ).day;
    final int offset =
        DateTime(heatmapRefDate.year, heatmapRefDate.month, 1).weekday -
        1; // 0 = Mon, 6 = Sun

    final Map<int, double> monthSpendings = {};
    for (int day = 1; day <= daysInMonth; day++) {
      double daySum = 0.0;
      for (final tx in _transactions) {
        if (tx.type == _selectedType &&
            tx.dateTime.year == heatmapRefDate.year &&
            tx.dateTime.month == heatmapRefDate.month &&
            tx.dateTime.day == day) {
          daySum += tx.amount;
        }
      }
      monthSpendings[day] = daySum;
    }

    final double maxMonthSpending = monthSpendings.values.fold(
      0.0,
      (max, val) => val > max ? val : max,
    );

    final double selectedSpending = monthSpendings[selectedDay] ?? 0.0;

    final double screenWidth = MediaQuery.of(context).size.width;
    final double totalAvailableWidth =
        screenWidth -
        (AppSize.SCREEN_PADDING * 2) -
        (AppSize.CARD_PADDING_HORIZONTAL * 2) -
        16.0;

    // Snapping scroll constants: show exactly 7 items per page
    final int pagesCount = (chartData.length / 7).ceil();
    final double barSpacing = 12.0;
    final double totalSpacing = (7 - 1) * barSpacing;
    final double widthOfBar = (totalAvailableWidth - totalSpacing) / 7;

    final double totalHeatmapWidth =
        screenWidth -
        2 * AppSize.SCREEN_PADDING -
        2 * AppSize.CARD_PADDING_HORIZONTAL;
    final double cellWidth = (totalHeatmapWidth - 6 * 8) / 7;

    return MainLayout(
      navbar: Navbar(index: 1, onAddTransaction: _loadData),
      screen: Scaffold(
        backgroundColor: AppColor.BACKGROUND_COLOR,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text(
            "Analytics",
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.95),
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
            ),
          ),
          leadingWidth: 54,
          leading: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    context.go('/dashboard');
                  }
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: TextButton.icon(
                onPressed: _selectDateRange,
                icon: Icon(
                  Icons.calendar_today_rounded,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 14,
                ),
                label: Text(
                  _formatDateRangeLabel(_dateRange),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.6),
                      Colors.black.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: AppSize.SCREEN_PADDING,
            right: AppSize.SCREEN_PADDING,
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 12,
            bottom: 120,
          ),
          child: Column(
            spacing: 16,
            children: [
              // Income / Expense Sliding Toggle Selector
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColor.CARD_BACKGROUND_COLOR,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _selectedType = TransactionType.expense;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _selectedType == TransactionType.expense
                                ? AppColor.ROSE_RED.withValues(alpha: 0.15)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              "Expenses",
                              style: TextStyle(
                                color: _selectedType == TransactionType.expense
                                    ? AppColor.ROSE_RED
                                    : Colors.white.withValues(alpha: 0.4),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _selectedType = TransactionType.income;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _selectedType == TransactionType.income
                                ? AppColor.MINT_GREEN.withValues(alpha: 0.15)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              "Income",
                              style: TextStyle(
                                color: _selectedType == TransactionType.income
                                    ? AppColor.MINT_GREEN
                                    : Colors.white.withValues(alpha: 0.4),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Available Balance & Weekly Spend Chart
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColor.CARD_BACKGROUND_COLOR,
                  borderRadius: BorderRadius.circular(
                    AppSize.CARD_BORDER_RADIUS,
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.CARD_PADDING_HORIZONTAL,
                    vertical: AppSize.CARD_PADDING_VERTICAL,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedType == TransactionType.expense
                                ? "Total Spending"
                                : "Total Earned",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.45),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          buildMutedDecimalText(
                            formatCurrency(
                              totalRangeSpending,
                              showDecimals: true,
                            ),
                            fontSize: 32,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.5,
                            baseColor: activeColor,
                            decimalColor: activeColor.withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                "Available Balance: ",
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              buildMutedDecimalText(
                                formatCurrency(
                                  totalBalance,
                                  showDecimals: true,
                                ),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                baseColor: Colors.white.withValues(alpha: 0.6),
                                decimalColor: Colors.white.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 240,
                        child: PageView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: pagesCount,
                          onPageChanged: (index) {
                            HapticFeedback.selectionClick();
                          },
                          itemBuilder: (context, pageIndex) {
                            final startIndex = pageIndex * 7;
                            final endIndex = (startIndex + 7).clamp(
                              0,
                              chartData.length,
                            );
                            final pageData = chartData.sublist(
                              startIndex,
                              endIndex,
                            );

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  ...pageData
                                      .map(
                                        (data) => _buildChartBar(
                                          data,
                                          widthOfBar,
                                          activeColor,
                                        ),
                                      )
                                      .toList(),
                                  if (pageData.length < 7)
                                    ...List.generate(
                                      7 - pageData.length,
                                      (_) => SizedBox(width: widthOfBar),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Spending/Income Heatmap Card
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColor.CARD_BACKGROUND_COLOR,
                  borderRadius: BorderRadius.circular(
                    AppSize.CARD_BORDER_RADIUS,
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSize.CARD_PADDING_HORIZONTAL,
                  vertical: AppSize.CARD_PADDING_VERTICAL,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedType == TransactionType.expense
                              ? "Spending Heatmap"
                              : "Income Heatmap",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          "${_getMonthName(heatmapRefDate.month)} ${heatmapRefDate.year}",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((day) {
                        return SizedBox(
                          width: cellWidth,
                          child: Center(
                            child: Text(
                              day,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.3),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(5, (weekIndex) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(7, (dayOfWeekIndex) {
                            final int cellIndex =
                                weekIndex * 7 + dayOfWeekIndex;
                            final int dayNumber = cellIndex - offset + 1;

                            if (dayNumber < 1 || dayNumber > daysInMonth) {
                              return SizedBox(
                                width: cellWidth,
                                height: cellWidth,
                              );
                            }

                            final double spending =
                                monthSpendings[dayNumber] ?? 0.0;
                            final double intensity = maxMonthSpending > 0
                                ? (spending / maxMonthSpending)
                                : 0.0;
                            final bool isSelected = dayNumber == selectedDay;

                            // Check if day falls within currently selected _dateRange
                            final DateTime currentCellDate = DateTime(
                              heatmapRefDate.year,
                              heatmapRefDate.month,
                              dayNumber,
                            );
                            final bool isInActiveRange =
                                (currentCellDate.isAfter(
                                  _dateRange.start.subtract(
                                    const Duration(seconds: 1),
                                  ),
                                ) &&
                                currentCellDate.isBefore(
                                  _dateRange.end.add(const Duration(days: 1)),
                                ));

                            Color cellColor;
                            Color textColor;
                            if (spending == 0) {
                              cellColor = Colors.white.withValues(alpha: 0.02);
                              textColor = isSelected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.15);
                            } else {
                              cellColor = activeColor.withValues(
                                alpha: 0.15 + 0.85 * intensity,
                              );
                              textColor = isSelected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.4);
                            }

                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                setState(() {
                                  selectedDay = dayNumber;
                                });
                              },
                              child: Container(
                                width: cellWidth,
                                height: cellWidth,
                                decoration: BoxDecoration(
                                  color: cellColor,
                                  borderRadius: BorderRadius.circular(8),
                                  border: isSelected
                                      ? Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.95,
                                          ),
                                          width: 2,
                                        )
                                      : (isInActiveRange
                                            ? Border.all(
                                                color: activeColor.withValues(
                                                  alpha: 0.4,
                                                ),
                                                width: 1,
                                                style: BorderStyle.solid,
                                              )
                                            : null),
                                  boxShadow: isSelected && spending > 0
                                      ? [
                                          BoxShadow(
                                            color: activeColor.withValues(
                                              alpha: 0.35,
                                            ),
                                            blurRadius: 8,
                                            spreadRadius: 1,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    "$dayNumber",
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 12,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    }),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          (selectedSpending > 0
                                                  ? activeColor
                                                  : Colors.white)
                                              .withValues(alpha: 0.08),
                                      border: Border.all(
                                        color:
                                            (selectedSpending > 0
                                                    ? activeColor
                                                    : Colors.white)
                                                .withValues(alpha: 0.15),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.calendar_today_rounded,
                                      color: selectedSpending > 0
                                          ? activeColor
                                          : Colors.white.withValues(alpha: 0.4),
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "Selected Day",
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.4,
                                          ),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        "${_getMonthName(heatmapRefDate.month)} $selectedDay, ${heatmapRefDate.year}",
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.85,
                                          ),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _selectedType == TransactionType.expense
                                        ? "Amount Spent"
                                        : "Amount Earned",
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.4,
                                      ),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  selectedSpending > 0
                                      ? buildMutedDecimalText(
                                          formatCurrency(
                                            selectedSpending,
                                            showDecimals: true,
                                          ),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.5,
                                          baseColor: activeColor,
                                        )
                                      : Text(
                                          _selectedType ==
                                                  TransactionType.expense
                                              ? "No spending"
                                              : "No income",
                                          style: TextStyle(
                                            color: Colors.white.withValues(
                                              alpha: 0.35,
                                            ),
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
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
                  ],
                ),
              ),

              // Category Wise split section
              if (categorySplit.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColor.CARD_BACKGROUND_COLOR,
                    borderRadius: BorderRadius.circular(
                      AppSize.CARD_BORDER_RADIUS,
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.CARD_PADDING_HORIZONTAL,
                    vertical: AppSize.CARD_PADDING_VERTICAL,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedType == TransactionType.expense
                            ? "Category Breakdowns"
                            : "Category Income Splits",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ...List.generate(categorySplit.length, (index) {
                        final item = categorySplit[index];
                        final double amount = item['amount'] as double;
                        final double percentage = totalRangeSpending > 0
                            ? (amount / totalRangeSpending)
                            : 0.0;
                        final Color color =
                            themePalette[index % themePalette.length];

                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == categorySplit.length - 1
                                ? 0.0
                                : 16.0,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  _getCategoryIcon(item['icon'] as String),
                                  color: color,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item['title'] as String,
                                          style: TextStyle(
                                            color: Colors.white.withValues(
                                              alpha: 0.75,
                                            ),
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: -0.5,
                                          ),
                                        ),
                                        buildMutedDecimalText(
                                          formatCurrency(
                                            amount,
                                            showDecimals: true,
                                          ),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.5,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Stack(
                                      children: [
                                        Container(
                                          height: 6,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.04,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              3,
                                            ),
                                          ),
                                        ),
                                        FractionallySizedBox(
                                          widthFactor: percentage,
                                          child: Container(
                                            height: 6,
                                            decoration: BoxDecoration(
                                              color: color,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: color.withValues(
                                                    alpha: 0.3,
                                                  ),
                                                  blurRadius: 4,
                                                  offset: const Offset(0, 1),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartBar(
    Map<String, dynamic> data,
    double widthOfBar,
    Color activeColor,
  ) {
    final label = data['label'] as String;
    final value = data['value'] as double;
    final type = data['type'] as String;
    final isSelected = type == 'gradient';

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          height: 180,
          width: widthOfBar,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(widthOfBar / 2),
            border: isSelected
                ? Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 1,
                  )
                : null,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.15),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              FractionallySizedBox(
                heightFactor: value,
                widthFactor: 1.0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widthOfBar / 2),
                  child: isSelected
                      ? Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: AppColor.PRIMARY_GRADIENT,
                            ),
                          ),
                        )
                      : CustomPaint(
                          painter: StripesPainter(
                            color: activeColor.withValues(alpha: 0.35),
                            strokeWidth: 1.5,
                            gap: 4.5,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.95)
                : Colors.white.withValues(alpha: 0.35),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class StripesPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;

  StripesPainter({required this.color, this.strokeWidth = 1.5, this.gap = 4.5});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final double step = strokeWidth + gap;
    for (double i = -size.height; i < size.width + size.height; i += step) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant StripesPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.gap != gap;
  }
}
