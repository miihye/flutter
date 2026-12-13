import 'dart:math';

import '../models/meal_record.dart';
import '../models/menu_models.dart';
import '../models/user_preferences.dart';

class RecommendationOutcome {
  final MenuData? menu;
  final String selectedTime;
  final String selectedCategory;
  final int baseCount;
  final int allergyExcludedCount;
  final int dislikedExcludedCount;
  final int recentExcludedCount;
  final int appliedDislikedCount;
  final int appliedAllergyCount;
  final int appliedRecentCount;
  final bool relaxedDisliked;
  final bool relaxedRecent;
  final String? allergyNotice;

  const RecommendationOutcome({
    required this.menu,
    required this.selectedTime,
    required this.selectedCategory,
    required this.baseCount,
    required this.allergyExcludedCount,
    required this.dislikedExcludedCount,
    required this.recentExcludedCount,
    this.appliedDislikedCount = 0,
    this.appliedAllergyCount = 0,
    this.appliedRecentCount = 0,
    this.relaxedDisliked = false,
    this.relaxedRecent = false,
    this.allergyNotice,
  });

  bool get hasMenu => menu != null;
}

enum SideBlockReasonType {
  none,
  allergyConfirmed,
  allergyUnconfirmed,
  disliked,
}

class SideEvaluationResult {
  final SideBlockReasonType reasonType;
  final List<String> matchedAllergens;
  final List<String> matchedDisliked;

  const SideEvaluationResult({
    required this.reasonType,
    this.matchedAllergens = const [],
    this.matchedDisliked = const [],
  });

  bool get isBlocked => reasonType != SideBlockReasonType.none;
  bool get isAllergyBlocked =>
      reasonType == SideBlockReasonType.allergyConfirmed ||
      reasonType == SideBlockReasonType.allergyUnconfirmed;
}

class RecommendationService {
  const RecommendationService();

  static const Map<String, List<String>> _ingredientAliases = {
    '파': ['대파', '쪽파', '실파', '파기름'],
    '해산물': ['새우', '게', '오징어', '조개', '미역', '연어', '참치', '날치알', '어묵'],
    '버섯': ['팽이버섯', '표고버섯', '새송이버섯', '느타리버섯', '버섯'],
    '달걀': ['계란', '달걀', '특란', '노른자', '마요네즈'],
    '우유': ['우유', '치즈', '모짜렐라', '버터', '크림'],
    '대두': ['된장', '간장', '진간장', '국간장', '두부', '콩', '고추장'],
    '밀': ['밀가루', '면', '짜장', '우동', '라면', '라볶이', '튀김', '군만두', '빵'],
    '돼지고기': ['돼지', '목살', '삼겹', '앞다리살', '스팸', '돈카츠', '보쌈', '수육', '순대'],
    '소고기': ['소고기', '차돌박이', '차돌'],
    '닭고기': ['닭', '닭발', '치킨', '순살'],
    '조개류': ['조개', '바지락', '홍합', '굴소스', '굴'],
  };

  static bool matchesIngredientText(String target, String keyword) {
    final normalizedTarget = target.trim().toLowerCase();
    final normalizedKeyword = keyword.trim().toLowerCase();
    if (normalizedTarget.isEmpty || normalizedKeyword.isEmpty) {
      return false;
    }

    if (normalizedKeyword == '파') {
      final tokens = normalizedTarget.split(RegExp(r'[\s,/·()]+'));
      return tokens.any(
        (t) =>
            t == '파' ||
            t.startsWith('대파') ||
            t.startsWith('쪽파') ||
            t.startsWith('실파') ||
            t.startsWith('파기름'),
      );
    }

    if (normalizedTarget.contains(normalizedKeyword)) {
      return true;
    }

    final aliases = _ingredientAliases[normalizedKeyword];
    if (aliases != null) {
      for (final alias in aliases) {
        if (normalizedTarget.contains(alias.toLowerCase())) {
          return true;
        }
      }
    }
    return false;
  }

  bool menuContainsDisliked(MenuData menu, List<String> disliked) {
    if (disliked.isEmpty) return false;
    final corpus = [
      menu.name,
      ...menu.mainIngredients,
      ...menu.seasonings,
      menu.infoContent,
    ];
    for (final d in disliked) {
      for (final text in corpus) {
        if (matchesIngredientText(text, d)) {
          return true;
        }
      }
    }
    return false;
  }

  bool sideContainsDisliked(DeliverySideItem side, List<String> disliked) {
    if (disliked.isEmpty) return false;
    final corpus = [side.name, side.description, ...side.ingredients];
    for (final d in disliked) {
      for (final text in corpus) {
        if (matchesIngredientText(text, d)) {
          return true;
        }
      }
    }
    return false;
  }

  AllergyIngredientStatus _resolveAllergyStatus(
    Map<String, AllergyIngredientStatus> map,
    String allergen,
  ) {
    final trimmed = allergen.trim();
    if (map.containsKey(trimmed)) {
      return map[trimmed]!;
    }
    if (trimmed == '계란' && map.containsKey('달걀')) {
      return map['달걀']!;
    }
    if (trimmed == '달걀' && map.containsKey('계란')) {
      return map['계란']!;
    }
    return AllergyIngredientStatus.unconfirmed;
  }

  /// 알레르기 재료별 판정:
  /// - confirmedIncluded 또는 unconfirmed가 하나라도 있으면 제외 (일반 추천 불가)
  /// - 등록된 모든 알레르기가 명시적으로 notInRecipe일 때만 통과
  bool isMenuBlockedByAllergy(MenuData menu, List<String> allergies) {
    if (allergies.isEmpty) return false;
    for (final allergen in allergies) {
      final status = _resolveAllergyStatus(menu.allergyStatusMap, allergen);
      if (status == AllergyIngredientStatus.confirmedIncluded ||
          status == AllergyIngredientStatus.unconfirmed) {
        return true;
      }
    }
    return false;
  }

  bool isSideBlockedByAllergy(DeliverySideItem side, List<String> allergies) {
    if (allergies.isEmpty) return false;
    for (final allergen in allergies) {
      final status = _resolveAllergyStatus(side.allergyStatusMap, allergen);
      if (status == AllergyIngredientStatus.confirmedIncluded ||
          status == AllergyIngredientStatus.unconfirmed) {
        return true;
      }
    }
    return false;
  }

  /// 사이드 메뉴의 알레르기(우선) 및 비선호 제외 사유와 원인 재료를 상세 판정한다.
  SideEvaluationResult evaluateSide(
    DeliverySideItem side,
    UserPreferences preferences,
  ) {
    final confirmedAllergens = <String>[];
    final unconfirmedAllergens = <String>[];

    for (final allergen in preferences.allergies) {
      final status = _resolveAllergyStatus(side.allergyStatusMap, allergen);
      if (status == AllergyIngredientStatus.confirmedIncluded) {
        confirmedAllergens.add(allergen);
      } else if (status == AllergyIngredientStatus.unconfirmed) {
        unconfirmedAllergens.add(allergen);
      }
    }

    if (confirmedAllergens.isNotEmpty) {
      return SideEvaluationResult(
        reasonType: SideBlockReasonType.allergyConfirmed,
        matchedAllergens: confirmedAllergens,
      );
    }
    if (unconfirmedAllergens.isNotEmpty) {
      return SideEvaluationResult(
        reasonType: SideBlockReasonType.allergyUnconfirmed,
        matchedAllergens: unconfirmedAllergens,
      );
    }

    final matchedDisliked = <String>[];
    final corpus = [side.name, side.description, ...side.ingredients];
    for (final disliked in preferences.dislikedIngredients) {
      final hasMatch = corpus.any(
        (text) => matchesIngredientText(text, disliked),
      );
      if (hasMatch) {
        matchedDisliked.add(disliked);
      }
    }

    if (matchedDisliked.isNotEmpty) {
      return SideEvaluationResult(
        reasonType: SideBlockReasonType.disliked,
        matchedDisliked: matchedDisliked,
      );
    }

    return const SideEvaluationResult(reasonType: SideBlockReasonType.none);
  }

  String? buildAllergyNotice(MenuData menu, UserPreferences preferences) {
    if (preferences.allergies.isEmpty) return null;
    final joined = preferences.allergies.join(', ');
    if (menu.category == '집밥') {
      return '등록한 알레르기($joined)는 레시피 원재료 기준 미포함이나, 시판 양념·복합 재료 성분 및 조리 환경 교차접촉 여부를 반드시 직접 확인하세요.';
    }
    return '등록한 알레르기($joined)는 기본 구성 기준 미포함이나, 실제 매장별 사용 재료 및 교차접촉 여부를 주문 전 반드시 확인하세요.';
  }

  RecommendationOutcome recommend({
    required List<MenuData> menuList,
    required String time,
    required String category,
    required UserPreferences preferences,
    required List<MealRecord> mealRecords,
    MenuData? previousMenu,
    DateTime? now,
    bool allowDislikedOverride = false,
    bool allowRecentOverride = false,
    Random? random,
  }) {
    final referenceDate = now ?? DateTime.now();

    // 1~2단계: 시간대 & 식사 방식 필터
    final baseList = menuList
        .where((m) => m.time == time && m.category == category)
        .toList();

    // 3단계: 알레르기 포함 확인 및 성분 미확인 후보 제외 (완화 불가)
    final afterAllergy = <MenuData>[];
    int allergyExcludedCount = 0;
    for (final m in baseList) {
      if (isMenuBlockedByAllergy(m, preferences.allergies)) {
        allergyExcludedCount++;
      } else {
        afterAllergy.add(m);
      }
    }

    // 4단계: 싫어하는 재료 제외
    final afterDisliked = <MenuData>[];
    int dislikedExcludedCount = 0;
    for (final m in afterAllergy) {
      if (!allowDislikedOverride &&
          menuContainsDisliked(m, preferences.dislikedIngredients)) {
        dislikedExcludedCount++;
      } else {
        afterDisliked.add(m);
      }
    }

    // 5단계: 최근 7일간 실제 먹은 메뉴(동일 groupId 포함) 제외
    final excludedMenuIds = <String>{};
    final excludedGroupIds = <String>{};
    int activeRecentRecords = 0;
    for (final record in mealRecords) {
      if (record.isExcludedOn(referenceDate)) {
        activeRecentRecords++;
        excludedMenuIds.add(record.menuId);
        excludedGroupIds.add(record.groupId);
      }
    }

    final afterRecent = <MenuData>[];
    int recentExcludedCount = 0;
    for (final m in afterDisliked) {
      final isRecentlyEaten =
          excludedMenuIds.contains(m.effectiveId) ||
          excludedGroupIds.contains(m.effectiveGroupId);
      if (!allowRecentOverride && isRecentlyEaten) {
        recentExcludedCount++;
      } else {
        afterRecent.add(m);
      }
    }

    if (afterRecent.isEmpty) {
      return RecommendationOutcome(
        menu: null,
        selectedTime: time,
        selectedCategory: category,
        baseCount: baseList.length,
        allergyExcludedCount: allergyExcludedCount,
        dislikedExcludedCount: dislikedExcludedCount,
        recentExcludedCount: recentExcludedCount,
        appliedDislikedCount: allowDislikedOverride
            ? 0
            : preferences.dislikedIngredients.length,
        appliedAllergyCount: preferences.allergies.length,
        appliedRecentCount: allowRecentOverride ? 0 : activeRecentRecords,
        relaxedDisliked: allowDislikedOverride,
        relaxedRecent: allowRecentOverride,
      );
    }

    // 6단계: 직전 추천 메뉴 중복 방지
    List<MenuData> candidates = List<MenuData>.from(afterRecent);
    if (candidates.length > 1 && previousMenu != null) {
      final nonDuplicate = candidates
          .where((m) => m.effectiveId != previousMenu.effectiveId)
          .toList();
      if (nonDuplicate.isNotEmpty) {
        candidates = nonDuplicate;
      }
    }

    // 7단계: 남은 후보 중 무작위 추천
    candidates.shuffle(random);
    final selected = candidates.first;

    return RecommendationOutcome(
      menu: selected,
      selectedTime: time,
      selectedCategory: category,
      baseCount: baseList.length,
      allergyExcludedCount: allergyExcludedCount,
      dislikedExcludedCount: dislikedExcludedCount,
      recentExcludedCount: recentExcludedCount,
      appliedDislikedCount: allowDislikedOverride
          ? 0
          : preferences.dislikedIngredients.length,
      appliedAllergyCount: preferences.allergies.length,
      appliedRecentCount: allowRecentOverride ? 0 : activeRecentRecords,
      relaxedDisliked: allowDislikedOverride,
      relaxedRecent: allowRecentOverride,
      allergyNotice: buildAllergyNotice(selected, preferences),
    );
  }
}
