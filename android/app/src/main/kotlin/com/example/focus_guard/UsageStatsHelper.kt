package com.example.focus_guard

import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.pm.PackageManager
import java.util.concurrent.TimeUnit

class UsageStatsHelper(private val context: Context) {

    fun getAppUsage(): List<Map<String, Any>> {

        val usageStatsManager =
            context.getSystemService(Context.USAGE_STATS_SERVICE)
                    as UsageStatsManager

        val packageManager = context.packageManager

        val end = System.currentTimeMillis()

        val start = end - TimeUnit.DAYS.toMillis(1)

        val stats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            start,
            end
        )

        val apps = mutableListOf<Map<String, Any>>()

        for (stat in stats) {

            if (stat.totalTimeInForeground <= 0)
                continue

            try {

                val appInfo =
                    packageManager.getApplicationInfo(
                        stat.packageName,
                        0
                    )

                if (packageManager.getLaunchIntentForPackage(stat.packageName) == null)
                    continue

                val minutes =
                    (stat.totalTimeInForeground / 1000 / 60).toInt()

                apps.add(
                    mapOf(
                        "package" to stat.packageName,
                        "name" to packageManager.getApplicationLabel(appInfo).toString(),
                        "minutes" to minutes
                    )
                )

            } catch (_: Exception) {
            }
        }

        return apps.sortedByDescending {
            it["minutes"] as Int
        }
    }
}