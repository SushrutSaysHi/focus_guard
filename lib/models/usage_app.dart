class UsageApp {
  final String appName;
  final String packageName;
  final int minutes;

  UsageApp({
    required this.appName,
    required this.packageName,
    required this.minutes,
  });

  factory UsageApp.fromMap(Map<dynamic, dynamic> map) {
    return UsageApp(
      appName: map["name"],
      packageName: map["package"],
      minutes: map["minutes"],
    );
  }

  bool get isOverLimit => minutes >= 60;
}