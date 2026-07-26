import 'package:expend/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final String actionText;
  final String? routePath;

  const SectionTitle({
    super.key,
    required this.title,
    this.actionText = 'See All',
    this.routePath = '/wallets',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSize.SCREEN_PADDING),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          GestureDetector(
            onTap: routePath == null
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    context.push(routePath!);
                  },
            child: Text(
              actionText,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
