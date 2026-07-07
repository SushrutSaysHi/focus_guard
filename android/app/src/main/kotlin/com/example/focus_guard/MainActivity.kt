package com.example.focus_guard
import android.util.Log
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

import android.app.usage.UsageStatsManager
import android.app.usage.UsageStats
import android.content.Context
import java.util.Calendar

class MainActivity : FlutterActivity() {

    private val CHANNEL = "focus_guard/usage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "getInstalledApps" -> {

                    val pm = packageManager
                    val installedApps = mutableListOf<Map<String, String>>()

                    val packages = pm.getInstalledApplications(0)

                    for (app in packages) {

                        if (pm.getLaunchIntentForPackage(app.packageName) == null)
                            continue

                        installedApps.add(
                            mapOf(
                                "name" to pm.getApplicationLabel(app).toString(),
                                "package" to app.packageName
                            )
                        )
                    }

                    installedApps.sortBy { it["name"] }

                    result.success(installedApps)
                }

                "saveBlockedApps" -> {

                    val packages = call.arguments as List<*>

                    val prefs =
                        getSharedPreferences("focus_guard", MODE_PRIVATE)

                    prefs.edit()
                        .putStringSet(
                            "blocked_apps",
                            packages.filterIsInstance<String>().toSet()
                        )
                        .commit()

                    result.success(true)
                }

                "getBlockedApps" -> {

                    val prefs =
                        getSharedPreferences("focus_guard", MODE_PRIVATE)

                    result.success(
                        prefs.getStringSet(
                            "blocked_apps",
                            emptySet()
                        )!!.toList()
                    )
                }

                "startBlocking" -> {

    Log.d("FocusGuard", "Blocking Enabled")

    getSharedPreferences("focus_guard", MODE_PRIVATE)
        .edit()
        .putBoolean("blocking_enabled", true)
        .commit()

    result.success(true)
}

                "stopBlocking" -> {
                    Log.d("FocusGuard", "Blocking Disabled")
                    getSharedPreferences(
                        "focus_guard",
                        MODE_PRIVATE
                    ).edit()
                        .putBoolean("blocking_enabled", false)
                        .commit()

                    result.success(true)
                }
                "getUsageToday" -> {

    val usageStatsManager =
        getSystemService(Context.USAGE_STATS_SERVICE)
                as UsageStatsManager

    val calendar = Calendar.getInstance()

    val endTime = calendar.timeInMillis

    calendar.set(Calendar.HOUR_OF_DAY, 0)
    calendar.set(Calendar.MINUTE, 0)
    calendar.set(Calendar.SECOND, 0)
    calendar.set(Calendar.MILLISECOND, 0)

    val startTime = calendar.timeInMillis

    val stats = usageStatsManager.queryUsageStats(
        UsageStatsManager.INTERVAL_DAILY,
        startTime,
        endTime
    )

    val pm = packageManager

    val apps = mutableListOf<Map<String, Any>>()

    for (usage in stats) {

        if (usage.totalTimeInForeground <= 0)
            continue

        try {

            val applicationInfo =
                pm.getApplicationInfo(usage.packageName, 0)

            if (pm.getLaunchIntentForPackage(usage.packageName) == null)
                continue

            val appName =
                pm.getApplicationLabel(applicationInfo).toString()

            apps.add(
                mapOf(
                    "name" to appName,
                    "package" to usage.packageName,
                    "minutes" to (usage.totalTimeInForeground / 60000).toInt()
                )
            )

        } catch (_: Exception) {
        }
    }

    apps.sortByDescending { it["minutes"] as Int }

    result.success(apps)
}
                else -> result.notImplemented()
            }
        }
    }
}