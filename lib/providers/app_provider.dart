import 'dart:async';
import 'package:flutter/material.dart';

import '../models/usage_app.dart';
import '../services/app_service.dart';
import '../services/limit_service.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  AppProvider() {
    loadData();
  }

  // ==========================
  // USER DATA
  // ==========================

  int points = 0;
  int streak = 1;
  int bonusMinutes = 0;

  // ==========================
  // DAILY GOAL
  // ==========================

  int dailyGoalMinutes = 120;
  int todayUsageMinutes = 0;

  // ==========================
  // POMODORO
  // ==========================

  int completedPomodoros = 0;

  static const int pomodoroDuration = 10;

  int remainingSeconds = pomodoroDuration;

  bool isRunning = false;

  Timer? _timer;

  // ==========================
  // LIVE USAGE
  // ==========================

  List<UsageApp> usageApps = [];

  // ==========================
  // LOAD SAVED DATA
  // ==========================

  Future<void> loadData() async {
    points = await StorageService.loadPoints();
    streak = await StorageService.loadStreak();
    dailyGoalMinutes = await StorageService.loadGoal();
    completedPomodoros = await StorageService.loadPomodoros();
    todayUsageMinutes = await StorageService.loadUsage();

    await loadUsage();

    notifyListeners();
  }

  // ==========================
  // LOAD LIVE APP USAGE
  // ==========================

  Future<void> loadUsage() async {
    usageApps = await AppService.getUsageToday();

    final limits = await LimitService.loadLimits();

    final exceeded = <String>{};

    for (final usage in usageApps) {
      final match = limits.where(
        (l) => l.packageName == usage.packageName,
      );

      if (match.isEmpty) continue;

      final limit = match.first.limitMinutes;

      if (usage.minutes >= limit) {
        exceeded.add(usage.packageName);
      }
    }

    print("========== LIMIT CHECK ==========");

    for (final app in usageApps) {
      print("${app.appName}: ${app.minutes} min");
    }

    print("Exceeded packages: $exceeded");

    await AppService.saveExceededApps(
      exceeded.toList(),
    );

    notifyListeners();
  }

  void setUsageApps(List<UsageApp> apps) {
    usageApps = apps;
    notifyListeners();
  }

  // ==========================
  // POMODORO
  // ==========================

  Future<void> startPomodoro() async {
    if (isRunning) return;

    await AppService.startBlocking();

    isRunning = true;

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (remainingSeconds > 0) {
          remainingSeconds--;
          notifyListeners();
        } else {
          completePomodoro();
        }
      },
    );

    notifyListeners();
  }

  Future<void> pausePomodoro() async {
    _timer?.cancel();

    isRunning = false;

    await AppService.stopBlocking();

    notifyListeners();
  }

  Future<void> resetPomodoro() async {
    _timer?.cancel();

    isRunning = false;

    remainingSeconds = pomodoroDuration;

    await AppService.stopBlocking();

    notifyListeners();
  }

  Future<void> completePomodoro() async {
    _timer?.cancel();

    isRunning = false;

    completedPomodoros++;

    points += 25;

    await AppService.stopBlocking();

    await StorageService.savePomodoros(completedPomodoros);
    await StorageService.savePoints(points);

    remainingSeconds = pomodoroDuration;

    notifyListeners();
  }

  // ==========================
  // DAILY GOAL
  // ==========================

  void updateUsage(int minutes) {
    todayUsageMinutes = minutes;
    StorageService.saveUsage(minutes);
    notifyListeners();
  }

  void setDailyGoal(int minutes) {
    dailyGoalMinutes = minutes;
    StorageService.saveGoal(minutes);
    notifyListeners();
  }

  // ==========================
  // REWARDS
  // ==========================

  void addPoints(int value) {
    points += value;
    StorageService.savePoints(points);
    notifyListeners();
  }

  void incrementStreak() {
    streak++;
    StorageService.saveStreak(streak);
    notifyListeners();
  }

  void addBonusMinutes(int minutes) {
    bonusMinutes += minutes;
    notifyListeners();
  }

  // ==========================
  // GETTERS
  // ==========================

  double get progress {
    if (dailyGoalMinutes == 0) return 0;

    return (totalUsage / dailyGoalMinutes).clamp(0.0, 1.0);
  }

  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;

    return "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  int get totalUsage =>
      usageApps.fold(
        0,
        (sum, app) => sum + app.minutes,
      );

  int get appsOverLimit =>
      usageApps.where((e) => e.isOverLimit).length;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}