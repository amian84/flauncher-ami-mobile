import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/home_button_listener.dart';
import 'package:flauncher/widgets/parent_lock.dart';
import 'package:flauncher/widgets/settings/settings_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const methodChannel = MethodChannel("me.efesser.flauncher/method");

  Future<void> pressHome(WidgetTester tester) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      homeButtonChannel.name,
      const StandardMethodCodec().encodeMethodCall(const MethodCall("homePressed")),
      (_) {},
    );
    await tester.pumpAndSettle();
  }

  late SettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsService(await SharedPreferences.getInstance());
  });

  Widget app() => ChangeNotifierProvider<SettingsService>.value(
        value: settings,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaleFactor: 0.5),
            child: child!,
          ),
        home: HomeButtonListener(
          child: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  Text("Home screen"),
                  TextButton(
                    onPressed: () => openLauncherSettings(context),
                    child: Text("Open settings"),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => Scaffold(
                        body: TextButton(
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            builder: (_) => Text("Bottom sheet"),
                          ),
                          child: Text("Show bottom sheet"),
                        ),
                      ),
                    )),
                    child: Text("Open page"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ));

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance!.defaultBinaryMessenger
        .setMockMethodCallHandler(methodChannel, null);
  });

  testWidgets("home closes pages and bottom sheets and can be pressed on home", (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text("Open page"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Show bottom sheet"));
    await tester.pumpAndSettle();
    expect(find.text("Bottom sheet"), findsOneWidget);

    await pressHome(tester);
    expect(find.text("Home screen"), findsOneWidget);
    expect(find.text("Bottom sheet"), findsNothing);
    expect(find.text("Show bottom sheet"), findsNothing);

    await pressHome(tester);
    expect(find.text("Home screen"), findsOneWidget);
  });

  testWidgets("home closes the parent password prompt without opening settings", (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(methodChannel, (call) async {
      if (call.method == "parentLockStatus") return {"hasPassword": true};
      if (call.method == "verifyParentPassword") return call.arguments == "1234";
      return null;
    });
    await tester.pumpWidget(app());
    await tester.tap(find.text("Open settings"));
    await tester.pumpAndSettle();
    expect(find.text("Parent password"), findsOneWidget);

    await pressHome(tester);
    expect(find.text("Parent password"), findsNothing);
    expect(find.text("Home screen"), findsOneWidget);

    await tester.tap(find.text("Open settings"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), "1234");
    await tester.tap(find.text("Enter"));
    await tester.pump();
    await tester.pump(Duration(milliseconds: 500));
    expect(find.byType(SettingsPanel), findsOneWidget);

    await pressHome(tester);
    expect(find.byType(SettingsPanel), findsNothing);
    expect(find.text("Home screen"), findsOneWidget);
  });
}
