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

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.text.InputType
import android.view.Gravity
import android.view.ViewGroup
import android.view.WindowManager
import android.view.inputmethod.EditorInfo
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView

/** Full-screen password prompt shown on top of a locked app. */
class LockActivity : Activity() {
    companion object {
        const val EXTRA_PACKAGE = "locked_package"
        const val EXTRA_LAUNCH_AFTER_UNLOCK = "launch_after_unlock"
        const val EXTRA_SYSTEM_SETTINGS = "system_settings"
    }

    private lateinit var store: ParentLockStore
    private var lockedPackage: String? = null
    private var leaving = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        store = ParentLockStore(this)
        lockedPackage = intent.getStringExtra(EXTRA_PACKAGE)
        window.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_VISIBLE)
        buildUi()
    }

    override fun onNewIntent(intent: Intent?) {
        super.onNewIntent(intent)
        intent?.getStringExtra(EXTRA_PACKAGE)?.let { lockedPackage = it }
    }

    private fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()

    private fun buildUi() {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#F2011526"))
            setPadding(dp(32), dp(32), dp(32), dp(32))
        }
        val title = TextView(this).apply {
            text = LauncherLanguage.getString(this@LockActivity, R.string.lock_title)
            textSize = 26f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
        }
        val subtitle = TextView(this).apply {
            text = LauncherLanguage.getString(this@LockActivity, R.string.lock_subtitle)
            textSize = 16f
            setTextColor(Color.parseColor("#CCFFFFFF"))
            gravity = Gravity.CENTER
            setPadding(0, dp(12), 0, dp(20))
        }
        val input = EditText(this).apply {
            hint = LauncherLanguage.getString(this@LockActivity, R.string.lock_password)
            setHintTextColor(Color.parseColor("#88FFFFFF"))
            setTextColor(Color.WHITE)
            textSize = 20f
            inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD
            imeOptions = EditorInfo.IME_ACTION_DONE
            gravity = Gravity.CENTER
        }
        val error = TextView(this).apply {
            setTextColor(Color.parseColor("#FFFF8A80"))
            textSize = 15f
            gravity = Gravity.CENTER
            setPadding(0, dp(8), 0, dp(8))
        }
        val unlock = Button(this).apply { text = LauncherLanguage.getString(this@LockActivity, R.string.lock_unlock) }
        val home = Button(this).apply { text = LauncherLanguage.getString(this@LockActivity, R.string.lock_home) }

        val tryUnlock = {
            if (store.verify(input.text?.toString())) {
                lockedPackage?.let { LockGrace.grant(it, store.unlockSeconds()) }
                leaving = true
                if (intent.getBooleanExtra(EXTRA_LAUNCH_AFTER_UNLOCK, false)) {
                    launchUnlocked()
                }
                finish()
            } else {
                error.text = LauncherLanguage.getString(this@LockActivity, R.string.lock_wrong_password)
                input.text?.clear()
            }
        }
        unlock.setOnClickListener { tryUnlock() }
        input.setOnEditorActionListener { _, actionId, _ ->
            if (actionId == EditorInfo.IME_ACTION_DONE) {
                tryUnlock()
                true
            } else false
        }
        home.setOnClickListener { goHome() }

        val match = ViewGroup.LayoutParams.MATCH_PARENT
        root.addView(title, LinearLayout.LayoutParams(match, ViewGroup.LayoutParams.WRAP_CONTENT))
        root.addView(subtitle, LinearLayout.LayoutParams(match, ViewGroup.LayoutParams.WRAP_CONTENT))
        root.addView(input, LinearLayout.LayoutParams(match, ViewGroup.LayoutParams.WRAP_CONTENT))
        root.addView(error, LinearLayout.LayoutParams(match, ViewGroup.LayoutParams.WRAP_CONTENT))
        root.addView(unlock, LinearLayout.LayoutParams(match, ViewGroup.LayoutParams.WRAP_CONTENT))
        root.addView(home, LinearLayout.LayoutParams(match, ViewGroup.LayoutParams.WRAP_CONTENT).apply { topMargin = dp(8) })
        setContentView(root)
        input.requestFocus()
    }

    private fun launchUnlocked() {
        val pkg = lockedPackage ?: return
        try {
            val target = if (intent.getBooleanExtra(EXTRA_SYSTEM_SETTINGS, false)) {
                Intent(android.provider.Settings.ACTION_SETTINGS)
            } else {
                packageManager.getLaunchIntentForPackage(pkg) ?: return
            }
            startActivity(target.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        } catch (e: Exception) {
            // Ignore: the parent can open the app again from the launcher.
        }
    }

    private fun goHome() {
        leaving = true
        val pkg = lockedPackage
        if (!LockGrace.allows(pkg)) LockGrace.clear(pkg)
        val home = Intent(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_HOME)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(home)
        finish()
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        goHome()
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        // Home gesture / recents while the lock is showing: go back to the launcher home.
        if (!leaving) goHome()
    }
}
