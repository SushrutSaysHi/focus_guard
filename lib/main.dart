import 'package:flutter/material.dart';
import 'screens/dashboard.dart';
import 'screens/pomodoro.dart';
import 'screens/rewards.dart';
import 'screens/screen_time.dart';
import 'screens/settings.dart';
import 'theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'providers/timer_provider.dart';

void main() {
  runApp(const SocialFocusApp());
}

class SocialFocusApp extends StatelessWidget {
  const SocialFocusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppProvider(),
        ),

        ChangeNotifierProvider(
          create: (_) => TimerProvider(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  int currentIndex = 0;

  final pages = const [
    DashboardPage(),
    ScreenTimePage(),
    PomodoroPage(),
    RewardsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home),
              label: "Home"),
          NavigationDestination(
              icon: Icon(Icons.bar_chart),
              label: "Usage"),
          NavigationDestination(
              icon: Icon(Icons.timer),
              label: "Focus"),
          NavigationDestination(
              icon: Icon(Icons.emoji_events),
              label: "Rewards"),
          NavigationDestination(
              icon: Icon(Icons.settings),
              label: "Settings"),
        ],
      ),
    );
  }
}