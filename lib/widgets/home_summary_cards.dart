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

  static const int _maxVisibleItemsPerGroup = 3;

  List<Widget> _buildIngredientChips({
    required String prefix,
    required List<String> items,
    required Color backgroundColor,
    required Color borderColor,
    required Color textColor,
  }) {
    if (items.isEmpty) {
      return const [];
    }
    final visible = items.take(_maxVisibleItemsPerGroup).toList();
    final remaining = items.length - visible.length;

    return [
      for (int i = 0; i < visible.length; i++)
        _buildTagChip(
          label: i == 0 ? '$prefix: ${visible[i]}' : visible[i],
          backgroundColor: backgroundColor,
          borderColor: borderColor,
          textColor: textColor,
        ),
      if (remaining > 0)
        _buildTagChip(
          label: '+$remaining',
          backgroundColor: backgroundColor,
          borderColor: borderColor,
          textColor: textColor,
        ),
    ];
  }

  Widget _buildTagChip({
    required String label,
    required Color backgroundColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final disliked = preferences.dislikedIngredients;
    final allergies = preferences.allergies;
    final hasAnyPreference = disliked.isNotEmpty || allergies.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppTheme.selectedSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: AppTheme.primaryOlive,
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
                    const SizedBox(height: 3),
                    Text(
                      '비선호 ${disliked.length}개 · 알레르기 ${allergies.length}개',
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
                  foregroundColor: AppTheme.primaryOliveDark,
                  backgroundColor: AppTheme.background,
                  side: const BorderSide(color: AppTheme.border),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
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
          const SizedBox(height: 10),
          if (!hasAnyPreference)
            const Text(
              '설정된 재료가 없어요',
              key: Key('home-preferences-empty'),
              style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
            )
          else
            Wrap(
              key: const Key('home-preferences-tags'),
              spacing: 6,
              runSpacing: 6,
              children: [
                ..._buildIngredientChips(
                  prefix: '비선호',
                  items: disliked,
                  backgroundColor: AppTheme.selectedSurface,
                  borderColor: AppTheme.primaryOlive.withValues(alpha: 0.35),
                  textColor: AppTheme.primaryOliveDark,
                ),
                ..._buildIngredientChips(
                  prefix: '알레르기',
                  items: allergies,
                  backgroundColor: AppTheme.allergyRed.withValues(alpha: 0.08),
                  borderColor: AppTheme.allergyRed.withValues(alpha: 0.35),
                  textColor: AppTheme.allergyRed,
                ),
              ],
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_rounded,
                size: 19,
                color: AppTheme.primaryOlive,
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
                  foregroundColor: AppTheme.primaryOliveDark,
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
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(12),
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
                      width: 46,
                      height: 46,
                      borderRadius: 12,
                    ),
                    const SizedBox(width: 12),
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
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: record.category == '집밥'
                            ? AppTheme.selectedSurface
                            : AppTheme.deliveryBlue.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        record.category,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: record.category == '집밥'
                              ? AppTheme.primaryOliveDark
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
