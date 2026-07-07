package com.example.focus_guard

import android.accessibilityservice.AccessibilityService
import android.content.Intent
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

val enabled =
    prefs.getBoolean("blocking_enabled", false)

android.util.Log.d("FocusGuard", "Enabled = $enabled")
android.util.Log.d("FocusGuard", "Blocked = $blockedApps")
android.util.Log.d("FocusGuard", "Current = $currentPackage")

if (enabled && blockedApps.contains(currentPackage)) {

    val intent = Intent(this, BlockScreenActivity::class.java)
    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    startActivity(intent)
}
    }

    override fun onInterrupt() {
    }
}