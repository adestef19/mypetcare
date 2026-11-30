import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFFFFC83D); // Sunny Yellow
  static const primarySoft = Color(0xFFFFF3C4); // Soft Butter
  static const background = Color(0xFFFFFDF6); // Warm Cream
  static const surface = Color(0xFFFFFFFF); // Card White
  static const ink = Color(0xFF23201A); // Espresso Ink
  static const muted = Color(0xFF78716C); // Warm Gray
  static const border = Color(0xFFF2E8C9); // Soft Sand
  static const health = Color(0xFF34D399); // Mint
  static const medicine = Color(0xFFFF6B6B); // Coral
  static const bath = Color(0xFF38BDF8); // Sky
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: AppColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.ink,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      );
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.surface,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
