enum AllergyIngredientStatus {
  /// 레시피 또는 성분에 포함이 확인된 상태
  confirmedIncluded,

  /// 레시피 원재료 기준으로는 포함되지 않은 상태 (안전 보장은 아님)
  notInRecipe,

  /// 성분 정보 또는 매장 조리/교차접촉 여부가 미확인된 상태
  unconfirmed,
}

class DeliverySideItem {
  final String name;
  final String description;
  final List<String> ingredients;
  final Map<String, AllergyIngredientStatus> allergyStatusMap;
  final String? pairingReason;
  final int comboPriority;

  const DeliverySideItem({
    required this.name,
    required this.description,
    this.ingredients = const [],
    this.allergyStatusMap = const {},
    this.pairingReason,
    this.comboPriority = 99,
  });
}

class MenuData {
  final String? id;
  final String? groupId;
  final String name;
  final String category;
  final String time;
  final String infoTitle;
  final String infoContent;
  final List<String> mainIngredients;
  final List<String> seasonings;
  final Map<String, AllergyIngredientStatus> allergyStatusMap;
  final String? imagePath;
  final String? cookingTime;
  final String? difficulty;
  final List<DeliverySideItem> sideItems;
  final List<String> featureTags;
  final String? soloMealInfo;
  final String? mainDescription;
  final String? standaloneAdvice;
  final List<String> searchKeywords;

  const MenuData({
    this.id,
    this.groupId,
    required this.name,
    required this.category,
    required this.time,
    required this.infoTitle,
    required this.infoContent,
    this.mainIngredients = const [],
    this.seasonings = const [],
    this.allergyStatusMap = const {},
    this.imagePath,
    this.cookingTime,
    this.difficulty,
    this.sideItems = const [],
    this.featureTags = const [],
    this.soloMealInfo,
    this.mainDescription,
    this.standaloneAdvice,
    this.searchKeywords = const [],
  });

  String get effectiveId => id ?? name;
  String get effectiveGroupId => groupId ?? name;
}
