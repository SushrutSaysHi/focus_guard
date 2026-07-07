import 'dart:async';
import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/app_usage.dart';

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

  final List<AppUsage> appUsage = const [
    AppUsage(
      appName: "Instagram",
      usedMinutes: 46,
      limitMinutes: 30,
      icon: "📷",
    ),
    AppUsage(
      appName: "YouTube",
      usedMinutes: 38,
      limitMinutes: 45,
      icon: "▶️",
    ),
    AppUsage(
      appName: "Facebook",
      usedMinutes: 12,
      limitMinutes: 20,
      icon: "📘",
    ),
    AppUsage(
      appName: "WhatsApp",
      usedMinutes: 22,
      limitMinutes: 30,
      icon: "💬",
    ),
  ];

  // ==========================
  // POMODORO FUNCTIONS
  // ==========================

  void startPomodoro() {
    if (isRunning) return;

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

  void pausePomodoro() {
    _timer?.cancel();
    isRunning = false;
    notifyListeners();
  }

  void resetPomodoro() {
    _timer?.cancel();
    isRunning = false;
    remainingSeconds = pomodoroDuration;
    notifyListeners();
  }

  void completePomodoro() {
    _timer?.cancel();

    isRunning = false;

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
      (sum, app) => sum + app.usedMinutes,
    );
  }

  int get appsOverLimit {
    return appUsage.where((app) => app.isOverLimit).length;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
  Future<void> loadData() async {
  points = await StorageService.loadPoints();
  streak = await StorageService.loadStreak();
  dailyGoalMinutes = await StorageService.loadGoal();
  completedPomodoros = await StorageService.loadPomodoros();
  todayUsageMinutes = await StorageService.loadUsage();

  notifyListeners();
}
}