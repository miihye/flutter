class UserPreferences {
  static const List<String> presetDislikedIngredients = [
    '오이',
    '당근',
    '양파',
    '버섯',
    '가지',
    '파프리카',
    '토마토',
    '파',
    '마늘',
    '고수',
    '해산물',
  ];

  static const List<String> presetAllergies = [
    '달걀',
    '우유',
    '땅콩',
    '대두',
    '밀',
    '새우',
    '게',
    '돼지고기',
    '소고기',
    '닭고기',
    '조개류',
  ];

  final List<String> dislikedIngredients;
  final List<String> allergies;

  const UserPreferences({
    this.dislikedIngredients = const [],
    this.allergies = const [],
  });

  int get totalCount => dislikedIngredients.length + allergies.length;

  UserPreferences copyWith({
    List<String>? dislikedIngredients,
    List<String>? allergies,
  }) {
    return UserPreferences(
      dislikedIngredients: dislikedIngredients ?? this.dislikedIngredients,
      allergies: allergies ?? this.allergies,
    );
  }

  Map<String, dynamic> toJson() {
    return {'dislikedIngredients': dislikedIngredients, 'allergies': allergies};
  }

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      dislikedIngredients: (json['dislikedIngredients'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      allergies: (json['allergies'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
