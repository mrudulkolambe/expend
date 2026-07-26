import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum FinanceIcon {
  arrowDownLeft('arrow-down-left.svg'),
  arrowLeftRight('arrow-left-right.svg'),
  arrowUpRight('arrow-up-right.svg'),
  badgeIndianRupee('badge-indian-rupee.svg'),
  banknote('banknote.svg'),
  bell('bell.svg'),
  calculator('calculator.svg'),
  calendarRange('calendar-range.svg'),
  chartColumn('chart-column.svg'),
  chartLine('chart-line.svg'),
  chartPie('chart-pie.svg'),
  coins('coins.svg'),
  creditCard('credit-card.svg'),
  goal('goal.svg'),
  handCoins('hand-coins.svg'),
  history('history.svg'),
  landmark('landmark.svg'),
  piggyBank('piggy-bank.svg'),
  receiptText('receipt-text.svg'),
  receipt('receipt.svg'),
  repeat('repeat.svg'),
  shoppingBag('shopping-bag.svg'),
  shoppingBasket('shopping-basket.svg'),
  shoppingCart('shopping-cart.svg'),
  sparkles('sparkles.svg'),
  target('target.svg'),
  trendingDown('trending-down.svg'),
  trendingUp('trending-up.svg'),
  users('users.svg'),
  wallet('wallet.svg');

  final String fileName;
  const FinanceIcon(this.fileName);

  String get path => 'assets/finance/$fileName';

  String get displayName => fileName
      .replaceAll('.svg', '')
      .replaceAll('-', ' ')
      .toUpperCase();

  Widget svg({
    Color? color,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
  }) {
    return SvgPicture.asset(
      path,
      colorFilter: color != null ? ColorFilter.mode(color, BlendMode.srcIn) : null,
      width: width,
      height: height,
      fit: fit,
    );
  }
}
