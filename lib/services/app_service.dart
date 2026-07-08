import 'package:flutter/services.dart';
import '../models/usage_app.dart';
import '../models/installed_app.dart';
import '../models/usage_app.dart';


class AppService {
  static const MethodChannel _channel =
      MethodChannel("focus_guard/usage");

  static Future<List<InstalledApp>> getInstalledApps() async {
    final result =
        await _channel.invokeMethod("getInstalledApps");

    return (result as List)
        .map((e) => InstalledApp.fromMap(e))
        .toList();
  }

  static Future<List<UsageApp>> getAppUsage() async {
  final result = await _channel.invokeMethod("getAppUsage");

  return (result as List)
      .map((e) => UsageApp.fromMap(e))
      .toList();
}

  static Future<List<UsageApp>> getUsageToday() async {

  final result =
      await _channel.invokeMethod("getUsageToday");

  return (result as List)
      .map((e) => UsageApp.fromMap(e))
      .toList();
}

  static Future<void> saveExceededApps(
    List<String> packages,
) async {

  await _channel.invokeMethod(
    "saveExceededApps",
    packages,
  );
}

  static Future<void> saveBlockedApps(
    List<String> packages,
  ) async {
    await _channel.invokeMethod(
      "saveBlockedApps",
      packages,
    );
  }

  static Future<List<String>> getBlockedApps() async {
    final result =
        await _channel.invokeMethod("getBlockedApps");

    return List<String>.from(result);
  }

  static Future<void> startBlocking() async {
    await _channel.invokeMethod("startBlocking");
  }

  static Future<void> stopBlocking() async {
    await _channel.invokeMethod("stopBlocking");
  }
}