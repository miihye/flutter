import '../models/menu_models.dart';
import '../models/user_preferences.dart';
import 'recommendation_service.dart';

class DeliveryComboResult {
  final List<int> recommendedIndices;
  final int addedCost;
  final int projectedTotal;
  final bool alreadyMet;
  final bool isPossible;

  const DeliveryComboResult({
    required this.recommendedIndices,
    required this.addedCost,
    required this.projectedTotal,
    required this.alreadyMet,
    required this.isPossible,
  });
}

class DeliveryComboService {
  const DeliveryComboService();

  DeliveryComboResult calculateOptimalCombo({
    required MenuData menu,
    required Set<int> selectedIndices,
    required UserPreferences preferences,
    RecommendationService recommendationService = const RecommendationService(),
  }) {
    final mainPrice = menu.mainPrice ?? 0;
    final minOrderPrice = menu.minOrderPrice ?? 0;

    int selectedSideCost = 0;
    for (final idx in selectedIndices) {
      if (idx >= 0 && idx < menu.sideItems.length) {
        selectedSideCost += menu.sideItems[idx].price;
      }
    }

    final currentTotal = mainPrice + selectedSideCost;
    final shortfall = minOrderPrice - currentTotal;

    if (shortfall <= 0) {
      return DeliveryComboResult(
        recommendedIndices: const [],
        addedCost: 0,
        projectedTotal: currentTotal,
        alreadyMet: true,
        isPossible: true,
      );
    }

    // 이미 선택되지 않았고 비선호/알레르기 필터링을 통과한 사이드만 후보로 사용
    final eligibleIndices = <int>[];
    for (int i = 0; i < menu.sideItems.length; i++) {
      if (selectedIndices.contains(i)) continue;
      final side = menu.sideItems[i];
      if (recommendationService.isSideBlockedByAllergy(
        side,
        preferences.allergies,
      )) {
        continue;
      }
      if (recommendationService.sideContainsDisliked(
        side,
        preferences.dislikedIngredients,
      )) {
        continue;
      }
      eligibleIndices.add(i);
    }

    if (eligibleIndices.isEmpty) {
      return DeliveryComboResult(
        recommendedIndices: const [],
        addedCost: 0,
        projectedTotal: currentTotal,
        alreadyMet: false,
        isPossible: false,
      );
    }

    int? bestCost;
    List<int> bestIndices = const [];

    void search(int pos, int currentAddedCost, List<int> chosen) {
      if (bestCost != null && currentAddedCost > bestCost!) {
        return;
      }
      if (currentAddedCost >= shortfall) {
        if (bestCost == null ||
            currentAddedCost < bestCost! ||
            (currentAddedCost == bestCost! &&
                chosen.length < bestIndices.length)) {
          bestCost = currentAddedCost;
          bestIndices = List<int>.from(chosen);
        }
        return;
      }
      if (pos >= eligibleIndices.length) {
        return;
      }

      final sideIdx = eligibleIndices[pos];
      final sidePrice = menu.sideItems[sideIdx].price;

      chosen.add(sideIdx);
      search(pos + 1, currentAddedCost + sidePrice, chosen);
      chosen.removeLast();

      search(pos + 1, currentAddedCost, chosen);
    }

    search(0, 0, []);

    if (bestCost == null) {
      return DeliveryComboResult(
        recommendedIndices: const [],
        addedCost: 0,
        projectedTotal: currentTotal,
        alreadyMet: false,
        isPossible: false,
      );
    }

    return DeliveryComboResult(
      recommendedIndices: bestIndices,
      addedCost: bestCost!,
      projectedTotal: currentTotal + bestCost!,
      alreadyMet: false,
      isPossible: true,
    );
  }
}
