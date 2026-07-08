class AppLimit {
  final String packageName;
  final String appName;
  int limitMinutes;

  AppLimit({
    required this.packageName,
    required this.appName,
    required this.limitMinutes,
  });

  Map<String, dynamic> toMap() {
    return {
      "package": packageName,
      "name": appName,
      "limit": limitMinutes,
    };
  }

  factory AppLimit.fromMap(Map<String, dynamic> map) {
    return AppLimit(
      packageName: map["package"],
      appName: map["name"],
      limitMinutes: map["limit"],
    );
  }
}