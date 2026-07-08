package com.example.focus_guard

import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.pm.PackageManager
import android.util.Log
import java.util.Calendar

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "focus_guard/usage"
    private lateinit var usageHelper: UsageStatsHelper

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        usageHelper = UsageStatsHelper(this)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                // ============================
                // INSTALLED APPS
                // ============================

                "getInstalledApps" -> {

                    val pm = packageManager
                    val installedApps =
                        mutableListOf<Map<String, String>>()

                    val packages =
                        pm.getInstalledApplications(0)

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

                // ============================
                // TODAY'S SCREEN TIME
                // ============================

                "getAppUsage" -> {

    result.success(
        usageHelper.getAppUsage()
    )
}

                "saveExceededApps" -> {

    val packages = call.arguments as List<*>

    getSharedPreferences(
        "focus_guard",
        MODE_PRIVATE
    )
        .edit()
        .putStringSet(
            "exceeded_apps",
            packages.filterIsInstance<String>().toSet()
        )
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

                    val stats =
                        usageStatsManager.queryUsageStats(
                            UsageStatsManager.INTERVAL_DAILY,
                            startTime,
                            endTime
                        )

                    val pm = packageManager

                    val apps =
                        mutableListOf<Map<String, Any>>()

                    for (usage in stats) {

                        if (usage.totalTimeInForeground <= 0)
                            continue

                        try {

                            val applicationInfo =
                                pm.getApplicationInfo(
                                    usage.packageName,
                                    0
                                )

                            if (pm.getLaunchIntentForPackage(usage.packageName) == null)
                                continue

                            val appName =
                                pm.getApplicationLabel(applicationInfo)
                                    .toString()

                            apps.add(
                                mapOf(
                                    "name" to appName,
                                    "package" to usage.packageName,
                                    "minutes" to
                                            (usage.totalTimeInForeground / 60000).toInt()
                                )
                            )

                        } catch (_: Exception) {
                        }
                    }

                    apps.sortByDescending {
                        it["minutes"] as Int
                    }

                    result.success(apps)
                }

                // ============================
                // SAVE BLOCKED APPS
                // ============================

                "saveBlockedApps" -> {

                    val packages =
                        call.arguments as List<*>

                    val prefs =
                        getSharedPreferences(
                            "focus_guard",
                            MODE_PRIVATE
                        )

                    prefs.edit()
                        .putStringSet(
                            "blocked_apps",
                            packages.filterIsInstance<String>().toSet()
                        )
                        .commit()

                    result.success(true)
                }

                // ============================
                // GET BLOCKED APPS
                // ============================

                "getBlockedApps" -> {

                    val prefs =
                        getSharedPreferences(
                            "focus_guard",
                            MODE_PRIVATE
                        )

                    result.success(
                        prefs.getStringSet(
                            "blocked_apps",
                            emptySet()
                        )!!.toList()
                    )
                }

                // ============================
                // START BLOCKING
                // ============================

                "startBlocking" -> {

                    Log.d("FocusGuard", "Blocking Enabled")

                    getSharedPreferences(
                        "focus_guard",
                        MODE_PRIVATE
                    )
                        .edit()
                        .putBoolean(
                            "blocking_enabled",
                            true
                        )
                        .commit()

                    result.success(true)
                }

                // ============================
                // STOP BLOCKING
                // ============================

                "stopBlocking" -> {

                    Log.d("FocusGuard", "Blocking Disabled")

                    getSharedPreferences(
                        "focus_guard",
                        MODE_PRIVATE
                    )
                        .edit()
                        .putBoolean(
                            "blocking_enabled",
                            false
                        )
                        .commit()

                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }
    }
}