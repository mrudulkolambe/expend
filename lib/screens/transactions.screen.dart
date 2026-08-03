import 'dart:async';
import 'dart:ui';
import 'package:expend/constants/colors.dart';
import 'package:expend/constants/size.dart';
import 'package:expend/model/transaction.model.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/model/category.model.dart';
import 'package:expend/services/wallet.service.dart';
import 'package:expend/repositories/category.repository.dart';
import 'package:expend/services/transaction.service.dart';
import 'package:expend/widgets/transaction_tile.dart';
import 'package:expend/widgets/button.dart';
import 'package:expend/widgets/textfield.dart';
import 'package:expend/widgets/wallet_select_sheet.dart';
import 'package:expend/widgets/category_multi_select_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final List<Transaction> _transactions = [];
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  // Advanced filters state
  List<String> _selectedWalletIds = [];
  List<String> _selectedCategoryIds = [];
  final TextEditingController _minAmountController = TextEditingController();
  final TextEditingController _maxAmountController = TextEditingController();

  List<Wallet> _allWallets = [];
  List<Category> _allCategories = [];

  int _currentPage = 0;
  final int _pageSize = 20;
  bool _isLoading = false;
  bool _hasMore = true;
  bool _isInitialLoad = true;

  String _selectedFilter = 'all';
  Timer? _debounce;

  final List<Map<String, String>> _filters = [
    {'label': 'All', 'value': 'all'},
    {'label': 'Income', 'value': 'income'},
    {'label': 'Expense', 'value': 'expense'},
    {'label': 'Transfer', 'value': 'transfer'},
  ];

  @override
  void initState() {
    super.initState();
    _loadFilterMetadata();
    _loadNextPage(isRefresh: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _minAmountController.dispose();
    _maxAmountController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadFilterMetadata() async {
    try {
      final wallets = await WalletService.instance.getWallets();
      final categories = await CategoryRepository.instance.getAllCategories();
      if (mounted) {
        setState(() {
          _allWallets = wallets;
          _allCategories = categories;
        });
      }
    } catch (_) {}
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _isLoading || !_hasMore) return;

    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      _loadNextPage();
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _loadNextPage(isRefresh: true);
    });
  }

  bool _hasAdvancedFilters() {
    return _selectedWalletIds.isNotEmpty ||
        _selectedCategoryIds.isNotEmpty ||
        _minAmountController.text.isNotEmpty ||
        _maxAmountController.text.isNotEmpty;
  }

  void _clearAdvancedFilters() {
    setState(() {
      _selectedWalletIds.clear();
      _selectedCategoryIds.clear();
      _minAmountController.clear();
      _maxAmountController.clear();
    });
    _loadNextPage(isRefresh: true);
  }

  Future<void> _loadNextPage({bool isRefresh = false}) async {
    if (_isLoading && !isRefresh) return;

    setState(() {
      _isLoading = true;
      if (isRefresh) {
        _isInitialLoad = true;
      }
    });

    try {
      final nextPage = isRefresh ? 0 : _currentPage + 1;
      final double? minAmount = double.tryParse(_minAmountController.text);
      final double? maxAmount = double.tryParse(_maxAmountController.text);

      final newTransactions = await TransactionService.instance
          .getTransactionsPaginated(
            page: nextPage,
            limit: _pageSize,
            searchQuery: _searchController.text,
            typeFilter: _selectedFilter,
            selectedWalletIds: _selectedWalletIds,
            selectedCategoryIds: _selectedCategoryIds,
            minAmount: minAmount,
            maxAmount: maxAmount,
          );

      if (mounted) {
        setState(() {
          if (isRefresh) {
            _transactions.clear();
            _currentPage = 0;
          } else {
            _currentPage = nextPage;
          }

          _transactions.addAll(newTransactions);
          _hasMore = newTransactions.length == _pageSize;
          _isLoading = false;
          _isInitialLoad = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isInitialLoad = false;
        });
      }
    }
  }

  void _showFilterBottomSheet() {
    HapticFeedback.mediumImpact();

    // Create temporary state variables for editing inside sheet
    List<String> tempWalletIds = List.from(_selectedWalletIds);
    List<String> tempCategoryIds = List.from(_selectedCategoryIds);
    final TextEditingController tempMinController = TextEditingController(
      text: _minAmountController.text,
    );
    final TextEditingController tempMaxController = TextEditingController(
      text: _maxAmountController.text,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            final String walletsSummary = tempWalletIds.isEmpty
                ? 'All Wallets'
                : tempWalletIds.length == 1
                ? _allWallets
                      .firstWhere((w) => w.id == tempWalletIds.first)
                      .name
                : '${tempWalletIds.length} Wallets';

            final String categoriesSummary = tempCategoryIds.isEmpty
                ? 'All Categories'
                : tempCategoryIds.length == 1
                ? _allCategories
                      .firstWhere((c) => c.id == tempCategoryIds.first)
                      .title
                : '${tempCategoryIds.length} Categories';

            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 16,
                bottom:
                    MediaQuery.of(context).viewInsets.bottom +
                    MediaQuery.of(context).padding.bottom +
                    20,
              ),
              decoration: const BoxDecoration(
                color: AppColor.CARD_BACKGROUND_COLOR,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: SingleChildScrollView(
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
                        const Text(
                          'Detailed Filters',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.5,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            setSheetState(() {
                              tempWalletIds.clear();
                              tempCategoryIds.clear();
                              tempMinController.clear();
                              tempMaxController.clear();
                            });
                          },
                          child: Text(
                            'Clear All',
                            style: TextStyle(
                              color: AppColor.ROSE_RED.withValues(alpha: 0.8),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Wallets Picker Row
                    Text(
                      'Wallets',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => WalletSelectSheet.show(
                        context: context,
                        wallets: _allWallets,
                        selectedWalletIds: tempWalletIds,
                        onSelected: (selected) {
                          setSheetState(() {
                            tempWalletIds = selected;
                          });
                        },
                      ),
                      child: _buildPickerRow(value: walletsSummary),
                    ),
                    const SizedBox(height: 16),

                    // Categories Picker Row
                    Text(
                      'Categories',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => CategoryMultiSelectSheet.show(
                        context: context,
                        categories: _allCategories,
                        selectedCategoryIds: tempCategoryIds,
                        onSelected: (selected) {
                          setSheetState(() {
                            tempCategoryIds = selected;
                          });
                        },
                      ),
                      child: _buildPickerRow(value: categoriesSummary),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Min Amount',
                            hint: 'Min Amount',
                            controller: tempMinController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Max Amount',
                            hint: 'Max Amount',
                            controller: tempMaxController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Apply Button
                    AppButton(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        setState(() {
                          _selectedWalletIds = tempWalletIds;
                          _selectedCategoryIds = tempCategoryIds;
                          _minAmountController.text = tempMinController.text;
                          _maxAmountController.text = tempMaxController.text;
                        });
                        Navigator.pop(context);
                        _loadNextPage(isRefresh: true);
                      },
                      text: 'Apply Filters',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPickerRow({required String value}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.CARD_BACKGROUND_COLOR,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            color: Colors.white.withValues(alpha: 0.3),
            size: 14,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.BACKGROUND_COLOR,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 58,
        leading: Center(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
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
        ),
        title: const Text(
          "All Transactions",
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        flexibleSpace: ClipRect(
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
            ),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 8,
        ),
        child: Column(
          children: [
            _buildSearchField(),
            _buildFiltersRow(),
            Expanded(
              child: RefreshIndicator(
                color: AppColor.MINT_GREEN,
                backgroundColor: AppColor.CARD_BACKGROUND_COLOR,
                onRefresh: () => _loadNextPage(isRefresh: true),
                child: _buildContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    final bool hasAdvanced = _hasAdvancedFilters();
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.SCREEN_PADDING,
        vertical: 8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColor.CARD_BACKGROUND_COLOR,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: Colors.white.withValues(alpha: 0.4),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search transactions...',
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _searchController.clear();
                        _loadNextPage(isRefresh: true);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.white.withValues(alpha: 0.6),
                          size: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _showFilterBottomSheet,
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: hasAdvanced
                    ? const LinearGradient(
                        colors: [Color(0xFFFF7B52), Color(0xFF4FA0F9)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: hasAdvanced ? null : AppColor.CARD_BACKGROUND_COLOR,
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Icon(
                Icons.tune_rounded,
                color: hasAdvanced
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.75),
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersRow() {
    return Container(
      height: 36,
      margin: const EdgeInsets.only(bottom: 12, top: 4),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSize.SCREEN_PADDING),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: GestureDetector(
              onTap: () {
                if (isSelected) return;
                HapticFeedback.lightImpact();
                setState(() {
                  _selectedFilter = filter['value']!;
                });
                _loadNextPage(isRefresh: true);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white
                      : AppColor.CARD_BACKGROUND_COLOR,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Center(
                  child: Text(
                    filter['label']!,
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
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    if (_isInitialLoad && _transactions.isEmpty) {
      return const Center(
        child: CupertinoActivityIndicator(color: Colors.white),
      );
    }

    if (_transactions.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 40),
      itemCount: _transactions.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _transactions.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24.0),
            child: Center(
              child: CupertinoActivityIndicator(color: Colors.white),
            ),
          );
        }

        final tx = _transactions[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: TransactionTile(
            transaction: tx,
            onRefresh: () => _loadNextPage(isRefresh: true),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final hasActiveFilters =
        _searchController.text.isNotEmpty ||
        _selectedFilter != 'all' ||
        _hasAdvancedFilters();
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSize.SCREEN_PADDING,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColor.CARD_BACKGROUND_COLOR,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  hasActiveFilters
                      ? Icons.search_off_rounded
                      : Icons.swap_horiz_rounded,
                  size: 48,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                hasActiveFilters ? "No Results Found" : "No Transactions Yet",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hasActiveFilters
                    ? "Try adjusting your search query or type filters."
                    : "Your transactions will appear here once you make them.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 14,
                  letterSpacing: -0.5,
                ),
              ),
              if (hasActiveFilters) ...[
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _searchController.clear();
                    setState(() {
                      _selectedFilter = 'all';
                    });
                    _clearAdvancedFilters();
                  },
                  child: const Text(
                    'Reset All Filters',
                    style: TextStyle(
                      color: AppColor.MINT_GREEN,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
