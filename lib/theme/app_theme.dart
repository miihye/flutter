import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFFFFFBF5);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color primaryOrange = Color(0xFFF97316);
  static const Color successGreen = Color(0xFF52855B);
  static const Color textPrimary = Color(0xFF333333);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textMuted = Color(0xFF888888);
  static const Color allergyRed = Color(0xFFC62828);
  static const Color deliveryBlue = Color(0xFF1D4ED8);
  static const double maxContentWidth = 600.0;

  static ThemeData buildTheme() {
    return ThemeData(
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryOrange,
        primary: primaryOrange,
        surface: cardBackground,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textPrimary,
      ),
      useMaterial3: true,
    );
  }
}

class ResponsiveContentContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const ResponsiveContentContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

