import 'dart:ui';

import 'package:expend/constants/colors.dart';
import 'package:expend/constants/size.dart';
import 'package:expend/model/wallet.model.dart';
import 'package:expend/services/wallet.service.dart';
import 'package:expend/utils/currency_formatter.dart';
import 'package:expend/utils/finance_icons.dart';
import 'package:expend/utils/decimal_text.dart';
import 'package:expend/widgets/add_wallet_sheet.dart';
import 'package:expend/widgets/animated_amount.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class WalletsScreen extends StatefulWidget {
  const WalletsScreen({super.key});

  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  int _selectedCard = 0;
  late final PageController _pageController;
  List<Wallet> _wallets = [];
  bool _isLoading = true;

  final List<Map<String, dynamic>> _quickActions = [
    {'icon': Icons.check_circle_outline_rounded, 'label': 'mark\nas paid'},
    {'icon': Icons.article_outlined, 'label': 'smart\nstatement'},
    {'icon': Icons.history_rounded, 'label': 'payment\nhistory'},
    {'icon': Icons.local_offer_outlined, 'label': 'card\noffers'},
    {'icon': Icons.bar_chart_rounded, 'label': 'recent\nspends'},
    {'icon': Icons.more_horiz_rounded, 'label': 'more\nactions'},
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: _selectedCard,
      viewportFraction: 0.9,
    );
    _loadWallets();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadWallets() async {
    try {
      final wallets = await WalletService.instance.getWallets();
      if (mounted) {
        setState(() {
          _wallets = wallets;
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

  Widget _cardVisual(Wallet wallet) {
    return Container(
      width: double.infinity,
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
          colors: _colorsFor(wallet),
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
                      Row(
                        spacing: 10,
                        children: [
                          _iconFor(wallet),
                          Text(
                            wallet.name,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 15,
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
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _typeLabelFor(wallet),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildChip(),
                      const SizedBox(height: 10),
                      buildMutedDecimalText(
                        formatCurrency(
                          wallet.openingBalance,
                          showDecimals: true,
                        ),
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        baseColor: Colors.white.withValues(alpha: 0.95),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(Wallet wallet) {
    final heroTag = 'wallet-card-${wallet.id}';
    return GestureDetector(
      onTap: () async {
        final bool? reloaded = await context.push<bool>(
          '/wallets/detail',
          extra: {'wallet': wallet, 'heroTag': heroTag},
        );
        if (reloaded == true && mounted) {
          _loadWallets();
        }
      },
      child: Hero(
        tag: heroTag,
        child: Material(color: Colors.transparent, child: _cardVisual(wallet)),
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

  Widget _actionCell(Map<String, dynamic> action) {
    return GestureDetector(
      onTap: () => HapticFeedback.lightImpact(),
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.CARD_BACKGROUND_COLOR,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(
                action['icon'] as IconData,
                color: Colors.white.withValues(alpha: 0.6),
                size: 20,
              ),
            ),
            Text(
              action['label'] as String,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 10,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.2,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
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

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColor.BACKGROUND_COLOR,
        body: Center(child: CupertinoActivityIndicator(color: Colors.white)),
      );
    }

    if (_selectedCard >= _wallets.length) {
      _selectedCard = _wallets.isEmpty ? 0 : _wallets.length - 1;
    }
    final wallet = _wallets.isEmpty ? null : _wallets[_selectedCard];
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
                    4,
                    AppSize.SCREEN_PADDING,
                    20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AnimatedAmountText(
                        key: ValueKey("wallets-header-${wallet?.id ?? 'none'}"),
                        amount: wallet == null
                            ? '₹0.00'
                            : formatCurrency(
                                wallet.openingBalance,
                                showDecimals: true,
                              ),
                        fontSize: 38,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -1.0,
                        baseColor: Colors.white.withValues(alpha: 0.95),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        wallet?.name ?? '',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.35),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_wallets.isNotEmpty)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (i) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedCard = i);
                      },
                      itemCount: _wallets.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.only(
                            left: index == 0 ? AppSize.SCREEN_PADDING : 8,
                            right: index == _wallets.length - 1
                                ? AppSize.SCREEN_PADDING
                                : 8,
                          ),
                          child: _buildCard(_wallets[index]),
                        );
                      },
                    ),
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: Center(
                    child: Text(
                      'No wallets found',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: GestureDetector(
                      onTap: () async {
                        if (wallet != null) {
                          final heroTag = 'wallet-card-${wallet.id}';
                          final bool? reloaded = await context.push<bool>(
                            '/wallets/detail',
                            extra: {'wallet': wallet, 'heroTag': heroTag},
                          );
                          if (reloaded == true && mounted) {
                            _loadWallets();
                          }
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View details',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white.withValues(alpha: 0.4),
                              size: 17,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSize.SCREEN_PADDING,
                  24,
                  AppSize.SCREEN_PADDING,
                  0,
                ),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1.25,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: _quickActions.length,
                  itemBuilder: (_, i) => _actionCell(_quickActions[i]),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: MediaQuery.of(context).padding.bottom + 80,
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
                            'My Cards',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                      ),
                      // Placeholder for spacing to balance the back button
                      const SizedBox(width: 38),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.72),
                        Colors.black.withValues(alpha: 0.0),
                      ],
                    ),
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                  ),
                  padding: EdgeInsets.only(
                    left: AppSize.SCREEN_PADDING,
                    right: AppSize.SCREEN_PADDING,
                    top: 12,
                    bottom: MediaQuery.of(context).padding.bottom + 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'ALL (${_wallets.length})',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            spacing: 10,
                            children: List.generate(_wallets.length, (i) {
                              final w = _wallets[i];
                              final isSelected = i == _selectedCard;
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  _pageController.animateToPage(
                                    i,
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeOut,
                                  );
                                },
                                child: Container(
                                  width: 48,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: _colorsFor(w),
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: isSelected
                                      ? Center(
                                          child: Container(
                                            width: 5,
                                            height: 5,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          showCupertinoSheet(
                            context: context,
                            scrollableBuilder: (context, scrollController) =>
                                AddWalletSheet(
                                  scrollController: scrollController,
                                  onAdded: () {
                                    Navigator.pop(context);
                                    _loadWallets();
                                  },
                                ),
                          );
                        },
                        child: Container(
                          width: 48,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            color: Colors.white.withValues(alpha: 0.4),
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
