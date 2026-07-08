import '../services/app_service.dart';
import '../services/limit_service.dart';

class BlockManager {
  static Future<void> updateBlockedApps() async {
    final usage = await AppService.getAppUsage();
    final limits = await LimitService.loadLimits();

    final blocked = <String>[];

    for (final app in usage) {
      final matching = limits.where(
        (e) => e.packageName == app.packageName,
      );

      if (matching.isEmpty) continue;

      final limit = matching.first;

      if (app.minutes >= limit.limitMinutes) {
        blocked.add(app.packageName);
      }
    }

    await AppService.saveBlockedApps(blocked);
  }
}