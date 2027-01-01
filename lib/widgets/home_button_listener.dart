import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const homeButtonChannel = MethodChannel('me.efesser.flauncher/home');

/// Returns to the launcher's main screen when Android's Home button is pressed.
class HomeButtonListener extends StatefulWidget {
  final Widget child;

  const HomeButtonListener({Key? key, required this.child}) : super(key: key);

  static int generation = 0;

  @override
  State<HomeButtonListener> createState() => _HomeButtonListenerState();
}

class _HomeButtonListenerState extends State<HomeButtonListener> {
  @override
  void initState() {
    super.initState();
    homeButtonChannel.setMethodCallHandler((call) async {
      if (call.method != "homePressed") throw MissingPluginException();
      HomeButtonListener.generation++;
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
        Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
      }
      return null;
    });
  }

  @override
  void dispose() {
    homeButtonChannel.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A dialog dismissed by Home must not close another screen when an async action finishes.
bool isDismissedRoute(BuildContext context) {
  if (!context.mounted) return true;
  final route = ModalRoute.of(context);
  return route != null && (!route.isActive || route.isFirst);
}
