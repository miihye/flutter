import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal_record.dart';
import '../models/user_preferences.dart';

class StorageService {
  static const String _preferencesKey = 'what_to_eat_preferences_v1';
  static const String _mealRecordsKey = 'what_to_eat_meal_records_v1';

  Future<UserPreferences> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_preferencesKey);
    if (raw == null || raw.isEmpty) {
      return const UserPreferences();
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return UserPreferences.fromJson(decoded);
    } catch (_) {
      return const UserPreferences();
    }
  }

  Future<void> savePreferences(UserPreferences preferences) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_preferencesKey, jsonEncode(preferences.toJson()));
  }

  Future<List<MealRecord>> loadMealRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mealRecordsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final records = decoded
          .map((item) => MealRecord.fromJson(item as Map<String, dynamic>))
          .toList();
      records.sort((a, b) => b.eatenAt.compareTo(a.eatenAt));
      return records;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMealRecords(List<MealRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(records.map((r) => r.toJson()).toList());
    await prefs.setString(_mealRecordsKey, encoded);
  }
}
