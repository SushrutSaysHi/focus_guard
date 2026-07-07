class AppInfo {
  final String appName;
  final String packageName;
  final bool selected;

  const AppInfo({
    required this.appName,
    required this.packageName,
    this.selected = false,
  });

  AppInfo copyWith({
    bool? selected,
  }) {
    return AppInfo(
      appName: appName,
      packageName: packageName,
      selected: selected ?? this.selected,
    );
  }
}