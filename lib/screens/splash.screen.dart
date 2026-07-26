import 'package:expend/constants/colors.dart';
import 'package:expend/services/config.service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkOnboardingState();
  }

  Future<void> _checkOnboardingState() async {
    // Add a slight delay for a premium splash feel
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;

    try {
      final config = await AppConfigService().getConfig();
      if (!mounted) return;

      if (config.isOnboarded) {
        context.go('/dashboard');
      } else if (config.user != null && config.user!.trim().isNotEmpty) {
        context.go('/setup/wallet');
      } else {
        context.go('/welcome');
      }
    } catch (_) {
      if (mounted) {
        context.go('/welcome');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.BACKGROUND_COLOR,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset("assets/app/icon.svg", height: 80, width: 80),
            const SizedBox(height: 32),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: AppColor.PRIMARY_GRADIENT,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
              child: const Text(
                'eXpend',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.0,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 48),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white30),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
