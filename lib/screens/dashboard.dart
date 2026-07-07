import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'quiz_screen.dart';
import '../providers/app_provider.dart';
import '../widgets/stat_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      
      appBar: AppBar(
        title: const Text("Focus Guard"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: ListView(
            children: [
              const Text(
                "Good Morning 👋",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                "Stay focused and achieve your goals today.",
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 25),

              /// Screen Time Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        "Today's Screen Time",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        "${app.totalUsage} min",
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),

                      const SizedBox(height: 20),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: app.progress.clamp(0.0, 1.0),
                          minHeight: 12,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "${(app.progress * 100).toStringAsFixed(0)}% of ${app.dailyGoalMinutes} min goal",
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  StatCard(
                    title: "Points",
                    value: app.points.toString(),
                    icon: Icons.star,
                    color: Colors.orange,
                  ),

                  const SizedBox(width: 15),

                  StatCard(
                    title: "Streak",
                    value: "${app.streak} Days",
                    icon: Icons.local_fire_department,
                    color: Colors.red,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: "Pomodoros",
                      value: app.completedPomodoros.toString(),
                      icon: Icons.timer,
                      color: Colors.green,
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.flag,
                              size: 40,
                              color: Colors.indigo,
                            ),

                            const SizedBox(height: 10),

                            Text(
                              "${app.dailyGoalMinutes} min",
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 5),

                            const Text("Daily Goal"),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              ElevatedButton.icon(
                onPressed: () {
                  // We'll connect this to the Pomodoro page later.
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text(
                  "Start Focus Session",
                  style: TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 60),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                "Today's Most Used Apps",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: Column(
                  children: const [
                    ListTile(
                      leading: CircleAvatar(
                        child: Icon(Icons.camera_alt),
                      ),
                      title: Text("Instagram"),
                      trailing: Text("46 min"),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: CircleAvatar(
                        child: Icon(Icons.play_arrow),
                      ),
                      title: Text("YouTube"),
                      trailing: Text("38 min"),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: CircleAvatar(
                        child: Icon(Icons.facebook),
                      ),
                      title: Text("Facebook"),
                      trailing: Text("12 min"),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Card(
                color: Colors.indigo.shade50,
                child: const Padding(
                  padding: EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lightbulb,
                        color: Colors.indigo,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Tip: Try completing four Pomodoro sessions today to earn extra rewards!",
                          style: TextStyle(fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 20),

SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    icon: const Icon(Icons.quiz),
    label: const Text("Take Focus Quiz"),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const QuizScreen(),
        ),
      );
    },
  ),
),
            ],
          ),
        ),
      ),
    );
  }
}