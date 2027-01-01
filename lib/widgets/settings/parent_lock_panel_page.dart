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
import 'package:flauncher/widgets/parent_lock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flauncher/l10n/localization.dart';

class ParentLockPanelPage extends StatefulWidget {
  static const String routeName = "parent_lock_panel";

  @override
  State<ParentLockPanelPage> createState() => _ParentLockPanelPageState();
}

class _ParentLockPanelPageState extends State<ParentLockPanelPage> with WidgetsBindingObserver {
  ParentLockStatus? _status;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reload();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reload();
  }

  Future<void> _reload() async {
    final status = await ParentLock.status();
    if (mounted) setState(() => _status = status);
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    if (status == null) return Center(child: CircularProgressIndicator());
    final locked = status.lockedPackages.toSet();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.parentalControl, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
          Divider(),
          ListTile(
            dense: true,
            leading: Icon(status.hasPassword ? Icons.lock_outline : Icons.lock_open),
            title: Text(status.hasPassword ? context.l10n.passwordConfigured : context.l10n.noPassword),
            subtitle: Text(status.hasPassword
                ? context.l10n.passwordRequiredInfo
                : context.l10n.createPasswordToEnable),
            trailing: Icon(Icons.edit),
            onTap: () => _changePassword(status.hasPassword),
          ),
          ListTile(
            dense: true,
            leading: Icon(Icons.timer_outlined),
            title: Text(context.l10n.unlockTime),
            subtitle: Text(status.unlockSeconds == 0
                ? context.l10n.unlockEveryTime
                : context.l10n.unlockTimeSummary(status.unlockSeconds)),
            trailing: Icon(Icons.edit),
            onTap: () => _changeUnlockSeconds(status.unlockSeconds),
          ),
          Divider(),
          ListTile(
            dense: true,
            leading: Icon(
              status.accessibilityEnabled ? Icons.check_circle_outline : Icons.warning_amber_outlined,
              color: status.accessibilityEnabled ? Colors.greenAccent : Colors.orangeAccent,
            ),
            title: Text(context.l10n.lockWhenOpening),
            subtitle: Text(status.accessibilityEnabled
                ? context.l10n.accessibilityActive
                : context.l10n.accessibilityHint),
            onTap: () => ParentLock.openAccessibilitySettings(),
          ),
          ListTile(
            dense: true,
            leading: Icon(Icons.battery_saver_outlined),
            title: Text(context.l10n.noBatteryOptimization),
            subtitle: Text(status.ignoringBatteryOptimizations
                ? context.l10n.batteryNotLimiting
                : context.l10n.batteryHint),
            onTap: () => ParentLock.openBatterySettings(),
          ),
          ListTile(
            dense: true,
            leading: Icon(Icons.play_circle_outline),
            title: Text(context.l10n.autostart),
            subtitle: Text(context.l10n.autostartHint),
            onTap: () => ParentLock.openAutostartSettings(),
          ),
          Divider(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(context.l10n.lockedApplications, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (!status.hasPassword)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(context.l10n.lockStartsWithPassword, style: Theme.of(context).textTheme.bodySmall),
            ),
          ...status.apps.map((app) {
            final packageName = app['packageName']!;
            return CheckboxListTile(
              dense: true,
              value: locked.contains(packageName),
              title: Text(app['name']!, style: Theme.of(context).textTheme.bodyMedium),
              subtitle: Text(packageName, style: Theme.of(context).textTheme.bodySmall),
              onChanged: (value) async {
                final next = locked.toSet();
                if (value == true) {
                  next.add(packageName);
                } else {
                  next.remove(packageName);
                }
                await ParentLock.setLockedPackages(next.toList());
                await _reload();
              },
            );
          }),
        ],
      ),
    );
  }

  Future<void> _changeUnlockSeconds(int current) async {
    final controller = TextEditingController(text: current.toString());
    String? error;
    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          Future<void> save() async {
            final seconds = ParentLock.parseUnlockSeconds(controller.text);
            if (seconds == null) {
              setDialogState(
                  () => error = dialogContext.l10n.invalidUnlockTime);
              return;
            }
            final ok = await ParentLock.setUnlockSeconds(seconds);
            if (isDismissedRoute(dialogContext)) return;
            if (!ok) {
              setDialogState(() => error = dialogContext.l10n.couldNotSave);
              return;
            }
            Navigator.of(dialogContext).pop();
          }

          return AlertDialog(
            title: Text(dialogContext.l10n.unlockTime),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      dialogContext.l10n.unlockTimeExplanation),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 5,
                    decoration: InputDecoration(
                        labelText: dialogContext.l10n.secondsRange, errorText: error),
                    onSubmitted: (_) => save(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(dialogContext.l10n.cancel)),
              TextButton(onPressed: save, child: Text(dialogContext.l10n.save)),
            ],
          );
        },
      ),
    );
    await _reload();
  }

  Future<void> _changePassword(bool hasPassword) async {
    final current = TextEditingController();
    final first = TextEditingController();
    final second = TextEditingController();
    String? error;
    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(hasPassword ? dialogContext.l10n.changePassword : dialogContext.l10n.createPassword),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasPassword)
                TextField(
                  controller: current,
                  obscureText: true,
                  decoration: InputDecoration(labelText: dialogContext.l10n.currentPassword),
                ),
              TextField(
                controller: first,
                obscureText: true,
                decoration: InputDecoration(labelText: dialogContext.l10n.newPassword),
              ),
              TextField(
                controller: second,
                obscureText: true,
                decoration: InputDecoration(labelText: dialogContext.l10n.repeatPassword, errorText: error),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(dialogContext.l10n.cancel)),
            TextButton(
              child: Text(dialogContext.l10n.save),
              onPressed: () async {
                if (first.text.length < 4) {
                  setDialogState(() => error = dialogContext.l10n.passwordMinLength);
                  return;
                }
                if (first.text != second.text) {
                  setDialogState(() => error = dialogContext.l10n.passwordsMismatch);
                  return;
                }
                final ok = await ParentLock.setPassword(current: hasPassword ? current.text : null, newPassword: first.text);
                if (isDismissedRoute(dialogContext)) return;
                if (!ok) {
                  setDialogState(() => error = dialogContext.l10n.wrongCurrentPassword);
                  return;
                }
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        ),
      ),
    );
    await _reload();
  }
}
