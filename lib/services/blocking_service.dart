import 'package:flutter/services.dart';

class BlockingService {
  static const MethodChannel _channel =
      MethodChannel("focus_guard/usage");

  static Future<void> startBlocking() async {
    await _channel.invokeMethod("startBlocking");
  }

  static Future<void> stopBlocking() async {
    await _channel.invokeMethod("stopBlocking");
  }
}