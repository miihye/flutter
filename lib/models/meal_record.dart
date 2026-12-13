class MealRecord {
  final String id;
  final String menuId;
  final String menuName;
  final String groupId;
  final DateTime eatenAt;
  final String time;
  final String category;
  final List<String> selectedSides;
  final int? estimatedTotalPrice;

  const MealRecord({
    required this.id,
    required this.menuId,
    required this.menuName,
    required this.groupId,
    required this.eatenAt,
    required this.time,
    required this.category,
    this.selectedSides = const [],
    this.estimatedTotalPrice,
  });

  DateTime get eatenDateOnly =>
      DateTime(eatenAt.year, eatenAt.month, eatenAt.day);

  DateTime get rerecommendAvailableDate =>
      eatenDateOnly.add(const Duration(days: 7));

  bool isExcludedOn(DateTime referenceDate) {
    final refDateOnly = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    final diffDays = refDateOnly.difference(eatenDateOnly).inDays;
    return diffDays >= 0 && diffDays < 7;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'menuId': menuId,
      'menuName': menuName,
      'groupId': groupId,
      'eatenAt': eatenAt.toIso8601String(),
      'time': time,
      'category': category,
      'selectedSides': selectedSides,
      'estimatedTotalPrice': estimatedTotalPrice,
    };
  }

  factory MealRecord.fromJson(Map<String, dynamic> json) {
    return MealRecord(
      id: json['id'] as String,
      menuId: json['menuId'] as String,
      menuName: json['menuName'] as String,
      groupId: json['groupId'] as String,
      eatenAt: DateTime.parse(json['eatenAt'] as String),
      time: json['time'] as String,
      category: json['category'] as String,
      selectedSides: (json['selectedSides'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      estimatedTotalPrice: json['estimatedTotalPrice'] as int?,
    );
  }
}
