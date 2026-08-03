import 'package:expend/constants/colors.dart';
import 'package:expend/model/category.model.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:expend/widgets/tab_selector.dart';
import 'package:flutter/material.dart';

class CategorySelectSheet extends StatefulWidget {
  final List<Category> categories;
  final Category? selectedCategory;
  final String selectedType;
  final Function(Category category, String type) onCategorySelected;

  const CategorySelectSheet({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.selectedType,
    required this.onCategorySelected,
  });

  static void show({
    required BuildContext context,
    required List<Category> categories,
    required Category? selectedCategory,
    required String selectedType,
    required Function(Category category, String type) onCategorySelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return CategorySelectSheet(
          categories: categories,
          selectedCategory: selectedCategory,
          selectedType: selectedType,
          onCategorySelected: onCategorySelected,
        );
      },
    );
  }

  @override
  State<CategorySelectSheet> createState() => _CategorySelectSheetState();
}

class _CategorySelectSheetState extends State<CategorySelectSheet> {
  late String _sheetSelectedType;

  @override
  void initState() {
    super.initState();
    final t = widget.selectedType.toLowerCase();
    if (t == 'income') {
      _sheetSelectedType = 'Income';
    } else if (t == 'transfer') {
      _sheetSelectedType = 'Transfer';
    } else {
      _sheetSelectedType = 'Expense';
    }
  }

  Widget _categoryIcon(Category cat, bool isSelected) {
    final financeIcon = FinanceIcon.values.firstWhere(
      (e) => e.name == cat.icon,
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
    final filteredCategories = widget.categories
        .where((c) => c.type.toLowerCase() == _sheetSelectedType.toLowerCase())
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
            'Select Category',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          AppTabSelector(
            selectedTab: _sheetSelectedType,
            tabs: const ['Expense', 'Income', 'Transfer'],
            onTabSelected: (val) {
              setState(() {
                _sheetSelectedType = val;
              });
            },
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.4,
            ),
            child: _sheetSelectedType == 'Transfer'
                ? GestureDetector(
                    onTap: () {
                      final transferCat = widget.categories.firstWhere(
                        (c) => c.id == 'transfer',
                        orElse: () => widget.categories.first,
                      );
                      widget.onCategorySelected(transferCat, 'Transfer');
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 24,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.CARD_BACKGROUND_COLOR,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.swap_horiz_rounded,
                              color: AppColor.MINT_GREEN,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Transfer Between Accounts',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: filteredCategories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final cat = filteredCategories[index];
                      final isSelected =
                          widget.selectedCategory != null &&
                          cat.id == widget.selectedCategory!.id &&
                          widget.selectedType == _sheetSelectedType;
                      return GestureDetector(
                        onTap: () {
                          widget.onCategorySelected(cat, cat.type);
                          Navigator.of(context).pop();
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
                                      ? AppColor.MINT_GREEN.withValues(
                                          alpha: 0.2,
                                        )
                                      : Colors.white.withValues(alpha: 0.06),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: _categoryIcon(cat, isSelected),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cat.title,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.white.withValues(
                                                alpha: 0.9,
                                              ),
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    if (cat.description.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        cat.description,
                                        style: TextStyle(
                                          color: Colors.white60,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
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
        ],
      ),
    );
  }
}
