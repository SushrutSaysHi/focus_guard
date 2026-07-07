import 'package:flutter/material.dart';

import '../models/installed_app.dart';
import '../services/app_service.dart';

class AppSelector extends StatefulWidget {
  const AppSelector({super.key});

  @override
  State<AppSelector> createState() => _AppSelectorState();
}

class _AppSelectorState extends State<AppSelector> {
  List<InstalledApp> apps = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadApps();
  }

  Future<void> loadApps() async {
    final installed = await AppService.getInstalledApps();

    setState(() {
      apps = installed;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Choose Apps"),
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView.builder(
              itemCount: apps.length,
              itemBuilder: (context, index) {
                final app = apps[index];

                return CheckboxListTile(
                  value: app.selected,
                  title: Text(app.name),
                  subtitle: Text(app.packageName),
                  onChanged: (value) {
                    setState(() {
                      app.selected = value ?? false;
                    });
                  },
                );
              },
            ),

      floatingActionButton: FloatingActionButton.extended(
  icon: const Icon(Icons.save),
  label: const Text("Save"),
  onPressed: () async {

    final selectedApps = apps
        .where((e) => e.selected)
        .map((e) => e.packageName)
        .toList();

    await AppService.saveBlockedApps(selectedApps);
await AppService.startBlocking();

if (context.mounted) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Blocked apps saved"),
    ),
  );
}

  },
),
    );
  }
}