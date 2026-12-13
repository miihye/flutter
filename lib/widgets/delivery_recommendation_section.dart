import 'package:flutter/material.dart';

import '../models/menu_models.dart';
import '../services/delivery_combo_service.dart';
import '../theme/app_theme.dart';

class DeliveryRecommendationSection extends StatelessWidget {
  final MenuData menu;
  final Set<int> selectedSideIndices;
  final DeliveryComboResult comboResult;
  final Set<int> blockedSideIndices;
  final ValueChanged<int> onToggleSide;
  final VoidCallback onApplyRecommendedCombo;

  const DeliveryRecommendationSection({
    super.key,
    required this.menu,
    required this.selectedSideIndices,
    required this.comboResult,
    required this.blockedSideIndices,
    required this.onToggleSide,
    required this.onApplyRecommendedCombo,
  });

  @override
  Widget build(BuildContext context) {
    final mainPrice = menu.mainPrice!;
    final minOrderPrice = menu.minOrderPrice!;

    int selectedSideTotal = 0;
    for (final index in selectedSideIndices) {
      if (index >= 0 && index < menu.sideItems.length) {
        selectedSideTotal += menu.sideItems[index].price;
      }
    }

    final totalPrice = mainPrice + selectedSideTotal;
    final remaining = minOrderPrice - totalPrice > 0
        ? minOrderPrice - totalPrice
        : 0;
    final isMinOrderMet = totalPrice >= minOrderPrice;
    final progress = minOrderPrice <= 0
        ? 1.0
        : (totalPrice / minOrderPrice).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isMinOrderMet
                  ? AppTheme.successGreen.withValues(alpha: 0.5)
                  : Colors.black12,
              width: isMinOrderMet ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '예상 주문 금액',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isMinOrderMet
                            ? AppTheme.successGreen.withValues(alpha: 0.12)
                            : AppTheme.primaryOrange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isMinOrderMet
                              ? AppTheme.successGreen.withValues(alpha: 0.45)
                              : AppTheme.primaryOrange.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        isMinOrderMet
                            ? '최소 주문 금액 충족'
                            : '최소 주문까지 ${formatWon(remaining)} 부족',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isMinOrderMet
                              ? AppTheme.successGreen
                              : AppTheme.primaryOrange,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatWon(totalPrice),
                    key: const Key('delivery-total-price'),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '메인 ${formatWon(mainPrice)} + 사이드 ${formatWon(selectedSideTotal)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  key: const Key('delivery-min-order-progress'),
                  value: progress,
                  minHeight: 9,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isMinOrderMet
                        ? AppTheme.successGreen
                        : AppTheme.primaryOrange,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '최소 주문 기준 ${formatWon(minOrderPrice)} (${(progress * 100).round()}%)',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.deliveryBlue.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.deliveryBlue.withValues(alpha: 0.2),
            ),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: AppTheme.deliveryBlue,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '실제 주문 기능이 아닌 참고용 비용 계산입니다. 실제 매장별 가격과 최소 주문 금액은 다를 수 있습니다.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildAutoComboCard(menu),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Row(
                children: [
                  Icon(
                    Icons.restaurant_menu_rounded,
                    size: 19,
                    color: AppTheme.primaryOrange,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '함께 먹으면 좋은 사이드',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppTheme.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              selectedSideIndices.isEmpty
                  ? '탭해서 선택'
                  : '${selectedSideIndices.length}개 선택됨',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.deliveryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < menu.sideItems.length; i++)
          _buildSelectableSideCard(
            index: i,
            item: menu.sideItems[i],
            isSelected: selectedSideIndices.contains(i),
            isRecommended: comboResult.recommendedIndices.contains(i),
            isBlockedByPreference: blockedSideIndices.contains(i),
          ),
      ],
    );
  }

  Widget _buildAutoComboCard(MenuData menu) {
    if (comboResult.alreadyMet) {
      return Container(
        key: const Key('delivery-combo-box'),
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.successGreen.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.successGreen.withValues(alpha: 0.35),
          ),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle, color: AppTheme.successGreen, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                '이미 최소 주문 금액을 충족하여 추가 사이드 추천이 필요하지 않습니다.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.successGreen,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (!comboResult.isPossible || comboResult.recommendedIndices.isEmpty) {
      return Container(
        key: const Key('delivery-combo-box'),
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.primaryOrange.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.primaryOrange.withValues(alpha: 0.3),
          ),
        ),
        child: const Text(
          '최소 주문 금액 맞춤 조합: 비선호·알레르기 조건을 통과한 남은 사이드 조합으로 부족 금액을 채울 수 없습니다.',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B4423),
          ),
        ),
      );
    }

    final names = comboResult.recommendedIndices
        .map((idx) => menu.sideItems[idx].name)
        .join(' + ');

    return Container(
      key: const Key('delivery-combo-box'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryOrange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryOrange.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: AppTheme.primaryOrange,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  '최소 주문 금액 맞춤 조합',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryOrange,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            '최소 주문 금액을 충족하는 가장 저렴한 사이드 조합이에요.',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            '$names (+${formatWon(comboResult.addedCost)})',
            key: const Key('delivery-combo-names'),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '적용 시 예상 주문 금액: ${formatWon(comboResult.projectedTotal)}',
            key: const Key('delivery-combo-projected-total'),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              key: const Key('apply-recommended-combo-button'),
              onPressed: onApplyRecommendedCombo,
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text(
                '추천 조합 적용하기',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryOrange,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectableSideCard({
    required int index,
    required DeliverySideItem item,
    required bool isSelected,
    required bool isRecommended,
    required bool isBlockedByPreference,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: isSelected
            ? AppTheme.deliveryBlue.withValues(alpha: 0.06)
            : AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('delivery-side-card-$index'),
          onTap: () => onToggleSide(index),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? AppTheme.deliveryBlue
                    : isRecommended
                    ? AppTheme.primaryOrange.withValues(alpha: 0.5)
                    : Colors.black12,
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  size: 22,
                  color: isSelected
                      ? AppTheme.deliveryBlue
                      : Colors.grey.shade400,
                ),
                const SizedBox(width: 12),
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
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          if (isRecommended && !isSelected)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryOrange.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '맞춤 추천',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryOrange,
                                ),
                              ),
                            ),
                          if (isBlockedByPreference)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.allergyRed.withValues(
                                  alpha: 0.10,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '취향/알레르기 제외',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.allergyRed,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.description,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '+${formatWon(item.price)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? AppTheme.deliveryBlue
                        : AppTheme.textSecondary,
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
