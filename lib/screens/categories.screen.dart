import 'dart:ui';

import 'package:expend/constants/colors.dart';
import 'package:expend/constants/size.dart';
import 'package:expend/model/category.model.dart';
import 'package:expend/repositories/category.repository.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:expend/model/config.model.dart';
import 'package:expend/repositories/config.respository.dart';
import 'package:expend/widgets/add_category_sheet.dart';
import 'package:expend/widgets/add_wallet_sheet.dart';
import 'package:expend/widgets/confirm_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String _activeTab = 'Expense';
  List<Category> _categories = [];
  bool _isLoading = true;
  bool _isFirstTimeVisitor = false;

  @override
  void initState() {
    super.initState();
    _checkFirstTimeVisitor();
    _loadCategories();
  }

  Future<void> _checkFirstTimeVisitor() async {
    final AppConfig config = await AppConfigRepository.instance.loadConfig();
    if (mounted) {
      setState(() {
        _isFirstTimeVisitor = config.isFirstTimeCategoriesVisitor;
      });
    }
  }

  Future<void> _dismissVisitorTip() async {
    final repository = AppConfigRepository.instance;
    final AppConfig config = await repository.loadConfig();
    final AppConfig updatedConfig = config.copyWith(
      isFirstTimeCategoriesVisitor: false,
    );
    await repository.saveConfig(updatedConfig);
    if (mounted) {
      setState(() {
        _isFirstTimeVisitor = false;
      });
    }
  }

  Future<void> _loadCategories() async {
    try {
      final list = await CategoryRepository.instance.getCategoriesByType(
        _activeTab,
      );
      if (mounted) {
        setState(() {
          _categories = list;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showAddCategorySheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddCategorySheet(
        type: _activeTab.toLowerCase(),
        onAdded: () {
          Navigator.pop(context);
          _loadCategories();
        },
      ),
    );
  }

  void _showEditCategorySheet(Category category) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddCategorySheet(
        type: _activeTab.toLowerCase(),
        category: category,
        onAdded: () {
          Navigator.pop(context);
          _loadCategories();
        },
      ),
    );
  }

  Widget _buildCategoryTile(Category category) {
    final financeIcon = FinanceIcon.values.firstWhere(
      (e) => e.name == category.icon,
      orElse: () => FinanceIcon.sparkles,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColor.CARD_BACKGROUND_COLOR,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: financeIcon.svg(width: 20, height: 20, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      category.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  category.description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColor.BACKGROUND_COLOR,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: SizedBox(height: statusBarHeight + 72)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSize.SCREEN_PADDING,
                    12,
                    AppSize.SCREEN_PADDING,
                    16,
                  ),
                  child: AppTabSelector(
                    selectedTab: _activeTab,
                    tabs: const ['Expense', 'Income'],
                    onTabSelected: (val) {
                      setState(() {
                        _activeTab = val;
                        _isLoading = true;
                      });
                      _loadCategories();
                    },
                  ),
                ),
              ),

              if (_isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CupertinoActivityIndicator(color: Colors.white),
                  ),
                )
              else if (_categories.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'No categories found',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSize.SCREEN_PADDING,
                    4,
                    AppSize.SCREEN_PADDING,
                    100,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final category = _categories[index];
                      final tileWidget = Dismissible(
                        key: Key(category.id),
                        direction: DismissDirection.horizontal,
                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 20),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade900,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        secondaryBackground: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: Colors.red.shade900,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            _showEditCategorySheet(category);
                            return false;
                          }
                          HapticFeedback.mediumImpact();
                          return await showDialog<bool>(
                                context: context,
                                builder: (context) => ConfirmDialog(
                                  title: 'Delete Category',
                                  content:
                                      'Are you sure you want to delete "${category.title}"? This action cannot be undone.',
                                  confirmText: 'Delete',
                                  variant: ConfirmDialogVariant.danger,
                                  onConfirm: () => Navigator.pop(context, true),
                                  onCancel: () => Navigator.pop(context, false),
                                ),
                              ) ??
                              false;
                        },
                        onDismissed: (direction) async {
                          await CategoryRepository.instance.deleteCategory(
                            category.id,
                          );
                          _loadCategories();
                        },
                        child: _buildCategoryTile(category),
                      );

                      if (index == 0 && _isFirstTimeVisitor) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureTutorialWrapper(
                            background: Container(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 20),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade900,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            secondaryBackground: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: Colors.red.shade900,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            onCompleted: _dismissVisitorTip,
                            child: tileWidget,
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: tileWidget,
                      );
                    }, childCount: _categories.length),
                  ),
                ),
            ],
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
                    left: AppSize.SCREEN_PADDING,
                    right: AppSize.SCREEN_PADDING,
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
                            'Categories',
                            style: TextStyle(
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
          Positioned(
            left: AppSize.SCREEN_PADDING,
            right: AppSize.SCREEN_PADDING,
            bottom: MediaQuery.of(context).padding.bottom + 16,
            child: GestureDetector(
              onTap: _showAddCategorySheet,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded, color: Colors.black, size: 20),
                    SizedBox(width: 6),
                    Text(
                      'Add Category',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GestureTutorialWrapper extends StatefulWidget {
  final Widget child;
  final Widget background;
  final Widget secondaryBackground;
  final VoidCallback onCompleted;

  const GestureTutorialWrapper({
    super.key,
    required this.child,
    required this.background,
    required this.secondaryBackground,
    required this.onCompleted,
  });

  @override
  State<GestureTutorialWrapper> createState() => _GestureTutorialWrapperState();
}

class _GestureTutorialWrapperState extends State<GestureTutorialWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _offsetAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: 60,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 60,
          end: 0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: -60,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: -60,
          end: 0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 25,
      ),
    ]).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onCompleted();
      }
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offsetAnimation,
      builder: (context, child) {
        final offsetVal = _offsetAnimation.value;
        return Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    if (offsetVal > 0)
                      Positioned.fill(child: widget.background),
                    if (offsetVal < 0)
                      Positioned.fill(child: widget.secondaryBackground),
                  ],
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(offsetVal, 0),
              child: widget.child,
            ),
          ],
        );
      },
    );
  }
}
