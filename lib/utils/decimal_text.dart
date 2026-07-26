import 'package:flutter/material.dart';

Widget buildMutedDecimalText(
  String amountText, {
  required double fontSize,
  required FontWeight fontWeight,
  Color? baseColor,
  Color? decimalColor,
  double? letterSpacing,
}) {
  final parts = amountText.split('.');
  final Color primaryColor = baseColor ?? Colors.white.withValues(alpha: 0.95);
  final Color secColor = decimalColor ?? primaryColor.withValues(alpha: 0.45);

  if (parts.length == 2) {
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
        ),
        children: [
          TextSpan(
            text: parts[0],
            style: TextStyle(color: primaryColor),
          ),
          TextSpan(
            text: '.${parts[1]}',
            style: TextStyle(color: secColor),
          ),
        ],
      ),
    );
  }
  return Text(
    amountText,
    style: TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: primaryColor,
      letterSpacing: letterSpacing,
    ),
  );
}
