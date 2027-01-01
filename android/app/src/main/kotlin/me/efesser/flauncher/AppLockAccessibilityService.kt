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
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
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
    private var lockVisible = false
    private var receiverRegistered = false

    private val relockCheck = Runnable { checkForeground() }

    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            checkForeground()
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        store = ParentLockStore(this)
        LockGrace.onChanged = {
            handler.post {
                checkForeground()
            }
        }
        if (!receiverRegistered) {
            val filter = IntentFilter().apply {
                addAction(Intent.ACTION_SCREEN_ON)
                addAction(Intent.ACTION_USER_PRESENT)
            }
            registerReceiver(screenReceiver, filter)
            receiverRegistered = true
        }
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        if (!::store.isInitialized) store = ParentLockStore(this)
        val pkg = event.packageName?.toString() ?: return
        if (pkg == packageName) {
            val cls = event.className?.toString() ?: ""
            if (cls.endsWith("MainActivity")) {
                lastForeground = pkg
                lockVisible = false
                LockGrace.leaveTo(pkg)
                handler.removeCallbacks(relockCheck)
            }
            return
        }
        if (isTransient(pkg)) return

        val changed = lastForeground != pkg
        lastForeground = pkg
        if (changed) lockVisible = false
        LockGrace.leaveTo(pkg)
        checkForeground(afterChange = true)
    }

    private fun checkForeground(afterChange: Boolean = false) {
        if (!::store.isInitialized) return
        handler.removeCallbacks(relockCheck)
        val current = lastForeground ?: return
        if (!store.isLocked(current)) return
        if (LockGrace.allows(current)) {
            lockVisible = false
            val remaining = LockGrace.remaining(current)
            if (remaining != null) {
                handler.postDelayed(relockCheck, remaining.coerceAtLeast(1L))
            }
            return
        }
        if (!lockVisible || afterChange) {
            showLock(current)
        }
    }

    private fun showLock(pkg: String) {
        val now = SystemClock.elapsedRealtime()
        val sinceLast = now - lastLockShownAt
        if (lastLockShownAt != 0L && sinceLast < 700) {
            if (!lockVisible) handler.postDelayed(relockCheck, 700 - sinceLast)
            return
        }
        lastLockShownAt = now
        Log.i("FLauncherAmi", "Locked app in foreground: $pkg")
        val intent = Intent(this, LockActivity::class.java)
            .putExtra(LockActivity.EXTRA_PACKAGE, pkg)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_EXCLUDE_FROM_RECENTS or Intent.FLAG_ACTIVITY_NO_ANIMATION)
        try {
            startActivity(intent)
            lockVisible = true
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
        handler.removeCallbacksAndMessages(null)
        LockGrace.onChanged = null
        if (receiverRegistered) {
            unregisterReceiver(screenReceiver)
            receiverRegistered = false
        }
        super.onDestroy()
    }
}
