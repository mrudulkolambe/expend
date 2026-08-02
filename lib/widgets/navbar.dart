import 'dart:ui';
import 'package:expend/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class Navbar extends StatefulWidget {
  const Navbar({super.key, required this.index, this.onAddTransaction});
  final int index;
  final VoidCallback? onAddTransaction;

  @override
  State<Navbar> createState() => _NavbarState();
}

class _NavbarState extends State<Navbar> {
  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final floatOffset = bottomPadding > 0 ? bottomPadding : 20.0;

    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, bottom: floatOffset),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: 70,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(35),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => context.go("/dashboard"),
                  icon: SvgPicture.asset(
                    "assets/icons/home.svg",
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(
                      widget.index == 0
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.35),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => context.go("/analytics"),
                  icon: SvgPicture.asset(
                    "assets/icons/analytics.svg",
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(
                      widget.index == 1
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.35),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    final result = await context.push('/add-transaction');
                    if (result == true && widget.onAddTransaction != null) {
                      widget.onAddTransaction!();
                    }
                  },
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: AppColor.PRIMARY_GRADIENT,
                      ),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.black,
                      size: 26,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: SvgPicture.asset(
                    "assets/icons/pie.svg",
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(
                      widget.index == 2
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.35),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.person_outline_rounded,
                    color: widget.index == 3
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.35),
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
