package com.example.focus_guard

import android.app.usage.UsageStatsManager
import android.content.Context
import java.util.*

class UsageStatsHelper(private val context: Context) {

    fun getTodayUsage(): Long {

        val usageStatsManager =
            context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager

        val end = System.currentTimeMillis()

        val start = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY,0)
            set(Calendar.MINUTE,0)
            set(Calendar.SECOND,0)
        }.timeInMillis

        val stats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            start,
            end
        )

        var total = 0L

        for (app in stats) {
            total += app.totalTimeInForeground
        }

        return total / 60000
    }
}