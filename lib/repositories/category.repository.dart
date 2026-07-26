import 'package:expend/model/category.model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CategoryRepository {
  CategoryRepository._privateConstructor();
  static final CategoryRepository instance =
      CategoryRepository._privateConstructor();

  static const String _customCategoriesKey = 'custom_categories';

  final List<Category> _defaultCategories = [
    // Expense
    const Category(
      id: 'default_food',
      title: 'Food & Dining',
      description: 'Meals, groceries, and restaurants',
      icon: 'shoppingCart',
      isDefault: true,
      type: 'expense',
    ),
    const Category(
      id: 'default_transport',
      title: 'Transport',
      description: 'Fuel, cab, public transit',
      icon: 'arrowLeftRight',
      isDefault: true,
      type: 'expense',
    ),
    const Category(
      id: 'default_shopping',
      title: 'Shopping',
      description: 'Clothes, electronics, personal shopping',
      icon: 'shoppingBag',
      isDefault: true,
      type: 'expense',
    ),
    const Category(
      id: 'default_bills',
      title: 'Bills & Utilities',
      description: 'Rent, electricity, internet, mobile recharge',
      icon: 'receiptText',
      isDefault: true,
      type: 'expense',
    ),
    const Category(
      id: 'default_entertainment',
      title: 'Entertainment',
      description: 'Movies, gaming, subscriptions',
      icon: 'sparkles',
      isDefault: true,
      type: 'expense',
    ),
    const Category(
      id: 'default_health',
      title: 'Health & Medical',
      description: 'Medicines, doctor visits, health insurance',
      icon: 'piggyBank',
      isDefault: true,
      type: 'expense',
    ),

    // Income
    const Category(
      id: 'default_salary',
      title: 'Salary',
      description: 'Monthly salary credit',
      icon: 'banknote',
      isDefault: true,
      type: 'income',
    ),
    const Category(
      id: 'default_business',
      title: 'Business',
      description: 'Income from business, trade',
      icon: 'coins',
      isDefault: true,
      type: 'income',
    ),
    const Category(
      id: 'default_freelance',
      title: 'Freelance',
      description: 'Freelance projects and side gigs',
      icon: 'handCoins',
      isDefault: true,
      type: 'income',
    ),
    const Category(
      id: 'default_investment',
      title: 'Investment',
      description: 'Mutual funds, stocks, interest income',
      icon: 'chartLine',
      isDefault: true,
      type: 'income',
    ),
    const Category(
      id: 'default_gifts',
      title: 'Gifts & Others',
      description: 'Pocket money, cashbacks, gifts',
      icon: 'sparkles',
      isDefault: true,
      type: 'income',
    ),
  ];

  Future<List<Category>> getAllCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_customCategoriesKey);
    final Map<String, Category> customMap = {};
    if (jsonList != null) {
      for (var str in jsonList) {
        final cat = Category.fromJson(str);
        customMap[cat.id] = cat;
      }
    }

    final List<Category> list = [];
    for (var defCat in _defaultCategories) {
      if (customMap.containsKey(defCat.id)) {
        final override = customMap[defCat.id]!;
        if (override.deletedAt == null) {
          list.add(override);
        }
        customMap.remove(defCat.id);
      } else {
        list.add(defCat);
      }
    }

    for (var customCat in customMap.values) {
      if (customCat.deletedAt == null) {
        list.add(customCat);
      }
    }
    return list;
  }

  Future<List<Category>> getCategoriesByType(String type) async {
    final all = await getAllCategories();
    return all
        .where((c) => c.type.toLowerCase() == type.toLowerCase())
        .toList();
  }

  Future<void> saveCategory(Category category) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_customCategoriesKey) ?? [];
    final categories = jsonList.map((str) => Category.fromJson(str)).toList();

    final index = categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      categories[index] = category;
    } else {
      categories.add(category);
    }
    await prefs.setStringList(
      _customCategoriesKey,
      categories.map((c) => c.toJson()).toList(),
    );
  }

  Future<void> deleteCategory(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_customCategoriesKey) ?? [];
    final categories = jsonList.map((str) => Category.fromJson(str)).toList();

    final index = categories.indexWhere((c) => c.id == id);
    if (index != -1) {
      categories[index] = categories[index].copyWith(deletedAt: DateTime.now());
      await prefs.setStringList(
        _customCategoriesKey,
        categories.map((c) => c.toJson()).toList(),
      );
    } else {
      final defaultCat = _defaultCategories.firstWhere((c) => c.id == id);
      final deletedCopy = defaultCat.copyWith(deletedAt: DateTime.now());
      await saveCategory(deletedCopy);
    }
  }
}
