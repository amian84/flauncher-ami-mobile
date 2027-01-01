/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 */

package me.efesser.flauncher

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import java.util.Locale

/**
 * Watches which app comes to the foreground. When a locked app (Play Store, Settings, ...)
 * appears and the parent has not unlocked it recently, it puts [LockActivity] on top.
 */
class AppLockAccessibilityService : AccessibilityService() {
    private val handler = Handler(Looper.getMainLooper())
    private lateinit var store: ParentLockStore
    private var lastForeground: String? = null
    private var lastLockShownAt = 0L

    private val relockCheck = object : Runnable {
        override fun run() {
            val current = lastForeground ?: return
            if (store.isLocked(current) && !LockGrace.allows(current)) {
                showLock(current)
            } else if (LockGrace.currentPackage() != null) {
                handler.postDelayed(this, 15_000)
            }
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        store = ParentLockStore(this)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        if (!::store.isInitialized) store = ParentLockStore(this)
        val pkg = event.packageName?.toString() ?: return
        if (pkg == packageName) {
            // Our own windows: the lock screen itself, or the launcher (which ends the grace window).
            val cls = event.className?.toString() ?: ""
            if (!cls.endsWith("LockActivity") && cls.endsWith("MainActivity")) {
                lastForeground = pkg
                LockGrace.clear()
            }
            return
        }
        if (isTransient(pkg)) return

        lastForeground = pkg
        val unlocked = LockGrace.currentPackage()
        if (unlocked != null && unlocked != pkg) {
            // The unlocked app left the foreground.
            LockGrace.clear()
        }
        if (store.isLocked(pkg) && !LockGrace.allows(pkg)) {
            showLock(pkg)
        } else if (store.isLocked(pkg)) {
            handler.removeCallbacks(relockCheck)
            handler.postDelayed(relockCheck, 15_000)
        }
    }

    private fun showLock(pkg: String) {
        val now = SystemClock.elapsedRealtime()
        if (now - lastLockShownAt < 700) return
        lastLockShownAt = now
        Log.i("FLauncherAmi", "Locked app in foreground: $pkg")
        val intent = Intent(this, LockActivity::class.java)
            .putExtra(LockActivity.EXTRA_PACKAGE, pkg)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_EXCLUDE_FROM_RECENTS or Intent.FLAG_ACTIVITY_NO_ANIMATION)
        try {
            startActivity(intent)
        } catch (e: Exception) {
            Log.w("FLauncherAmi", "Could not show lock screen", e)
        }
    }

    private fun isTransient(pkg: String): Boolean {
        val lower = pkg.lowercase(Locale.US)
        return lower == "com.android.systemui"
                || lower.contains("inputmethod")
                || lower.contains("keyboard")
                || lower == "android"
    }

    override fun onInterrupt() {}

    override fun onDestroy() {
        handler.removeCallbacks(relockCheck)
        super.onDestroy()
    }
}
