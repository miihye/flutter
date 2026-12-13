import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryOlive = Color(0xFF627A4D);
  static const Color primaryOliveDark = Color(0xFF4E633D);
  static const Color background = Color(0xFFF5F2E8);
  static const Color selectedSurface = Color(0xFFE4E9D8);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color accentGold = Color(0xFFDDA65A);
  static const Color textPrimary = Color(0xFF343D2D);
  static const Color textSecondary = Color(0xFF73776B);
  static const Color textMuted = Color(0xFF8C9084);
  static const Color border = Color(0xFFE2DFD5);
  static const Color allergyRed = Color(0xFFC62828);
  static const Color deliveryBlue = Color(0xFF4A6B82);
  static const double maxContentWidth = 600.0;

  static List<BoxShadow> get softCardShadow => [
    BoxShadow(
      color: textPrimary.withValues(alpha: 0.05),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];

  static ThemeData buildTheme() {
    return ThemeData(
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryOlive,
        primary: primaryOlive,
        secondary: accentGold,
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
