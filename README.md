# Ami Launcher Móvil

Phone version of [FLauncher Ami](https://github.com/amian84/flauncher-ami), itself a fork of [FLauncher](https://gitlab.com/flauncher/flauncher). Licensed under GPL-3.0, like both of them.

The application id is `com.amian.flauncherami.mobile` and the label is "Ami Launcher Móvil", so it can be installed next to the TV launcher (`com.amian.flauncherami`).

## Phone layout

- Locked to portrait and usable as the phone's home screen (HOME launcher).
- Categories are stacked vertically and scroll vertically. Each category shows a grid of large icons with their names, 3 per row by default (3 to 5 configurable per category).
- Tap an app to open it. Long-press an app to open, reorder, hide, move it to another category, see its app info or uninstall it. While reordering, tap the arrows around the icon.
- Categories can be created, renamed, reordered and deleted, and apps can be moved between categories, from the launcher settings.
- Background: solid color/gradient or a fixed image, as in FLauncher Ami.
- Settings: tap the small gear at the top right, or long-press an empty area.
- Opening an app first stops the other apps' background processes, as in FLauncher Ami, so only one app runs at a time. The launcher, the app being opened, keyboards and core system packages are left alone.

- Each app belongs to exactly one category. Newly installed apps and apps without a category go into the default "Apps" category (shown as "Aplicaciones" in Spanish). Adding an app to another category moves it there. Removing an app from a custom category or deleting that category returns its apps to the default category.

## Language

Settings > Language / Idioma offers Sistema, Español and English. The choice applies immediately, is saved and also applies to the parent lock screen. By default the launcher follows the system language and uses Spanish when the system language is neither English nor Spanish.

## Parent lock

Play Store (`com.android.vending`), Settings (`com.android.settings`) and the MIUI security/settings apps (`com.miui.securitycenter`, `com.xiaomi.misettings`) ask for a parent password. The list can be changed in Settings > Control parental.

- There is no default password. The first time the launcher settings are opened, it offers to create one. Until a password exists, nothing is locked. The password is stored only as a salted PBKDF2-SHA256 hash in the app's private storage. Changing it requires the current one.
- Once a password is set, the launcher settings ask for it.
- The lock also applies when a locked app is opened from somewhere else (another app, a notification, a link, recent apps). This needs the accessibility service **Ami Launcher Móvil: bloqueo parental**: enable it in Android Settings > Accessibility. It shows a full-screen password screen on top of the locked app; Back or "Volver al inicio" returns to the home screen.
- After the right password, that app stays unlocked for the time configured in Settings > Control parental > Tiempo de desbloqueo (segundos): 0 to 86400 seconds, 300 by default. The time starts when the password is entered and leaving the app does not end it. When it expires, the accessibility service shows the lock screen again if the app is in the foreground. With 0, the password is asked every time the app is opened (the current visit stays unlocked until leaving it).
- On MIUI, also allow autostart and disable battery optimization for the launcher (links in Control parental), otherwise the system may stop the accessibility service.

## Build

Flutter 3.7.5 and JDK 17:

```shell
flutter pub get
flutter build apk --release
```

Without a release keystore the release APK is signed with the debug key.

# FLauncher Ami

Personal fork of [FLauncher](https://gitlab.com/flauncher/flauncher) (GPL-3.0). The application id is `com.amian.flauncherami` and the label is "FLauncher Ami", so it can be installed next to upstream FLauncher (`me.efesser.flauncher`).

When you open an app from a tile, FLauncher Ami stops other apps' background processes first, then opens the one you chose. That frees memory on low-RAM Android TV devices. The setting **Close other apps before launching** is on by default and can be turned off in Settings. The launcher itself, the app being opened, input methods, and core TV/system packages (Play services, WebView, Chromecast, the Xiaomi update service, MediaTek TV services) are left running. This uses `ActivityManager.killBackgroundProcesses`; it does not force-stop a foreground service, and an app can start itself again afterwards.

Upstream FLauncher features stay: categories (create, reorder), moving and reordering apps, and wallpaper as an image or a solid color.

# FLauncher
FLauncher is an open-source alternative launcher for Android TV, built with [Flutter](https://flutter.dev).

The project is still at an early development stage and may be unstable. It currently lacks testing on real devices and has only been tested on Chromecast with Google TV.

<a href="https://play.google.com/store/apps/details?id=me.efesser.flauncher">
 <img alt="Get it on Google Play" width="200" src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png"/>
</a>

## Features
- [x] No ads
- [x] Customizable categories
- [x] Manually reorder apps within categories
- [x] Wallpaper support
- [x] Open "Android Settings"
- [x] Open "App info"
- [x] Uninstall app
- [x] Clock
- [x] Switch between row and grid for categories
- [x] Support for non-TV (sideloaded) apps
- [x] Navigation sound feedback
- [ ] Force stop app

## Screenshots
|  |  |  |
|--|--|--|
| ![](screenshots/Screenshot_1624378896.png) | ![](screenshots/Screenshot_1624378921.png) | ![](screenshots/Screenshot_1624378938.png) |

## Set FLauncher as default launcher

### Method 1: remap the Home button
This is the "safer" and easiest way. Use [Button Mapper](https://play.google.com/store/apps/details?id=flar2.homebutton) to remap the Home button of the remote to launch FLauncher.

### Method 2: disable the default launcher
**:warning: Disclaimer :warning:**

**You are doing this at your own risk, and you'll be responsible in any case of malfunction on your device.**

The following commands have been tested on Chromecast with Google TV only. This may be different on other devices.

Once the default launcher is disabled, press the Home button on the remote, and you'll be prompted by the system to choose which app to set as default.

#### Disable default launcher
```shell
# Disable com.google.android.apps.tv.launcherx which is the default launcher on CCwGTV
$ adb shell pm disable-user --user 0 com.google.android.apps.tv.launcherx
# com.google.android.tungsten.setupwraith will then be used as a 'fallback' and will automatically
# re-enable the default launcher, so disable it as well
$ adb shell pm disable-user --user 0 com.google.android.tungsten.setupwraith
```

#### Re-enable default launcher
```shell
$ adb shell pm enable com.google.android.apps.tv.launcherx
$ adb shell pm enable com.google.android.tungsten.setupwraith
```

#### Known issues
On Chromecast with Google TV (maybe others), the "YouTube" remote button will stop working if the default launcher is disabled. As a workaround, you can use [Button Mapper](https://play.google.com/store/apps/details?id=flar2.homebutton) to remap it correctly.

## Wallpaper
Because Android's `WallpaperManager` is not available on some Android TV devices, FLauncher implements its own wallpaper management method.

Please note that changing wallpaper requires a file explorer to be installed on the device in order to pick a file.

<a href="https://www.buymeacoffee.com/etienn01" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" width="200"></a>
