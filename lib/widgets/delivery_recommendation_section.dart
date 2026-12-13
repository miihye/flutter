import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/menu_models.dart';
import '../services/delivery_combo_service.dart';
import '../services/recommendation_service.dart';
import '../theme/app_theme.dart';

class DeliveryRecommendationSection extends StatelessWidget {
  final MenuData menu;
  final RecommendationOutcome? outcome;
  final PersonalizedMealPlan mealPlan;
  final Set<int> selectedSideIndices;
  final ValueChanged<int> onToggleSide;

  const DeliveryRecommendationSection({
    super.key,
    required this.menu,
    required this.outcome,
    required this.mealPlan,
    required this.selectedSideIndices,
    required this.onToggleSide,
  });

  Future<void> _copySearchKeywords(BuildContext context) async {
    final keywords = menu.searchKeywords.isNotEmpty
        ? menu.searchKeywords
        : [menu.name];
    final joined = keywords.join(', ');
    await Clipboard.setData(ClipboardData(text: joined));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('검색어를 복사했어요: $joined'),
        backgroundColor: AppTheme.primaryOliveDark,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPersonalizedMealCard(menu),
        const SizedBox(height: 14),
        _buildReasonCard(menu, outcome),
        const SizedBox(height: 14),
        _buildSearchKeywordsCard(context, menu),
      ],
    );
  }

  Widget _buildPersonalizedMealCard(MenuData menu) {
    final recommendedNames = mealPlan.recommendedSideIndices
        .where((i) => i >= 0 && i < menu.sideItems.length)
        .map((i) => menu.sideItems[i].name)
        .toList();

    return Container(
      key: const Key('personalized-meal-plan-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.primaryOlive.withValues(alpha: 0.35),
          width: 1.4,
        ),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.selectedSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.bento_rounded,
                  size: 19,
                  color: AppTheme.primaryOliveDark,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '나를 위한 한 끼 구성',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '메인 음식과 어울리는 1인 맞춤 조합이에요',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryOlive,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '메인',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        menu.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  menu.mainDescription ?? '혼자 먹기 알맞은 구성의 추천 메인 메뉴예요.',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (recommendedNames.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.selectedSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: AppTheme.primaryOliveDark,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '자동 추천 곁들임: ${recommendedNames.join(', ')}',
                            key: const Key('recommended-pairing-summary'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryOliveDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  mealPlan.summaryReason,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  menu.standaloneAdvice ??
                      '메인 메뉴만으로도 한 끼가 되며, 취향에 맞는 사이드만 선택해서 곁들여 보세요.',
                  key: const Key('standalone-advice-text'),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  '사이드 구성 선택 및 변경 (선택 사항)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: selectedSideIndices.isEmpty
                      ? AppTheme.background
                      : AppTheme.selectedSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  selectedSideIndices.isEmpty
                      ? '메인만 먹기'
                      : '${selectedSideIndices.length}개 선택됨',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: selectedSideIndices.isEmpty
                        ? AppTheme.textSecondary
                        : AppTheme.primaryOliveDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < menu.sideItems.length; i++)
            _buildSelectableSideCard(
              index: i,
              item: menu.sideItems[i],
              isSelected: selectedSideIndices.contains(i),
              isRecommendedPairing: mealPlan.recommendedSideIndices.contains(i),
              evaluation:
                  mealPlan.sideEvaluations[i] ??
                  (mealPlan.blockedSideIndices.contains(i)
                      ? const SideEvaluationResult(
                          reasonType: SideBlockReasonType.disliked,
                        )
                      : const SideEvaluationResult(
                          reasonType: SideBlockReasonType.none,
                        )),
            ),
        ],
      ),
    );
  }

  Widget _buildSelectableSideCard({
    required int index,
    required DeliverySideItem item,
    required bool isSelected,
    required bool isRecommendedPairing,
    required SideEvaluationResult evaluation,
  }) {
    final pairingText = item.pairingReason ?? item.description;
    final isBlocked = evaluation.isBlocked;
    final isAllergyBlocked = evaluation.isAllergyBlocked;
    final isDislikedBlocked =
        evaluation.reasonType == SideBlockReasonType.disliked;

    final Color cardColor;
    final Color borderColor;
    final double borderWidth;
    final IconData leadingIcon;
    final Color leadingIconColor;
    final Color titleColor;

    if (isAllergyBlocked) {
      cardColor = const Color(0xFFFFF0EF);
      borderColor = AppTheme.allergyRed.withValues(alpha: 0.38);
      borderWidth = 1.2;
      leadingIcon = Icons.block;
      leadingIconColor = AppTheme.allergyRed;
      titleColor = AppTheme.allergyRed;
    } else if (isDislikedBlocked) {
      cardColor = const Color(0xFFEDEDEA);
      borderColor = AppTheme.border;
      borderWidth = 1.0;
      leadingIcon = Icons.block;
      leadingIconColor = AppTheme.textMuted;
      titleColor = AppTheme.textSecondary;
    } else {
      cardColor = isSelected ? AppTheme.selectedSurface : AppTheme.background;
      borderColor = isSelected ? AppTheme.primaryOlive : AppTheme.border;
      borderWidth = isSelected ? 1.5 : 1.0;
      leadingIcon = isSelected
          ? Icons.check_circle
          : Icons.radio_button_unchecked;
      leadingIconColor = isSelected
          ? AppTheme.primaryOlive
          : AppTheme.textMuted;
      titleColor = AppTheme.textPrimary;
    }

    String? blockStatusText;
    String? blockCauseText;
    if (evaluation.reasonType == SideBlockReasonType.allergyConfirmed) {
      blockStatusText = '알레르기 재료 포함 · 선택 불가';
      if (evaluation.matchedAllergens.isNotEmpty) {
        blockCauseText =
            '등록한 알레르기 재료: ${evaluation.matchedAllergens.join(', ')}';
      }
    } else if (evaluation.reasonType ==
        SideBlockReasonType.allergyUnconfirmed) {
      blockStatusText = '알레르기 성분 미확인 · 선택 불가';
      if (evaluation.matchedAllergens.isNotEmpty) {
        blockCauseText =
            '등록한 알레르기 재료: ${evaluation.matchedAllergens.join(', ')}';
      }
    } else if (isDislikedBlocked) {
      blockStatusText = '비선호 재료 포함 · 선택 불가';
      if (evaluation.matchedDisliked.isNotEmpty) {
        blockCauseText = '등록한 비선호 재료: ${evaluation.matchedDisliked.join(', ')}';
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('delivery-side-card-$index'),
          onTap: isBlocked ? null : () => onToggleSide(index),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(leadingIcon, size: 20, color: leadingIconColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          if (isRecommendedPairing && !isBlocked)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.accentGold.withValues(
                                  alpha: 0.22,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '어울리는 추천',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (blockStatusText != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          blockStatusText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isAllergyBlocked
                                ? AppTheme.allergyRed
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                      if (blockCauseText != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          blockCauseText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isAllergyBlocked
                                ? AppTheme.allergyRed.withValues(alpha: 0.9)
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        pairingText,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: isBlocked
                              ? AppTheme.textMuted
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReasonCard(MenuData menu, RecommendationOutcome? outcome) {
    final timeStr = outcome?.selectedTime ?? menu.time;
    final categoryStr = outcome?.selectedCategory ?? menu.category;
    final dislikedCount = outcome?.appliedDislikedCount ?? 0;
    final recentCount = outcome?.appliedRecentCount ?? 0;
    final allergyCount = outcome?.appliedAllergyCount ?? 0;

    return Container(
      key: const Key('delivery-reason-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.recommend_rounded,
                size: 18,
                color: AppTheme.deliveryBlue,
              ),
              SizedBox(width: 6),
              Text(
                '추천 이유',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildReasonRow(
            Icons.schedule_rounded,
            '선택 조건: $timeStr · $categoryStr 추천',
          ),
          _buildReasonRow(
            Icons.block_rounded,
            dislikedCount > 0
                ? '비선호 재료 $dislikedCount개 제외 조건을 반영했어요.'
                : '등록된 비선호 재료가 없어 전체 메뉴에서 골랐어요.',
          ),
          if (allergyCount > 0)
            _buildReasonRow(
              Icons.health_and_safety_outlined,
              '알레르기 $allergyCount개(포함·미확인 제외) 기준을 통과했어요.',
            ),
          _buildReasonRow(
            Icons.history_rounded,
            recentCount > 0
                ? '최근 7일 내 식사 기록 $recentCount건(동일 그룹 포함)을 제외했어요.'
                : '최근 7일 내 식사 기록이 없어 이력 제한 없이 추천했어요.',
          ),
          _buildReasonRow(
            Icons.person_outline_rounded,
            menu.soloMealInfo ?? '1인 식사 기준으로 부담 없이 구성한 메뉴예요.',
          ),
        ],
      ),
    );
  }

  Widget _buildReasonRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchKeywordsCard(BuildContext context, MenuData menu) {
    final keywords = menu.searchKeywords.isNotEmpty
        ? menu.searchKeywords
        : ['${menu.name} 1인분', '${menu.name} 배달'];

    return Container(
      key: const Key('delivery-search-keywords-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: AppTheme.primaryOlive,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '배달 검색 키워드',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                key: const Key('copy-search-keywords-button'),
                onPressed: () => _copySearchKeywords(context),
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: const Text(
                  '검색어 복사',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryOliveDark,
                  backgroundColor: AppTheme.selectedSurface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: keywords
                .map(
                  (kw) => Chip(
                    label: Text(
                      kw,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    backgroundColor: AppTheme.background,
                    side: const BorderSide(color: AppTheme.border),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
