class UsageLimit {
  final String packageName;
  final String appName;
  final int usedMinutes;
  final int limitMinutes;

  UsageLimit({
    required this.packageName,
    required this.appName,
    required this.usedMinutes,
    required this.limitMinutes,
  });

  bool get overLimit => usedMinutes >= limitMinutes;

  double get progress {
    if (limitMinutes == 0) return 0;
    return (usedMinutes / limitMinutes).clamp(0.0, 1.0);
  }
}