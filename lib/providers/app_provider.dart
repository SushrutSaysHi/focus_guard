import 'dart:async';
import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/blocking_service.dart';
import '../models/app_usage.dart';
import '../models/usage_app.dart';
import '../services/app_service.dart';

class AppProvider extends ChangeNotifier {
    AppProvider() {
        loadData();
    }
  // ==========================
  // USER DATA
  // ==========================

  int points = 0;
  int streak = 1;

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
  // SAMPLE APP USAGE
  // (Later replaced with Android UsageStats)
  // ==========================

  List<UsageApp> appUsage = [];

  // ==========================
  // POMODORO FUNCTIONS
  // ==========================

  Future<void> startPomodoro() async {
  if (isRunning) return;

  await BlockingService.startBlocking();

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

  await BlockingService.stopBlocking();

  notifyListeners();
}

  Future<void> resetPomodoro() async {
  _timer?.cancel();

  isRunning = false;

  remainingSeconds = pomodoroDuration;

  await BlockingService.stopBlocking();

  notifyListeners();
}

  Future<void> completePomodoro() async {
  _timer?.cancel();

  isRunning = false;

  await BlockingService.stopBlocking();

  completedPomodoros++;

  points += 25;

  StorageService.savePomodoros(completedPomodoros);
  StorageService.savePoints(points);

  remainingSeconds = pomodoroDuration;

  notifyListeners();
}

  // ==========================
  // SCREEN TIME
  // ==========================

  Future<void> loadUsage() async {
  appUsage = await AppService.getUsageToday();
  notifyListeners();
}

  Future<void> loadData() async {

  points = await StorageService.loadPoints();
  streak = await StorageService.loadStreak();
  dailyGoalMinutes = await StorageService.loadGoal();
  completedPomodoros = await StorageService.loadPomodoros();
  todayUsageMinutes = await StorageService.loadUsage();

  await loadUsage();

  notifyListeners();
}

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
int bonusMinutes = 0;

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

  int get totalUsage {
  return appUsage.fold(
    0,
    (sum, app) => sum + app.minutes,
  );
}

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
