import 'package:flauncher/l10n/localization.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("follows the system language and falls back to Spanish", () {
    expect(resolveLauncherLanguage("system", [Locale("en", "US")]), "en");
    expect(resolveLauncherLanguage("system", [Locale("es", "ES")]), "es");
    expect(resolveLauncherLanguage("system", [Locale("fr")]), "es");
    expect(resolveLauncherLanguage("system", []), "es");
    expect(resolveLauncherLanguage("en", [Locale("es")]), "en");
    expect(resolveLauncherLanguage("es", [Locale("en")]), "es");
  });

  test("persists the selected language", () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final settings = SettingsService(preferences);
    expect(settings.language, "system");
    var notifications = 0;
    settings.addListener(() => notifications++);
    await settings.setLanguage("en");
    expect(SettingsService(preferences).language, "en");
    await settings.setLanguage("es");
    expect(SettingsService(preferences).language, "es");
    await settings.setLanguage("system");
    expect(SettingsService(preferences).language, "system");
    expect(notifications, 3);
    expect(() => settings.setLanguage("fr"), throwsArgumentError);
  });

  test("provides Spanish and English strings", () {
    final es = lookupAppLocalizations(Locale("es"));
    final en = lookupAppLocalizations(Locale("en"));
    expect(es.settings, "Ajustes");
    expect(en.settings, "Settings");
    expect(es.language, "Idioma");
    expect(es.defaultAppsCategory, "Aplicaciones");
    expect(en.removeFrom("Games"), "Remove from Games");
    expect(es.removeFrom("Juegos"), "Quitar de Juegos");
  });
}
