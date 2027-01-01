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

import android.content.Context
import android.os.SystemClock
import android.util.Base64
import java.security.MessageDigest
import java.security.SecureRandom
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec

/**
 * Stores the parent password as a salted PBKDF2-SHA256 hash in app-private preferences.
 * There is no default password: until the parent sets one, nothing is locked.
 */
class ParentLockStore(context: Context) {
    private val prefs = context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    companion object {
        private const val PREFS = "parent_lock"
        private const val KEY_SALT = "salt"
        private const val KEY_HASH = "hash"
        private const val KEY_ITERATIONS = "iterations"
        private const val KEY_LOCKED = "locked_packages"
        private const val KEY_UNLOCK_SECONDS = "unlock_seconds"
        private const val ITERATIONS = 120_000
        private const val KEY_BITS = 256

        val DEFAULT_LOCKED_PACKAGES: Set<String> = linkedSetOf(
            "com.android.vending",
            "com.android.settings",
            "com.miui.securitycenter",
            "com.xiaomi.misettings",
        )

        /** Pure helper so the grace window can be unit tested. */
        fun graceValid(unlockedPackage: String?, unlockedAt: Long, candidate: String?, now: Long, windowMs: Long): Boolean {
            if (unlockedPackage == null || candidate == null) return false
            if (unlockedPackage != candidate) return false
            return now >= unlockedAt && now - unlockedAt < windowMs
        }

        const val DEFAULT_UNLOCK_SECONDS = 300
        const val MAX_UNLOCK_SECONDS = 86400

        fun validUnlockSeconds(value: Long): Boolean = value in 0L..MAX_UNLOCK_SECONDS.toLong()

        fun remainingMs(unlockedAt: Long, now: Long, seconds: Int): Long {
            if (seconds <= 0 || now < unlockedAt) return 0L
            return (seconds * 1000L - (now - unlockedAt)).coerceAtLeast(0L)
        }
    }

    fun hasPassword(): Boolean = prefs.contains(KEY_HASH) && prefs.contains(KEY_SALT)

    fun setPassword(password: String) {
        val salt = ByteArray(16).also { SecureRandom().nextBytes(it) }
        val hash = derive(password, salt, ITERATIONS)
        prefs.edit()
            .putString(KEY_SALT, Base64.encodeToString(salt, Base64.NO_WRAP))
            .putString(KEY_HASH, Base64.encodeToString(hash, Base64.NO_WRAP))
            .putInt(KEY_ITERATIONS, ITERATIONS)
            .apply()
    }

    fun verify(password: String?): Boolean {
        if (password == null || !hasPassword()) return false
        val salt = Base64.decode(prefs.getString(KEY_SALT, ""), Base64.NO_WRAP)
        val expected = Base64.decode(prefs.getString(KEY_HASH, ""), Base64.NO_WRAP)
        val iterations = prefs.getInt(KEY_ITERATIONS, ITERATIONS)
        val actual = derive(password, salt, iterations)
        return MessageDigest.isEqual(expected, actual)
    }

    fun unlockSeconds(): Int {
        val value = prefs.getInt(KEY_UNLOCK_SECONDS, DEFAULT_UNLOCK_SECONDS)
        return if (validUnlockSeconds(value.toLong())) value else DEFAULT_UNLOCK_SECONDS
    }

    fun setUnlockSeconds(seconds: Int): Boolean {
        if (!validUnlockSeconds(seconds.toLong())) return false
        if (seconds != unlockSeconds()) {
            prefs.edit().putInt(KEY_UNLOCK_SECONDS, seconds).apply()
            LockGrace.clearAll()
        }
        return true
    }

    fun lockedPackages(): Set<String> {
        val stored = prefs.getStringSet(KEY_LOCKED, null) ?: return DEFAULT_LOCKED_PACKAGES
        return stored.toSet()
    }

    fun setLockedPackages(packages: Set<String>) {
        prefs.edit().putStringSet(KEY_LOCKED, HashSet(packages)).apply()
    }

    fun isLocked(packageName: String?): Boolean {
        if (packageName == null || !hasPassword()) return false
        return lockedPackages().contains(packageName)
    }

    private fun derive(password: String, salt: ByteArray, iterations: Int): ByteArray {
        val spec = PBEKeySpec(password.toCharArray(), salt, iterations, KEY_BITS)
        return try {
            SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).encoded
        } finally {
            spec.clearPassword()
        }
    }
}

/** In-memory grace windows shared by the lock screen and the accessibility service. */
object LockGrace {
    private class Grant(val at: Long, val seconds: Int)
    private val grants = mutableMapOf<String, Grant>()
    var onChanged: (() -> Unit)? = null

    @Synchronized
    fun grant(packageName: String, seconds: Int) {
        grants[packageName] = Grant(SystemClock.elapsedRealtime(), seconds)
        onChanged?.invoke()
    }

    @Synchronized
    fun clearAll() {
        grants.clear()
        onChanged?.invoke()
    }

    @Synchronized
    fun clear(packageName: String?) {
        if (packageName != null && grants.remove(packageName) != null) onChanged?.invoke()
    }

    @Synchronized
    fun allows(packageName: String?): Boolean {
        if (packageName == null) return false
        val grant = grants[packageName] ?: return false
        // Zero allows only the visit that was just authenticated.
        if (grant.seconds == 0) return true
        return ParentLockStore.graceValid(packageName, grant.at, packageName,
            SystemClock.elapsedRealtime(), grant.seconds * 1000L)
    }

    /** Launching from the launcher always asks when the configured time is zero. */
    @Synchronized
    fun allowsLaunch(packageName: String?, configuredSeconds: Int): Boolean {
        if (configuredSeconds == 0) return false
        return allows(packageName)
    }

    @Synchronized
    fun remaining(packageName: String?): Long? {
        val grant = grants[packageName] ?: return null
        if (grant.seconds == 0) return null
        return ParentLockStore.remainingMs(grant.at, SystemClock.elapsedRealtime(), grant.seconds)
    }

    /** Ending a visit only affects zero-time unlocks; timed unlocks expire by time. */
    @Synchronized
    fun leaveTo(packageName: String?) {
        grants.entries.removeAll { it.value.seconds == 0 && it.key != packageName }
    }
}
