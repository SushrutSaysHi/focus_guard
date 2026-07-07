import 'package:flutter/material.dart';
import '../models/usage_app.dart';

class AppUsageCard extends StatelessWidget {
  final UsageApp app;

  const AppUsageCard({
    super.key,
    required this.app,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            app.appName.substring(0, 1),
          ),
        ),
        title: Text(app.appName),
        subtitle: Text(app.packageName),
        trailing: Text("${app.minutes} min"),
      ),
    );
  }
}