import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/counter_model.dart';

class StorageUtil {
  static const String _key = 'counters';
  static const String _dateKey = 'counters_date';

  // Save counters with today's date
  static Future<void> saveCounters(List<CounterModel> counters) async {
    final prefs = await SharedPreferences.getInstance();
    final listJson = counters.map((counter) => counter.toJson()).toList();
    final today = DateTime.now();
    final dateString = "${today.year}-${today.month}-${today.day}";

    prefs.setString(_key, jsonEncode(listJson));
    prefs.setString(_dateKey, dateString);
  }

  // Load counters if from today, else return empty list
  static Future<List<CounterModel>> loadCounters() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString(_dateKey);
    final today = DateTime.now();
    final todayString = "${today.year}-${today.month}-${today.day}";

    if (savedDate == todayString) {
      final jsonString = prefs.getString(_key);
      if (jsonString == null) return [];
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((jsonItem) => CounterModel.fromJson(jsonItem))
          .toList();
    } else {
      // Clear stale data
      await prefs.remove(_key);
      await prefs.remove(_dateKey);
      return [];
    }
  }
}
