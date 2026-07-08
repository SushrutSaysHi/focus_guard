import '../models/usage_limit.dart';
import '../services/app_service.dart';
import '../services/limit_service.dart';

class LimitManager {
  static Future<List<UsageLimit>> getUsageLimits() async {

    final usage = await AppService.getAppUsage();

    final limits = await LimitService.loadLimits();

    List<UsageLimit> result = [];

    for (final app in usage) {

      final limit = limits.where(
        (e) => e.packageName == app.packageName,
      );

      if (limit.isEmpty) continue;

      result.add(
        UsageLimit(
          packageName: app.packageName,
          appName: app.appName,
          usedMinutes: app.minutes,
          limitMinutes: limit.first.limitMinutes,
        ),
      );
    }

    return result;
  }
}