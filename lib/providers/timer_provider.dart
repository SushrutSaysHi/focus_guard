import 'dart:async';

import 'package:flutter/material.dart';

import '../services/blocking_service.dart';

class TimerProvider extends ChangeNotifier {
  Timer? _timer;

  int remainingSeconds = 25 * 60;

  bool running = false;

  bool paused = false;

  void start() async {
    if (running) return;

    await BlockingService.startBlocking();

    running = true;
    paused = false;

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) async {
        if (remainingSeconds > 0) {
          remainingSeconds--;
          notifyListeners();
        } else {
          timer.cancel();

          running = false;

          await BlockingService.stopBlocking();

          notifyListeners();
        }
      },
    );

    notifyListeners();
  }

  void pause() {
    _timer?.cancel();

    paused = true;

    running = false;

    notifyListeners();
  }

  void resume() {
    start();
  }

  void stop() async {
    _timer?.cancel();

    remainingSeconds = 25 * 60;

    running = false;

    paused = false;

    await BlockingService.stopBlocking();

    notifyListeners();
  }

  String get formattedTime {
    final minutes =
        (remainingSeconds ~/ 60).toString().padLeft(2, '0');

    final seconds =
        (remainingSeconds % 60).toString().padLeft(2, '0');

    return "$minutes:$seconds";
  }
}