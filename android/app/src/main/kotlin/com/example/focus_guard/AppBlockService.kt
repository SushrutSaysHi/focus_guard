package com.example.focus_guard

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.util.Log
import android.view.accessibility.AccessibilityEvent

class AppBlockService : AccessibilityService() {

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {

        if (event?.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            return
        }

        val currentPackage = event.packageName?.toString() ?: return

        val prefs = getSharedPreferences("focus_guard", MODE_PRIVATE)

        val blockedApps =
            prefs.getStringSet("blocked_apps", emptySet()) ?: emptySet()

        val exceededApps =
            prefs.getStringSet("exceeded_apps", emptySet()) ?: emptySet()

        val enabled =
            prefs.getBoolean("blocking_enabled", false)

        val shouldBlockPomodoro =
            enabled && blockedApps.contains(currentPackage)

        val shouldBlockLimit =
            exceededApps.contains(currentPackage)

        Log.d("FocusGuard", "Current = $currentPackage")
        Log.d("FocusGuard", "Pomodoro Enabled = $enabled")
        Log.d("FocusGuard", "Blocked Apps = $blockedApps")
        Log.d("FocusGuard", "Exceeded Apps = $exceededApps")
        Log.d("FocusGuard", "Pomodoro Block = $shouldBlockPomodoro")
        Log.d("FocusGuard", "Limit Block = $shouldBlockLimit")

        if (shouldBlockPomodoro || shouldBlockLimit) {

            val intent = Intent(this, BlockScreenActivity::class.java)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

            startActivity(intent)
        }
    }

    override fun onInterrupt() {}
}