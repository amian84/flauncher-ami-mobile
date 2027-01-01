/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 */

import 'package:flauncher/widgets/parent_lock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
          Text("Control parental", style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
          Divider(),
          ListTile(
            dense: true,
            leading: Icon(status.hasPassword ? Icons.lock_outline : Icons.lock_open),
            title: Text(status.hasPassword ? "Contraseña configurada" : "Sin contraseña"),
            subtitle: Text(status.hasPassword
                ? "Play Store, Ajustes y estos ajustes piden la contraseña."
                : "Crea una contraseña para activar el bloqueo."),
            trailing: Icon(Icons.edit),
            onTap: () => _changePassword(status.hasPassword),
          ),
          ListTile(
            dense: true,
            leading: Icon(Icons.timer_outlined),
            title: Text("Tiempo de desbloqueo (segundos)"),
            subtitle: Text(status.unlockSeconds == 0
                ? "0 segundos: pide la contraseña cada vez que se abre la aplicación."
                : "${status.unlockSeconds} segundos desde que se introduce la contraseña."),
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
            title: Text("Bloqueo al abrir apps"),
            subtitle: Text(status.accessibilityEnabled
                ? "Servicio de accesibilidad activo."
                : "Activa 'Ami Launcher Móvil: bloqueo parental' en Accesibilidad para bloquear Play Store y Ajustes aunque se abran desde otra app."),
            onTap: () => ParentLock.openAccessibilitySettings(),
          ),
          ListTile(
            dense: true,
            leading: Icon(Icons.battery_saver_outlined),
            title: Text("Sin optimización de batería"),
            subtitle: Text(status.ignoringBatteryOptimizations
                ? "La batería no limita el launcher."
                : "Permite que el launcher no se cierre por ahorro de batería."),
            onTap: () => ParentLock.openBatterySettings(),
          ),
          ListTile(
            dense: true,
            leading: Icon(Icons.play_circle_outline),
            title: Text("Inicio automático (MIUI)"),
            subtitle: Text("Activa el inicio automático para que el bloqueo siga funcionando."),
            onTap: () => ParentLock.openAutostartSettings(),
          ),
          Divider(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text("Aplicaciones bloqueadas", style: Theme.of(context).textTheme.titleMedium),
          ),
          if (!status.hasPassword)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text("El bloqueo empieza cuando haya una contraseña.", style: Theme.of(context).textTheme.bodySmall),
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
                  () => error = "Introduce un número entero entre 0 y 86400");
              return;
            }
            final ok = await ParentLock.setUnlockSeconds(seconds);
            if (!dialogContext.mounted) return;
            if (!ok) {
              setDialogState(() => error = "No se pudo guardar");
              return;
            }
            Navigator.of(dialogContext).pop();
          }

          return AlertDialog(
            title: Text("Tiempo de desbloqueo (segundos)"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      "Cada aplicación queda desbloqueada durante los segundos indicados desde que se introduce la contraseña, aunque salgas de ella. Con 0 se pide la contraseña cada vez que se abre."),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 5,
                    decoration: InputDecoration(
                        labelText: "Segundos (0-86400)", errorText: error),
                    onSubmitted: (_) => save(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text("Cancelar")),
              TextButton(onPressed: save, child: Text("Guardar")),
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
          title: Text(hasPassword ? "Cambiar contraseña" : "Crear contraseña"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasPassword)
                TextField(
                  controller: current,
                  obscureText: true,
                  decoration: InputDecoration(labelText: "Contraseña actual"),
                ),
              TextField(
                controller: first,
                obscureText: true,
                decoration: InputDecoration(labelText: "Nueva contraseña"),
              ),
              TextField(
                controller: second,
                obscureText: true,
                decoration: InputDecoration(labelText: "Repite la contraseña", errorText: error),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text("Cancelar")),
            TextButton(
              child: Text("Guardar"),
              onPressed: () async {
                if (first.text.length < 4) {
                  setDialogState(() => error = "Usa al menos 4 caracteres");
                  return;
                }
                if (first.text != second.text) {
                  setDialogState(() => error = "Las contraseñas no coinciden");
                  return;
                }
                final ok = await ParentLock.setPassword(current: hasPassword ? current.text : null, newPassword: first.text);
                if (!ok) {
                  setDialogState(() => error = "Contraseña actual incorrecta");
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
