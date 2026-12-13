import '../models/menu_models.dart';
import '../models/user_preferences.dart';
import 'recommendation_service.dart';

class PersonalizedMealPlan {
  final List<int> recommendedSideIndices;
  final Set<int> blockedSideIndices;
  final Map<int, SideEvaluationResult> sideEvaluations;
  final String summaryReason;

  const PersonalizedMealPlan({
    required this.recommendedSideIndices,
    required this.blockedSideIndices,
    this.sideEvaluations = const {},
    required this.summaryReason,
  });
}

class DeliveryComboService {
  const DeliveryComboService();

  /// 개인 맞춤 1인 한 끼 사이드 조합 자동 추천 (음식 궁합·1인 식사 구성·취향·알레르기 기반)
  PersonalizedMealPlan buildPersonalizedMealPlan({
    required MenuData menu,
    required UserPreferences preferences,
    RecommendationService recommendationService = const RecommendationService(),
  }) {
    final eligibleIndices = <int>[];
    final blockedIndices = <int>{};
    final evaluations = <int, SideEvaluationResult>{};

    for (int i = 0; i < menu.sideItems.length; i++) {
      final side = menu.sideItems[i];
      final evaluation = recommendationService.evaluateSide(side, preferences);
      evaluations[i] = evaluation;
      if (evaluation.isBlocked) {
        blockedIndices.add(i);
      } else {
        eligibleIndices.add(i);
      }
    }

    if (eligibleIndices.isEmpty) {
      return PersonalizedMealPlan(
        recommendedSideIndices: const [],
        blockedSideIndices: blockedIndices,
        sideEvaluations: evaluations,
        summaryReason: '현재 비선호·알레르기 조건을 통과한 추가 사이드가 없어 메인 메뉴 단독 구성을 추천해요.',
      );
    }

    eligibleIndices.sort((a, b) {
      final priorityCompare = menu.sideItems[a].comboPriority.compareTo(
        menu.sideItems[b].comboPriority,
      );
      if (priorityCompare != 0) return priorityCompare;
      return a.compareTo(b);
    });

    // 1인 식사 기준 과도한 추가를 강요하지 않도록 최우선 궁합 1종(또는 priority <= 2가 있으면 최대 2종)만 추천
    final recommended = <int>[eligibleIndices.first];
    if (eligibleIndices.length >= 2 &&
        menu.sideItems[eligibleIndices[1]].comboPriority <= 2) {
      recommended.add(eligibleIndices[1]);
    }

    return PersonalizedMealPlan(
      recommendedSideIndices: recommended,
      blockedSideIndices: blockedIndices,
      sideEvaluations: evaluations,
      summaryReason: '메인 음식과의 궁합과 1인 식사량, 등록된 취향·알레르기 조건을 반영해 어울리는 조합을 골랐어요.',
    );
  }
}
