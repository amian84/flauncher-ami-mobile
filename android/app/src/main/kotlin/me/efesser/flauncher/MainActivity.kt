/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

package me.efesser.flauncher

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.Intent.*
import android.content.pm.*
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.os.UserHandle
import android.provider.Settings
import android.util.Log
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.EventSink
import io.flutter.plugin.common.EventChannel.StreamHandler
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.Serializable

private const val LOG_TAG = "FLauncherAmi"
private const val METHOD_CHANNEL = "me.efesser.flauncher/method"
private const val EVENT_CHANNEL = "me.efesser.flauncher/event"
private const val FLUTTER_SHARED_PREFERENCES = "FlutterSharedPreferences"
private const val CLOSE_OTHER_APPS_PREFERENCE = "flutter.close_other_apps_before_launch"

class MainActivity : FlutterActivity() {
    val launcherAppsCallbacks = ArrayList<LauncherApps.Callback>()
    private var homeChannel: MethodChannel? = null

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        homeChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "me.efesser.flauncher/home")
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getApplications" -> result.success(getApplications())
                "applicationExists" -> result.success(applicationExists(call.arguments as String))
                "launchApp" -> result.success(launchApp(call.arguments as String))
                "openSettings" -> result.success(openSettings())
                "openAppInfo" -> result.success(openAppInfo(call.arguments as String))
                "uninstallApp" -> result.success(uninstallApp(call.arguments as String))
                "isDefaultLauncher" -> result.success(isDefaultLauncher())
                "checkForGetContentAvailability" -> result.success(checkForGetContentAvailability())
                "startAmbientMode" -> result.success(startAmbientMode())
                "parentLockStatus" -> result.success(parentLockStatus())
                "setParentPassword" -> {
                    val args = call.arguments as Map<*, *>
                    result.success(setParentPassword(args["current"] as String?, args["new"] as String))
                }
                "verifyParentPassword" -> result.success(ParentLockStore(this).verify(call.arguments as String?))
                "setLockedPackages" -> {
                    val packages = (call.arguments as List<*>).map { it.toString() }.toSet()
                    ParentLockStore(this).setLockedPackages(packages)
                    result.success(true)
                }
                "setUnlockSeconds" -> {
                    val value = call.arguments
                    val seconds = when (value) {
                        is Int -> value.toLong()
                        is Long -> value
                        else -> -1L
                    }
                    result.success(ParentLockStore.validUnlockSeconds(seconds) &&
                        ParentLockStore(this).setUnlockSeconds(seconds.toInt()))
                }
                "openAccessibilitySettings" -> result.success(openSystemScreen(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)))
                "openBatterySettings" -> result.success(requestIgnoreBatteryOptimizations())
                "openAutostartSettings" -> result.success(openAutostartSettings())
                else -> throw IllegalArgumentException()
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(object : StreamHandler {
            lateinit var launcherAppsCallback: LauncherApps.Callback
            val launcherApps = getSystemService(LAUNCHER_APPS_SERVICE) as LauncherApps
            override fun onListen(arguments: Any?, events: EventSink) {
                launcherAppsCallback = object : LauncherApps.Callback() {
                    override fun onPackageRemoved(packageName: String, user: UserHandle) {
                        events.success(mapOf("action" to "PACKAGE_REMOVED", "packageName" to packageName))
                    }

                    override fun onPackageAdded(packageName: String, user: UserHandle) {
                        getApplication(packageName)
                            ?.let { events.success(mapOf("action" to "PACKAGE_ADDED", "activitiyInfo" to it)) }
                    }

                    override fun onPackageChanged(packageName: String, user: UserHandle) {
                        getApplication(packageName)
                            ?.let { events.success(mapOf("action" to "PACKAGE_CHANGED", "activitiyInfo" to it)) }
                    }

                    override fun onPackagesAvailable(packageNames: Array<out String>, user: UserHandle, replacing: Boolean) {
                        val applications = packageNames.map(::getApplication)
                        if (applications.isNotEmpty()) {
                            events.success(mapOf("action" to "PACKAGES_AVAILABLE", "activitiesInfo" to applications))
                        }
                    }

                    override fun onPackagesUnavailable(packageNames: Array<out String>, user: UserHandle, replacing: Boolean) {}
                }

                launcherAppsCallbacks.add(launcherAppsCallback)
                launcherApps.registerCallback(launcherAppsCallback)
            }

            override fun onCancel(arguments: Any?) {
                launcherApps.unregisterCallback(launcherAppsCallback)
                launcherAppsCallbacks.remove(launcherAppsCallback)
            }
        })
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (intent.action == Intent.ACTION_MAIN && intent.hasCategory(Intent.CATEGORY_HOME)) {
            homeChannel?.invokeMethod("homePressed", null)
        }
    }

    override fun onDestroy() {
        homeChannel = null
        val launcherApps = getSystemService(LAUNCHER_APPS_SERVICE) as LauncherApps
        launcherAppsCallbacks.forEach(launcherApps::unregisterCallback)
        super.onDestroy()
    }

    private fun getApplications(): List<Map<String, Serializable?>> {
        val phoneActivitiesInfo = queryIntentActivities(true)
        val tvOnlyActivitiesInfo = queryIntentActivities(false)
                .filter { tvActivityInfo -> !phoneActivitiesInfo.any { phoneActivityInfo -> phoneActivityInfo.packageName == tvActivityInfo.packageName } }
        return (phoneActivitiesInfo + tvOnlyActivitiesInfo)
                .filter { it.packageName != packageName }
                .map { buildAppMap(it, false) }
    }

    private fun getApplication(packageName: String): Map<String, Serializable?>? {
        if (packageName == this.packageName) return null
        return packageManager.getLaunchIntentForPackage(packageName)
            ?.resolveActivityInfo(packageManager, 0)
            ?.let { buildAppMap(it, false) }
            ?: return packageManager.getLeanbackLaunchIntentForPackage(packageName)
                ?.resolveActivityInfo(packageManager, 0)
                ?.let { buildAppMap(it, false) }
    }

    private fun applicationExists(packageName: String) = try {
        val flag = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            PackageManager.MATCH_UNINSTALLED_PACKAGES
        } else {
            @Suppress("DEPRECATION")
            PackageManager.GET_UNINSTALLED_PACKAGES
        }
        packageManager.getApplicationInfo(packageName, flag)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    private fun queryIntentActivities(sideloaded: Boolean) = packageManager
            .queryIntentActivities(Intent(ACTION_MAIN, null)
                    .addCategory(if (sideloaded) CATEGORY_LAUNCHER else CATEGORY_LEANBACK_LAUNCHER), 0)
            .map(ResolveInfo::activityInfo)

    private fun buildAppMap(activityInfo: ActivityInfo, sideloaded: Boolean) = mapOf(
            "name" to activityInfo.loadLabel(packageManager).toString(),
            "packageName" to activityInfo.packageName,
            "banner" to activityInfo.loadBanner(packageManager)?.let(::drawableToByteArray),
            "icon" to activityInfo.loadIcon(packageManager)?.let(::drawableToByteArray),
            "version" to packageManager.getPackageInfo(activityInfo.packageName, 0).versionName,
            "sideloaded" to sideloaded,
    )

    private fun launchApp(packageName: String): Boolean {
        return try {
        val lockStore = ParentLockStore(this)
        if (lockStore.isLocked(packageName) && !LockGrace.allowsLaunch(packageName, lockStore.unlockSeconds())) {
            startActivity(Intent(this, LockActivity::class.java)
                    .putExtra(LockActivity.EXTRA_PACKAGE, packageName)
                    .putExtra(LockActivity.EXTRA_LAUNCH_AFTER_UNLOCK, true)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_EXCLUDE_FROM_RECENTS))
            return true
        }
        val intent = packageManager.getLaunchIntentForPackage(packageName)
                ?: packageManager.getLeanbackLaunchIntentForPackage(packageName)
        if (intent != null && closeOtherAppsBeforeLaunch()) {
            try {
                closeOtherBackgroundApps(packageName)
            } catch (e: Exception) {
                Log.w(LOG_TAG, "Could not close background apps", e)
            }
        }
        startActivity(intent)
        true
        } catch (e: Exception) {
            false
        }
    }

    private fun closeOtherAppsBeforeLaunch(): Boolean {
        val preferences = getSharedPreferences(FLUTTER_SHARED_PREFERENCES, Context.MODE_PRIVATE)
        return preferences.getBoolean(CLOSE_OTHER_APPS_PREFERENCE, true)
    }

    private fun closeOtherBackgroundApps(targetPackage: String) {
        val activityManager = getSystemService(ACTIVITY_SERVICE) as ActivityManager
        val selfPackage = this.packageName
        val installed = packageManager.getInstalledApplications(0)
        for (applicationInfo in installed) {
            val candidate = applicationInfo.packageName
            if (BackgroundAppPolicy.shouldClose(candidate, selfPackage, targetPackage)) {
                activityManager.killBackgroundProcesses(candidate)
            }
        }
    }

    private fun openSettings(): Boolean {
        return try {
        val lockStore = ParentLockStore(this)
        if (lockStore.isLocked("com.android.settings") && !LockGrace.allowsLaunch("com.android.settings", lockStore.unlockSeconds())) {
            startActivity(Intent(this, LockActivity::class.java)
                    .putExtra(LockActivity.EXTRA_PACKAGE, "com.android.settings")
                    .putExtra(LockActivity.EXTRA_LAUNCH_AFTER_UNLOCK, true)
                    .putExtra(LockActivity.EXTRA_SYSTEM_SETTINGS, true)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_EXCLUDE_FROM_RECENTS))
            return true
        }
        startActivity(Intent(Settings.ACTION_SETTINGS))
        true
        } catch (e: Exception) {
            false
        }
    }

    private fun openAppInfo(packageName: String) = try {
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", packageName, null))
                .let(::startActivity)
        true
    } catch (e: Exception) {
        false
    }

    private fun uninstallApp(packageName: String) = try {
        Intent(ACTION_DELETE)
                .setData(Uri.fromParts("package", packageName, null))
                .let(::startActivity)
        true
    } catch (e: Exception) {
        false
    }

    private fun checkForGetContentAvailability() = try {
        val intentActivities = packageManager.queryIntentActivities(Intent(ACTION_GET_CONTENT, null).setTypeAndNormalize("image/*"), 0)
        intentActivities.isNotEmpty()
    } catch (e: Exception) {
        false
    }

    private fun isDefaultLauncher() = try {
        val defaultLauncher = packageManager.resolveActivity(Intent(ACTION_MAIN).addCategory(CATEGORY_HOME), 0)
        defaultLauncher?.activityInfo?.packageName == packageName
    } catch (e: Exception) {
        false
    }

    private fun startAmbientMode() = try {
        Intent(ACTION_MAIN)
            .setClassName("com.android.systemui", "com.android.systemui.Somnambulator")
            .let(::startActivity)
        true
    } catch (e: Exception) {
        false
    }

    private fun drawableToByteArray(drawable: Drawable): ByteArray? {
        if (drawable.intrinsicWidth <= 0 || drawable.intrinsicHeight <= 0) {
            return null
        }

        fun drawableToBitmap(drawable: Drawable): Bitmap {
            val bitmap = Bitmap.createBitmap(drawable.intrinsicWidth, drawable.intrinsicHeight, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bitmap)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            return bitmap
        }

        val bitmap = drawableToBitmap(drawable)
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
        return stream.toByteArray()
    }
}

// Parent lock helpers for the phone launcher.
private fun MainActivity.parentLockStatus(): Map<String, Any?> {
    val store = ParentLockStore(this)
    val enabledServices = Settings.Secure.getString(contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES) ?: ""
    val component = "$packageName/${AppLockAccessibilityService::class.java.name}"
    val accessibilityEnabled = enabledServices.split(':').any { it.equals(component, ignoreCase = true) }
    val powerManager = getSystemService(Context.POWER_SERVICE) as android.os.PowerManager
    val ignoringBattery = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) powerManager.isIgnoringBatteryOptimizations(packageName) else true
    val apps = packageManager.queryIntentActivities(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER), 0)
        .map { it.activityInfo.packageName to it.loadLabel(packageManager).toString() }
        .filter { it.first != packageName }
        .distinctBy { it.first }
        .toMutableList()
    for (candidate in ParentLockStore.DEFAULT_LOCKED_PACKAGES + store.lockedPackages()) {
        if (apps.none { it.first == candidate }) {
            val label = try {
                packageManager.getApplicationLabel(packageManager.getApplicationInfo(candidate, 0)).toString()
            } catch (e: Exception) {
                null
            }
            if (label != null) apps.add(candidate to label)
        }
    }
    return mapOf(
        "hasPassword" to store.hasPassword(),
        "accessibilityEnabled" to accessibilityEnabled,
        "ignoringBatteryOptimizations" to ignoringBattery,
        "lockedPackages" to store.lockedPackages().toList(),
        "unlockSeconds" to store.unlockSeconds(),
        "apps" to apps.sortedBy { it.second.lowercase() }.map { mapOf("packageName" to it.first, "name" to it.second) },
    )
}

private fun MainActivity.setParentPassword(current: String?, newPassword: String): Boolean {
    val store = ParentLockStore(this)
    if (newPassword.length < 4) return false
    if (store.hasPassword() && !store.verify(current)) return false
    store.setPassword(newPassword)
    return true
}

private fun MainActivity.openSystemScreen(intent: Intent): Boolean = try {
    startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    true
} catch (e: Exception) {
    false
}

private fun MainActivity.requestIgnoreBatteryOptimizations(): Boolean = try {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
        startActivity(Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
                .setData(android.net.Uri.parse("package:$packageName")))
        true
    } else {
        false
    }
} catch (e: Exception) {
    openSystemScreen(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
}

private fun MainActivity.openAutostartSettings(): Boolean {
    val miui = Intent().setClassName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity")
    if (openSystemScreen(miui)) return true
    return openSystemScreen(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).setData(android.net.Uri.fromParts("package", packageName, null)))
}
