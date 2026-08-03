import 'package:expend/constants/colors.dart';
import 'package:expend/model/category.model.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:expend/widgets/button.dart';
import 'package:expend/widgets/tab_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CategoryMultiSelectSheet extends StatefulWidget {
  final List<Category> categories;
  final List<String> selectedCategoryIds;
  final ValueChanged<List<String>> onSelected;

  const CategoryMultiSelectSheet({
    super.key,
    required this.categories,
    required this.selectedCategoryIds,
    required this.onSelected,
  });

  static void show({
    required BuildContext context,
    required List<Category> categories,
    required List<String> selectedCategoryIds,
    required ValueChanged<List<String>> onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return CategoryMultiSelectSheet(
          categories: categories,
          selectedCategoryIds: selectedCategoryIds,
          onSelected: onSelected,
        );
      },
    );
  }

  @override
  State<CategoryMultiSelectSheet> createState() => _CategoryMultiSelectSheetState();
}

class _CategoryMultiSelectSheetState extends State<CategoryMultiSelectSheet> {
  late List<String> _tempSelectedIds;
  String _searchQuery = '';
  late String _sheetSelectedType;

  @override
  void initState() {
    super.initState();
    _tempSelectedIds = List.from(widget.selectedCategoryIds);
    _sheetSelectedType = 'Expense';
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
        .where((c) =>
            c.type.toLowerCase() == _sheetSelectedType.toLowerCase() &&
            c.title.toLowerCase().contains(_searchQuery.toLowerCase()))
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
            'Select Categories',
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
          
          // Search Input
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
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
                      hintText: 'Search categories...',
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
            child: filteredCategories.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32.0),
                    child: Center(
                      child: Text(
                        'No categories found',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: filteredCategories.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final category = filteredCategories[index];
                      final isSelected = _tempSelectedIds.contains(category.id);
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            if (isSelected) {
                              _tempSelectedIds.remove(category.id);
                            } else {
                              _tempSelectedIds.add(category.id);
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
                                child: _categoryIcon(category, isSelected),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      category.title,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9),
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    if (category.description.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        category.description,
                                        style: const TextStyle(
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
