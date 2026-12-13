import 'package:flutter/material.dart';

import '../models/meal_record.dart';
import '../models/user_preferences.dart';
import '../theme/app_theme.dart';
import 'menu_image_view.dart';

class HomePreferenceSummaryCard extends StatelessWidget {
  final UserPreferences preferences;
  final VoidCallback onTap;

  const HomePreferenceSummaryCard({
    super.key,
    required this.preferences,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.primaryOrange.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppTheme.primaryOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.tune_rounded,
              color: AppTheme.primaryOrange,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '나의 음식 취향',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '비선호 ${preferences.dislikedIngredients.length}개 · 알레르기 ${preferences.allergies.length}개',
                  key: const Key('home-preferences-count'),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            key: const Key('home-preferences-card'),
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryOrange,
              side: BorderSide(
                color: AppTheme.primaryOrange.withValues(alpha: 0.45),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              '설정 변경',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class HomeRecentMealsCard extends StatelessWidget {
  final List<MealRecord> mealRecords;
  final String? Function(String menuId)? imagePathForMenuId;
  final VoidCallback onViewAll;

  const HomeRecentMealsCard({
    super.key,
    required this.mealRecords,
    required this.onViewAll,
    this.imagePathForMenuId,
  });

  String _formatDate(DateTime dt) {
    return '${dt.month}/${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    final recent = mealRecords.take(2).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_rounded,
                size: 19,
                color: AppTheme.primaryOrange,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  '최근 식사 기록',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              TextButton(
                key: const Key('view-all-meal-records-button'),
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryOrange,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  '전체 식사 기록 보기',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '최근 7일간 먹은 음식(동일 그룹 포함)은 추천에서 제외돼요.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Text(
                '아직 기록된 식사가 없어요. 메뉴를 먹고 기록해 보세요!',
                style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
              ),
            )
          else
            for (final record in recent)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    MenuImageView(
                      imagePath: imagePathForMenuId?.call(record.menuId),
                      category: record.category,
                      width: 44,
                      height: 44,
                      borderRadius: 10,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.menuName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_formatDate(record.eatenAt)} · ${record.time}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: record.category == '집밥'
                            ? AppTheme.primaryOrange.withValues(alpha: 0.12)
                            : AppTheme.deliveryBlue.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        record.category,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: record.category == '집밥'
                              ? AppTheme.primaryOrange
                              : AppTheme.deliveryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
