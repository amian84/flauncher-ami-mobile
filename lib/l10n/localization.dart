import 'package:flauncher/database.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

export 'package:flauncher/l10n/app_localizations.dart';

String resolveLauncherLanguage(String choice, List<Locale>? systemLocales) {
  if (choice == 'es' || choice == 'en') return choice;
  if (systemLocales != null && systemLocales.isNotEmpty && systemLocales.first.languageCode == 'en') {
    return 'en';
  }
  return 'es';
}

extension LauncherLocalization on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ?? lookupAppLocalizations(const Locale('en'));

  String categoryName(Category category) => category.name == "Apps" ? l10n.defaultAppsCategory : category.name;

  String wallpaperTopic(String topic) {
    switch (topic) {
      case "Landscape":
        return l10n.landscape;
      case "Abstract":
        return l10n.abstractImage;
      case "Minimal":
        return l10n.minimal;
      case "Texture":
        return l10n.texture;
      case "Architecture":
        return l10n.architecture;
      case "Plant":
        return l10n.plant;
      case "Technology":
        return l10n.technology;
      case "Animal":
        return l10n.animal;
      case "Colorful":
        return l10n.colorful;
      case "Space":
        return l10n.space;
      default:
        return topic;
    }
  }

  String gradientName(String name) {
    switch (name) {
      case "Great Whale":
        return l10n.greatWhale;
      case "Vicious Stance":
        return l10n.viciousStance;
      case "Teen Notebook":
        return l10n.teenNotebook;
      case "Old Hat":
        return l10n.oldHat;
      case "Burning Spring":
        return l10n.burningSpring;
      case "Desert Hump":
        return l10n.desertHump;
      case "Faraway River":
        return l10n.farawayRiver;
      case "Saint Petersburg":
        return l10n.saintPetersburg;
      case "African Field":
        return l10n.africanField;
      case "Grass Shampoo":
        return l10n.grassShampoo;
      default:
        return name;
    }
  }
}
