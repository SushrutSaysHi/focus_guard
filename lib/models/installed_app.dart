class InstalledApp {
  final String name;
  final String packageName;

  bool selected;

  InstalledApp({
    required this.name,
    required this.packageName,
    this.selected = false,
  });

  factory InstalledApp.fromMap(Map<dynamic, dynamic> map) {
    return InstalledApp(
      name: map["name"],
      packageName: map["package"],
    );
  }
}