import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class MenuImageView extends StatelessWidget {
  final String? imagePath;
  final String category;
  final double? width;
  final double? height;
  final double borderRadius;
  final Key? imageKey;

  const MenuImageView({
    super.key,
    required this.imagePath,
    required this.category,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.imageKey,
  });

  @override
  Widget build(BuildContext context) {
    final isHome = category == '집밥';
    final fallbackBg = isHome
        ? AppTheme.selectedSurface
        : AppTheme.deliveryBlue.withValues(alpha: 0.10);
    final fallbackColor = isHome
        ? AppTheme.primaryOlive
        : AppTheme.deliveryBlue;
    final fallbackIcon = isHome
        ? Icons.soup_kitchen_rounded
        : Icons.delivery_dining_rounded;

    Widget buildFallback() {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: fallbackBg,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Center(
          child: Icon(
            fallbackIcon,
            size: (height != null && height! < 70) ? 24 : 44,
            color: fallbackColor,
          ),
        ),
      );
    }

    if (imagePath == null || imagePath!.trim().isEmpty) {
      return buildFallback();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        imagePath!,
        key: imageKey,
        width: width,
        height: height,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        errorBuilder: (context, error, stackTrace) {
          return buildFallback();
        },
      ),
    );
  }
}
