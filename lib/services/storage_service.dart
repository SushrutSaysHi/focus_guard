import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _pointsKey = 'points';
  static const _streakKey = 'streak';
  static const _goalKey = 'daily_goal';
  static const _pomodoroKey = 'pomodoros';
  static const _usageKey = 'today_usage';

  // Save methods

  static Future<void> savePoints(int points) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_pointsKey, points);
  }

  static Future<void> saveStreak(int streak) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_streakKey, streak);
  }

  static Future<void> saveGoal(int goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_goalKey, goal);
  }

  static Future<void> savePomodoros(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_pomodoroKey, value);
  }

  static Future<void> saveUsage(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_usageKey, value);
  }

  // Load methods

  static Future<int> loadPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_pointsKey) ?? 0;
  }

  static Future<int> loadStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 1;
  }

  static Future<int> loadGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_goalKey) ?? 120;
  }

  static Future<int> loadPomodoros() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_pomodoroKey) ?? 0;
  }

  static Future<int> loadUsage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_usageKey) ?? 0;
  }
}