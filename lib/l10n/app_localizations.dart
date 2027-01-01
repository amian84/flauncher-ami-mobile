import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @applications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get applications;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @renameCategory.
  ///
  /// In en, this message translates to:
  /// **'Rename Category'**
  String get renameCategory;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @mustNotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Must not be empty'**
  String get mustNotBeEmpty;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorder;

  /// No description provided for @unhide.
  ///
  /// In en, this message translates to:
  /// **'Unhide'**
  String get unhide;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @appInfo.
  ///
  /// In en, this message translates to:
  /// **'App info'**
  String get appInfo;

  /// No description provided for @uninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get uninstall;

  /// No description provided for @emptyCategory.
  ///
  /// In en, this message translates to:
  /// **'This category is empty.'**
  String get emptyCategory;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get wrongPassword;

  /// No description provided for @parentPassword.
  ///
  /// In en, this message translates to:
  /// **'Parent password'**
  String get parentPassword;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @enter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get enter;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Use at least 4 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsMismatch;

  /// No description provided for @couldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save'**
  String get couldNotSave;

  /// No description provided for @createParentPassword.
  ///
  /// In en, this message translates to:
  /// **'Create the parent password'**
  String get createParentPassword;

  /// No description provided for @parentPasswordPurpose.
  ///
  /// In en, this message translates to:
  /// **'Protects launcher settings, Play Store and system Settings.'**
  String get parentPasswordPurpose;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get repeatPassword;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @tvApplications.
  ///
  /// In en, this message translates to:
  /// **'TV Applications'**
  String get tvApplications;

  /// No description provided for @nonTvApplications.
  ///
  /// In en, this message translates to:
  /// **'Non-TV Applications'**
  String get nonTvApplications;

  /// No description provided for @hiddenApplications.
  ///
  /// In en, this message translates to:
  /// **'Hidden Applications'**
  String get hiddenApplications;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @alphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get alphabetical;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @row.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get row;

  /// No description provided for @grid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get grid;

  /// No description provided for @columnsCount.
  ///
  /// In en, this message translates to:
  /// **'Columns count'**
  String get columnsCount;

  /// No description provided for @rowHeight.
  ///
  /// In en, this message translates to:
  /// **'Row height'**
  String get rowHeight;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @gradient.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get gradient;

  /// No description provided for @parentalControl.
  ///
  /// In en, this message translates to:
  /// **'Parental control'**
  String get parentalControl;

  /// No description provided for @passwordConfigured.
  ///
  /// In en, this message translates to:
  /// **'Password set'**
  String get passwordConfigured;

  /// No description provided for @noPassword.
  ///
  /// In en, this message translates to:
  /// **'No password'**
  String get noPassword;

  /// No description provided for @passwordRequiredInfo.
  ///
  /// In en, this message translates to:
  /// **'Play Store, Settings and these settings require the password.'**
  String get passwordRequiredInfo;

  /// No description provided for @createPasswordToEnable.
  ///
  /// In en, this message translates to:
  /// **'Create a password to enable locking.'**
  String get createPasswordToEnable;

  /// No description provided for @unlockTime.
  ///
  /// In en, this message translates to:
  /// **'Unlock time (seconds)'**
  String get unlockTime;

  /// No description provided for @unlockEveryTime.
  ///
  /// In en, this message translates to:
  /// **'0 seconds: asks for the password every time the app is opened.'**
  String get unlockEveryTime;

  /// No description provided for @lockWhenOpening.
  ///
  /// In en, this message translates to:
  /// **'Lock when opening apps'**
  String get lockWhenOpening;

  /// No description provided for @accessibilityActive.
  ///
  /// In en, this message translates to:
  /// **'Accessibility service active.'**
  String get accessibilityActive;

  /// No description provided for @accessibilityHint.
  ///
  /// In en, this message translates to:
  /// **'Enable \'Ami Launcher Móvil: parental lock\' in Accessibility to lock Play Store and Settings even when opened from another app.'**
  String get accessibilityHint;

  /// No description provided for @noBatteryOptimization.
  ///
  /// In en, this message translates to:
  /// **'No battery optimization'**
  String get noBatteryOptimization;

  /// No description provided for @batteryNotLimiting.
  ///
  /// In en, this message translates to:
  /// **'Battery settings do not limit the launcher.'**
  String get batteryNotLimiting;

  /// No description provided for @batteryHint.
  ///
  /// In en, this message translates to:
  /// **'Allow the launcher to keep running when battery saver is on.'**
  String get batteryHint;

  /// No description provided for @autostart.
  ///
  /// In en, this message translates to:
  /// **'Autostart (MIUI)'**
  String get autostart;

  /// No description provided for @autostartHint.
  ///
  /// In en, this message translates to:
  /// **'Enable autostart so that locking keeps working.'**
  String get autostartHint;

  /// No description provided for @lockedApplications.
  ///
  /// In en, this message translates to:
  /// **'Locked applications'**
  String get lockedApplications;

  /// No description provided for @lockStartsWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Locking starts once there is a password.'**
  String get lockStartsWithPassword;

  /// No description provided for @invalidUnlockTime.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number between 0 and 86400'**
  String get invalidUnlockTime;

  /// No description provided for @unlockTimeExplanation.
  ///
  /// In en, this message translates to:
  /// **'Each app stays unlocked for the specified number of seconds after the password is entered, even if you leave it. With 0, the password is required every time it is opened.'**
  String get unlockTimeExplanation;

  /// No description provided for @secondsRange.
  ///
  /// In en, this message translates to:
  /// **'Seconds (0-86400)'**
  String get secondsRange;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @createPassword.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get createPassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @wrongCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect current password'**
  String get wrongCurrentPassword;

  /// No description provided for @wallpaper.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get wallpaper;

  /// No description provided for @androidSettings.
  ///
  /// In en, this message translates to:
  /// **'Android settings'**
  String get androidSettings;

  /// No description provided for @use24Hour.
  ///
  /// In en, this message translates to:
  /// **'Use 24-hour time format'**
  String get use24Hour;

  /// No description provided for @highlightAnimation.
  ///
  /// In en, this message translates to:
  /// **'App card highlight animation'**
  String get highlightAnimation;

  /// No description provided for @closeOtherApps.
  ///
  /// In en, this message translates to:
  /// **'Close other apps before launching'**
  String get closeOtherApps;

  /// No description provided for @closeOtherAppsHint.
  ///
  /// In en, this message translates to:
  /// **'Stop background apps to free memory, then open the one you chose.'**
  String get closeOtherAppsHint;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Ami Launcher Móvil'**
  String get aboutApp;

  /// No description provided for @random.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get random;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @installFileExplorer.
  ///
  /// In en, this message translates to:
  /// **'Please install a file explorer in order to pick an image.'**
  String get installFileExplorer;

  /// No description provided for @landscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get landscape;

  /// No description provided for @abstractImage.
  ///
  /// In en, this message translates to:
  /// **'Abstract'**
  String get abstractImage;

  /// No description provided for @minimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get minimal;

  /// No description provided for @texture.
  ///
  /// In en, this message translates to:
  /// **'Texture'**
  String get texture;

  /// No description provided for @architecture.
  ///
  /// In en, this message translates to:
  /// **'Architecture'**
  String get architecture;

  /// No description provided for @plant.
  ///
  /// In en, this message translates to:
  /// **'Plant'**
  String get plant;

  /// No description provided for @technology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get technology;

  /// No description provided for @animal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get animal;

  /// No description provided for @colorful.
  ///
  /// In en, this message translates to:
  /// **'Colorful'**
  String get colorful;

  /// No description provided for @space.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get space;

  /// No description provided for @greatWhale.
  ///
  /// In en, this message translates to:
  /// **'Great Whale'**
  String get greatWhale;

  /// No description provided for @viciousStance.
  ///
  /// In en, this message translates to:
  /// **'Vicious Stance'**
  String get viciousStance;

  /// No description provided for @teenNotebook.
  ///
  /// In en, this message translates to:
  /// **'Teen Notebook'**
  String get teenNotebook;

  /// No description provided for @oldHat.
  ///
  /// In en, this message translates to:
  /// **'Old Hat'**
  String get oldHat;

  /// No description provided for @burningSpring.
  ///
  /// In en, this message translates to:
  /// **'Burning Spring'**
  String get burningSpring;

  /// No description provided for @desertHump.
  ///
  /// In en, this message translates to:
  /// **'Desert Hump'**
  String get desertHump;

  /// No description provided for @farawayRiver.
  ///
  /// In en, this message translates to:
  /// **'Faraway River'**
  String get farawayRiver;

  /// No description provided for @saintPetersburg.
  ///
  /// In en, this message translates to:
  /// **'Saint Petersburg'**
  String get saintPetersburg;

  /// No description provided for @africanField.
  ///
  /// In en, this message translates to:
  /// **'African Field'**
  String get africanField;

  /// No description provided for @grassShampoo.
  ///
  /// In en, this message translates to:
  /// **'Grass Shampoo'**
  String get grassShampoo;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @defaultAppsCategory.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get defaultAppsCategory;

  /// No description provided for @unknownVersion.
  ///
  /// In en, this message translates to:
  /// **'(unknown)'**
  String get unknownVersion;

  /// No description provided for @logoBy.
  ///
  /// In en, this message translates to:
  /// **'Logo by Katie '**
  String get logoBy;

  /// No description provided for @designBy.
  ///
  /// In en, this message translates to:
  /// **'design by '**
  String get designBy;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'FLauncher Ami is a personal fork of FLauncher, an open-source launcher for Android TV. Opening an app can first stop other apps\' background processes.\nUpstream source code available at '**
  String get aboutDescription;

  /// No description provided for @removeFrom.
  ///
  /// In en, this message translates to:
  /// **'Remove from {category}'**
  String removeFrom(String category);

  /// No description provided for @unlockTimeSummary.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds after entering the password.'**
  String unlockTimeSummary(int seconds);

  /// No description provided for @photoBy.
  ///
  /// In en, this message translates to:
  /// **'Photo by {author} on Unsplash'**
  String photoBy(String author);

  /// No description provided for @moveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to...'**
  String get moveTo;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
