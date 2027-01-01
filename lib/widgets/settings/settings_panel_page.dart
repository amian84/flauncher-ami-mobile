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

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/ensure_visible.dart';
import 'package:flauncher/widgets/settings/applications_panel_page.dart';
import 'package:flauncher/widgets/settings/categories_panel_page.dart';
import 'package:flauncher/widgets/settings/parent_lock_panel_page.dart';
import 'package:flauncher/widgets/settings/flauncher_about_dialog.dart';
import 'package:flauncher/widgets/settings/wallpaper_panel_page.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/localization.dart';

class SettingsPanelPage extends StatelessWidget {
  static const String routeName = "settings_panel";

  @override
  Widget build(BuildContext context) => Consumer<SettingsService>(
        builder: (context, settingsService, __) => SingleChildScrollView(
          child: Column(
            children: [
              Text(context.l10n.settings, style: Theme.of(context).textTheme.titleLarge),
              Divider(),
              EnsureVisible(
                alignment: 0.5,
                child: TextButton(
                  child: Row(
                    children: [
                      Icon(Icons.apps),
                      Container(width: 8),
                      Text(context.l10n.applications, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                  onPressed: () => Navigator.of(context).pushNamed(ApplicationsPanelPage.routeName),
                ),
              ),
              TextButton(
                child: Row(
                  children: [
                    Icon(Icons.category),
                    Container(width: 8),
                    Text(context.l10n.categories, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
                onPressed: () => Navigator.of(context).pushNamed(CategoriesPanelPage.routeName),
              ),
              TextButton(
                child: Row(
                  children: [
                    Icon(Icons.wallpaper_outlined),
                    Container(width: 8),
                    Text(context.l10n.wallpaper, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
                onPressed: () => Navigator.of(context).pushNamed(WallpaperPanelPage.routeName),
              ),
              TextButton(
                child: Row(
                  children: [
                    Icon(Icons.lock_outline),
                    Container(width: 8),
                    Text(context.l10n.parentalControl, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
                onPressed: () => Navigator.of(context).pushNamed(ParentLockPanelPage.routeName),
              ),
              Divider(),
              TextButton(
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined),
                    Container(width: 8),
                    Text(context.l10n.androidSettings, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
                onPressed: () => context.read<AppsService>().openSettings(),
              ),
              Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 8),
                value: settingsService.use24HourTimeFormat,
                onChanged: (value) => settingsService.setUse24HourTimeFormat(value),
                title: Text(context.l10n.use24Hour),
                dense: true,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 8),
                value: settingsService.appHighlightAnimationEnabled,
                onChanged: (value) => settingsService.setAppHighlightAnimationEnabled(value),
                title: Text(context.l10n.highlightAnimation),
                dense: true,
              ),
              Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 8),
                value: settingsService.closeOtherAppsBeforeLaunch,
                onChanged: (value) => settingsService.setCloseOtherAppsBeforeLaunch(value),
                title: Text(context.l10n.closeOtherApps),
                dense: true,
                subtitle: Text(context.l10n.closeOtherAppsHint),
              ),
              Divider(),
              ListTile(
                key: Key("language_setting"),
                contentPadding: EdgeInsets.symmetric(horizontal: 8),
                dense: true,
                leading: Icon(Icons.language),
                title: Text(context.l10n.language),
                subtitle: Text(_languageName(context, settingsService.language)),
                onTap: () async {
                  final selected = await showDialog<String>(
                    context: context,
                    builder: (dialogContext) => SimpleDialog(
                      title: Text(dialogContext.l10n.language),
                      children: ["system", "es", "en"]
                          .map((language) => RadioListTile<String>(
                                value: language,
                                groupValue: settingsService.language,
                                title: Text(_languageName(dialogContext, language)),
                                onChanged: (value) => Navigator.of(dialogContext).pop(value),
                              ))
                          .toList(),
                    ),
                  );
                  if (selected != null) await settingsService.setLanguage(selected);
                },
              ),
              Divider(),
              TextButton(
                child: Row(
                  children: [
                    Icon(Icons.info_outline),
                    Container(width: 8),
                    Text(context.l10n.aboutApp, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) => snapshot.connectionState == ConnectionState.done
                        ? FLauncherAboutDialog(packageInfo: snapshot.data!)
                        : Container(),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  String _languageName(BuildContext context, String language) {
    switch (language) {
      case "es":
        return "Español";
      case "en":
        return "English";
      default:
        return context.l10n.languageSystem;
    }
  }
}
