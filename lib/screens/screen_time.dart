import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/app_provider.dart';
import '../widgets/app_usage_card.dart';

class ScreenTimePage extends StatelessWidget {
  const ScreenTimePage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Screen Time",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Refreshing usage data..."),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            //---------------------------------------------------
            // TODAY'S USAGE CARD
            //---------------------------------------------------

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [

                    const Text(
                      "Today's Screen Time",
                      style: TextStyle(
                        fontSize: 18,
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

                    const SizedBox(height: 12),

                    Text(
                      "${(app.progress * 100).toStringAsFixed(0)}% of Daily Goal",
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            //---------------------------------------------------
            // QUICK STATS
            //---------------------------------------------------

            Row(
              children: [

                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [

                          const Icon(
                            Icons.apps,
                            color: Colors.indigo,
                            size: 35,
                          ),

                          const SizedBox(height: 10),

                          Text(
                            app.appUsage.length.toString(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text("Tracked Apps"),
                        ],
                      ),
                    ),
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
                            Icons.warning,
                            color: Colors.red,
                            size: 35,
                          ),

                          const SizedBox(height: 10),

                          Text(
                            app.appsOverLimit.toString(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text("Over Limit"),
                        ],
                      ),
                    ),
                  ),
                ),

              ],
            ),

            const SizedBox(height: 20),

            //---------------------------------------------------
            // DAILY GOAL
            //---------------------------------------------------

            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      "Daily Goal",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "${app.dailyGoalMinutes} minutes",
                      style: const TextStyle(
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 15),

                    LinearProgressIndicator(
                      value: app.progress.clamp(0.0, 1.0),
                      minHeight: 10,
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "${app.totalUsage} / ${app.dailyGoalMinutes} minutes used",
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
  "Weekly Usage",
  style: TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 15),

Card(
  elevation: 2,
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const days = [
                    'M',
                    'T',
                    'W',
                    'T',
                    'F',
                    'S',
                    'S'
                  ];

                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      days[value.toInt()],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            _bar(0, 60),
            _bar(1, 85),
            _bar(2, 45),
            _bar(3, 95),
            _bar(4, 72),
            _bar(5, 118),
            _bar(6, 90),
          ],
        ),
      ),
    ),
  ),
),

const SizedBox(height: 30),

const Text(
  "Most Used Apps",
  style: TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 15),

...app.appUsage.map(
  (usage) => AppUsageCard(app: usage),
),

const SizedBox(height: 20),

Card(
  color: Colors.indigo.shade50,
  child: const Padding(
    padding: EdgeInsets.all(18),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.lightbulb,
          color: Colors.indigo,
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            "Instagram has exceeded today's limit. Consider completing a 25-minute focus session before unlocking more social media time.",
            style: TextStyle(fontSize: 15),
          ),
        ),
      ],
    ),
  ),
),

const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
BarChartGroupData _bar(int x, double y) {
  return BarChartGroupData(
    x: x,
    barRods: [
      BarChartRodData(
        toY: y,
        width: 18,
        borderRadius: BorderRadius.circular(8),
      ),
    ],
  );
}
class WeeklyUsageChart extends StatelessWidget {
  const WeeklyUsageChart({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            leftTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const days = [
                    'M',
                    'T',
                    'W',
                    'T',
                    'F',
                    'S',
                    'S'
                  ];

                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(days[value.toInt()]),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            _bar(0, 60),
            _bar(1, 85),
            _bar(2, 40),
            _bar(3, 95),
            _bar(4, 70),
            _bar(5, 120),
            _bar(6, 90),
          ],
        ),
      ),
    );
  }

  static BarChartGroupData _bar(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          width: 18,
          borderRadius: BorderRadius.circular(8),
        )
      ],
    );
  }
}