import 'dart:ui';

import 'package:expend/constants/colors.dart';
import 'package:flutter/material.dart';

class MainLayout extends StatefulWidget {
  final Widget screen;
  final Widget navbar;
  const MainLayout({super.key, required this.screen, required this.navbar});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final floatOffset = bottomPadding > 0 ? bottomPadding : 20.0;

    return Scaffold(
      backgroundColor: AppColor.BACKGROUND_COLOR,
      extendBody: true,
      bottomNavigationBar: widget.navbar,
      body: Stack(
        children: [
          widget.screen,
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: floatOffset,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      AppColor.BACKGROUND_COLOR,
                      AppColor.BACKGROUND_COLOR.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).padding.top + 0,
            child: ClipRect(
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
        ],
      ),
    );
  }
}
