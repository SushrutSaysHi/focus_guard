class AppUsage {
  final String appName;
  final int usedMinutes;
  final int limitMinutes;
  final String icon;

  const AppUsage({
    required this.appName,
    required this.usedMinutes,
    required this.limitMinutes,
    required this.icon,
  });

  bool get isOverLimit => usedMinutes > limitMinutes;

  double get progress {
    if (limitMinutes == 0) return 0;
    return (usedMinutes / limitMinutes).clamp(0.0, 1.0);
  }
}