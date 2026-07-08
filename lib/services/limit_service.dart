import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_limit.dart';

class LimitService {
  static const _key = "daily_limits";

  static Future<void> saveLimits(List<AppLimit> limits) async {
    final prefs = await SharedPreferences.getInstance();

    final data = limits
        .map((e) => jsonEncode(e.toMap()))
        .toList();

    await prefs.setStringList(_key, data);
  }

  static Future<List<AppLimit>> loadLimits() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getStringList(_key) ?? [];

    return data.map((e) {
      return AppLimit.fromMap(
        jsonDecode(e),
      );
    }).toList();
  }

  static Future<AppLimit?> getLimit(String package) async {
  final limits = await loadLimits();

  try {
    return limits.firstWhere(
      (e) => e.packageName == package,
    );
  } catch (_) {
    return null;
  }
}
}