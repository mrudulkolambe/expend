import 'package:expend/constants/colors.dart';
import 'package:expend/router/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  TextTheme _applyLetterSpacing(TextTheme textTheme) {
    return TextTheme(
      displayLarge: textTheme.displayLarge?.copyWith(letterSpacing: -0.5),
      displayMedium: textTheme.displayMedium?.copyWith(letterSpacing: -0.5),
      displaySmall: textTheme.displaySmall?.copyWith(letterSpacing: -0.5),
      headlineLarge: textTheme.headlineLarge?.copyWith(letterSpacing: -0.5),
      headlineMedium: textTheme.headlineMedium?.copyWith(letterSpacing: -0.5),
      headlineSmall: textTheme.headlineSmall?.copyWith(letterSpacing: -0.5),
      titleLarge: textTheme.titleLarge?.copyWith(letterSpacing: -0.5),
      titleMedium: textTheme.titleMedium?.copyWith(letterSpacing: -0.5),
      titleSmall: textTheme.titleSmall?.copyWith(letterSpacing: -0.5),
      bodyLarge: textTheme.bodyLarge?.copyWith(letterSpacing: -0.5),
      bodyMedium: textTheme.bodyMedium?.copyWith(letterSpacing: -0.5),
      bodySmall: textTheme.bodySmall?.copyWith(letterSpacing: -0.5),
      labelLarge: textTheme.labelLarge?.copyWith(letterSpacing: -0.5),
      labelMedium: textTheme.labelMedium?.copyWith(letterSpacing: -0.5),
      labelSmall: textTheme.labelSmall?.copyWith(letterSpacing: -0.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData baseTheme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColor.BACKGROUND_COLOR,
      canvasColor: AppColor.BACKGROUND_COLOR,
      cardColor: AppColor.CARD_BACKGROUND_COLOR,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColor.MINT_GREEN,
        brightness: Brightness.dark,
        surface: AppColor.CARD_BACKGROUND_COLOR,
      ),
      fontFamily: 'Montserrat',
    );

    return MaterialApp.router(
      builder: (context, child) {
        return ScreenUtilInit(
          designSize: const Size(2868, 1320),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.light,
                statusBarBrightness: Brightness.dark,
              ),
              child: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.noScaling, boldText: false),
                child: child!,
              ),
            );
          },
          child: child!,
        );
      },
      routerConfig: router,
      themeMode: ThemeMode.dark,
      theme: baseTheme.copyWith(
        textTheme: _applyLetterSpacing(baseTheme.textTheme),
      ),
      darkTheme: baseTheme.copyWith(
        textTheme: _applyLetterSpacing(baseTheme.textTheme),
      ),
    );
  }
}
