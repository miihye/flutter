enum AllergyIngredientStatus {
  /// 레시피 또는 성분에 포함이 확인된 상태
  confirmedIncluded,

  /// 레시피 원재료 기준으로는 포함되지 않은 상태 (안전 보장은 아님)
  notInRecipe,

  /// 성분 정보 또는 매장 조리/교차접촉 여부가 미확인된 상태
  unconfirmed,
}

String formatWon(int amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return '${isNegative ? '-' : ''}${buffer.toString()}원';
}

class DeliverySideItem {
  final String name;
  final String description;
  final int price;
  final List<String> ingredients;
  final Map<String, AllergyIngredientStatus> allergyStatusMap;

  const DeliverySideItem({
    required this.name,
    required this.description,
    required this.price,
    this.ingredients = const [],
    this.allergyStatusMap = const {},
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
  final int? mainPrice;
  final int? minOrderPrice;
  final List<DeliverySideItem> sideItems;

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
    this.mainPrice,
    this.minOrderPrice,
    this.sideItems = const [],
  });

  String get effectiveId => id ?? name;
  String get effectiveGroupId => groupId ?? name;
}
