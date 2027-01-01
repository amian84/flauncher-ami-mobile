/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 */

import 'package:flauncher/widgets/home_button_listener.dart';
import 'package:flauncher/widgets/settings/settings_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flauncher/l10n/localization.dart';

const _channel = MethodChannel('me.efesser.flauncher/method');

class ParentLockStatus {
  final bool hasPassword;
  final bool accessibilityEnabled;
  final bool ignoringBatteryOptimizations;
  final List<String> lockedPackages;
  final List<Map<String, String>> apps;
  final int unlockSeconds;

  ParentLockStatus({
    this.unlockSeconds = 300,
    required this.hasPassword,
    required this.accessibilityEnabled,
    required this.ignoringBatteryOptimizations,
    required this.lockedPackages,
    required this.apps,
  });

  factory ParentLockStatus.fromMap(Map<dynamic, dynamic> map) => ParentLockStatus(
        hasPassword: map['hasPassword'] == true,
        accessibilityEnabled: map['accessibilityEnabled'] == true,
        ignoringBatteryOptimizations: map['ignoringBatteryOptimizations'] == true,
        lockedPackages: (map['lockedPackages'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        unlockSeconds: map['unlockSeconds'] as int? ?? 300,
        apps: (map['apps'] as List<dynamic>? ?? [])
            .map((e) => {
                  'packageName': (e as Map<dynamic, dynamic>)['packageName'].toString(),
                  'name': e['name'].toString(),
                })
            .toList(),
      );
}

class ParentLock {
  static Future<ParentLockStatus> status() async {
    final map = await _channel.invokeMapMethod<dynamic, dynamic>('parentLockStatus');
    return ParentLockStatus.fromMap(map ?? {});
  }

  static Future<bool> setPassword({String? current, required String newPassword}) async =>
      await _channel.invokeMethod('setParentPassword', {'current': current, 'new': newPassword}) == true;

  static Future<bool> verify(String password) async =>
      await _channel.invokeMethod('verifyParentPassword', password) == true;

  static Future<void> setLockedPackages(List<String> packages) async =>
      await _channel.invokeMethod('setLockedPackages', packages);

  static int? parseUnlockSeconds(String value) {
    final text = value.trim();
    if (!RegExp(r'^[0-9]+$').hasMatch(text)) return null;
    final seconds = int.tryParse(text);
    if (seconds == null || seconds < 0 || seconds > 86400) return null;
    return seconds;
  }

  static Future<bool> setUnlockSeconds(int seconds) async =>
      await _channel.invokeMethod('setUnlockSeconds', seconds) == true;

  static Future<void> openAccessibilitySettings() async => await _channel.invokeMethod('openAccessibilitySettings');

  static Future<void> openBatterySettings() async => await _channel.invokeMethod('openBatterySettings');

  static Future<void> openAutostartSettings() async => await _channel.invokeMethod('openAutostartSettings');
}

/// Opens the launcher settings, asking for the parent password first (or offering to create it).
Future<void> openLauncherSettings(BuildContext context, {String? initialRoute}) async {
  final generation = HomeButtonListener.generation;
  ParentLockStatus status;
  try {
    status = await ParentLock.status();
  } catch (_) {
    status = ParentLockStatus(
      hasPassword: false,
      accessibilityEnabled: false,
      ignoringBatteryOptimizations: true,
      lockedPackages: [],
      apps: [],
    );
  }
  if (!context.mounted || generation != HomeButtonListener.generation) return;
  bool allowed;
  if (status.hasPassword) {
    allowed = await showDialog<bool>(context: context, builder: (_) => const _VerifyPasswordDialog()) ?? false;
  } else {
    final result = await showDialog<String>(context: context, builder: (_) => const _CreatePasswordDialog());
    allowed = result != null;
  }
  if (!allowed || !context.mounted || generation != HomeButtonListener.generation) return;
  await showDialog(context: context, builder: (_) => SettingsPanel(initialRoute: initialRoute));
}

class _VerifyPasswordDialog extends StatefulWidget {
  const _VerifyPasswordDialog({Key? key}) : super(key: key);

  @override
  State<_VerifyPasswordDialog> createState() => _VerifyPasswordDialogState();
}

class _VerifyPasswordDialogState extends State<_VerifyPasswordDialog> {
  final _controller = TextEditingController();
  String? _error;

  Future<void> _submit() async {
    final ok = await ParentLock.verify(_controller.text);
    if (!mounted || isDismissedRoute(context)) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = context.l10n.wrongPassword);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(context.l10n.parentPassword),
        content: TextField(
          controller: _controller,
          obscureText: true,
          autofocus: true,
          decoration: InputDecoration(labelText: context.l10n.password, errorText: _error),
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(context.l10n.cancel)),
          TextButton(onPressed: _submit, child: Text(context.l10n.enter)),
        ],
      );
}

class _CreatePasswordDialog extends StatefulWidget {
  const _CreatePasswordDialog({Key? key}) : super(key: key);

  @override
  State<_CreatePasswordDialog> createState() => _CreatePasswordDialogState();
}

class _CreatePasswordDialogState extends State<_CreatePasswordDialog> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  String? _error;

  Future<void> _save() async {
    if (_first.text.length < 4) {
      setState(() => _error = context.l10n.passwordMinLength);
      return;
    }
    if (_first.text != _second.text) {
      setState(() => _error = context.l10n.passwordsMismatch);
      return;
    }
    final ok = await ParentLock.setPassword(newPassword: _first.text);
    if (!mounted || isDismissedRoute(context)) return;
    if (ok) {
      Navigator.of(context).pop('created');
    } else {
      setState(() => _error = context.l10n.couldNotSave);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(context.l10n.createParentPassword),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.parentPasswordPurpose),
            TextField(
              controller: _first,
              obscureText: true,
              autofocus: true,
              decoration: InputDecoration(labelText: context.l10n.newPassword),
            ),
            TextField(
              controller: _second,
              obscureText: true,
              decoration: InputDecoration(labelText: context.l10n.repeatPassword, errorText: _error),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop('skip'), child: Text(context.l10n.notNow)),
          TextButton(onPressed: _save, child: Text(context.l10n.save)),
        ],
      );
}
