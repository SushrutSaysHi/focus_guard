import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';

class PomodoroPage extends StatelessWidget {
  const PomodoroPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pomodoro Timer"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.timer,
              size: 90,
              color: Colors.red,
            ),

            const SizedBox(height: 20),

            Text(
              app.formattedTime,
              style: const TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            LinearProgressIndicator(
              value: 1 - (app.remainingSeconds / AppProvider.pomodoroDuration),
              minHeight: 10,
            ),

            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  
                  onPressed: app.startPomodoro,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text("Start"),
                ),

                ElevatedButton.icon(
                  onPressed: app.pausePomodoro,
                  icon: const Icon(Icons.pause),
                  label: const Text("Pause"),
                ),

                ElevatedButton.icon(
                  onPressed: app.resetPomodoro,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Reset"),
                ),
              ],
            ),

            const SizedBox(height: 50),

            Card(
              child: ListTile(
                leading: const Icon(Icons.star, color: Colors.orange),
                title: const Text("Points"),
                trailing: Text(app.points.toString()),
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.local_fire_department,
                    color: Colors.red),
                title: const Text("Completed Sessions"),
                trailing: Text(app.completedPomodoros.toString()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}