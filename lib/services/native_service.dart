import 'package:flutter/services.dart';

class NativeService {
  static const MethodChannel _channel =
      MethodChannel('focus_guard/usage');

  static Future<int> getTodayUsage() async {
    final minutes = await _channel.invokeMethod<int>('getTodayUsage');
    return minutes ?? 0;
  }
}