import 'package:flutter/material.dart';

import '../models/app_limit.dart';
import '../models/installed_app.dart';
import '../services/app_service.dart';
import '../services/limit_service.dart';

class AppLimitPage extends StatefulWidget {
  const AppLimitPage({super.key});

  @override
  State<AppLimitPage> createState() => _AppLimitPageState();
}

class _AppLimitPageState extends State<AppLimitPage> {

  List<InstalledApp> apps = [];

  List<AppLimit> limits = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {

    apps = await AppService.getInstalledApps();

    limits = await LimitService.loadLimits();

    setState(() {
      loading = false;
    });
  }

  Future<void> editLimit(InstalledApp app) async {

    final existing = limits.where(
      (e) => e.packageName == app.packageName,
    );

    int current =
        existing.isEmpty
            ? 30
            : existing.first.limitMinutes;

    final controller =
        TextEditingController(text: current.toString());

    final result = await showDialog<int>(
      context: context,
      builder: (_) {

        return AlertDialog(
          title: Text(app.name),

          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Daily limit (minutes)",
            ),
          ),

          actions: [

            TextButton(
              onPressed: () =>
                  Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  int.tryParse(controller.text),
                );
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );

    if (result == null) return;

    limits.removeWhere(
      (e) => e.packageName == app.packageName,
    );

    limits.add(
      AppLimit(
        packageName: app.packageName,
        appName: app.name,
        limitMinutes: result,
      ),
    );

    await LimitService.saveLimits(limits);

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(

      appBar: AppBar(
        title: const Text("Daily App Limits"),
      ),

      body: ListView.builder(

        itemCount: apps.length,

        itemBuilder: (_, index) {

          final app = apps[index];

          final limit = limits.where(
            (e) => e.packageName == app.packageName,
          );

          return ListTile(

            title: Text(app.name),

            subtitle: Text(
              limit.isEmpty
                  ? "No limit"
                  : "${limit.first.limitMinutes} min/day",
            ),

            trailing: const Icon(Icons.edit),

            onTap: () {
              editLimit(app);
            },
          );
        },
      ),
    );
  }
}