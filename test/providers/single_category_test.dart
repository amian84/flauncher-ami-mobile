import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flauncher/database.dart';
import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _Channel extends FLauncherChannel {
  final List<Map<String, dynamic>> installed = [];
  void Function(Map<dynamic, dynamic>)? listener;

  Map<String, dynamic> info(String packageName) => {
        "packageName": packageName,
        "name": packageName,
        "version": "1",
        "banner": null,
        "icon": null,
        "sideloaded": true,
      };

  void add(String packageName) => installed.add(info(packageName));

  Future<void> emitAdded(String packageName) async {
    add(packageName);
    listener!({"action": "PACKAGE_ADDED", "activitiyInfo": info(packageName)});
    await Future<void>.delayed(Duration(milliseconds: 30));
  }

  @override
  Future<List<dynamic>> getApplications() async => installed;

  @override
  Future<bool> applicationExists(String packageName) async =>
      installed.any((app) => app["packageName"] == packageName);

  @override
  void addAppsChangedListener(void Function(Map<dynamic, dynamic>) listener) {
    this.listener = listener;
  }
}

void main() {
  late FLauncherDatabase database;
  late _Channel channel;

  setUp(() {
    database = FLauncherDatabase.inMemory();
    channel = _Channel();
  });

  tearDown(() async {
    await database.close();
  });

  Future<AppsService> start() async {
    final service = AppsService(channel, database);
    for (var i = 0; i < 200 && !service.initialized; i++) {
      await Future<void>.delayed(Duration(milliseconds: 5));
    }
    expect(service.initialized, isTrue);
    return service;
  }

  Future<Category> category(String name) async =>
      (await database.select(database.categories).get()).firstWhere((c) => c.name == name);

  Future<App> app(String packageName) async =>
      (await database.listApplications()).firstWhere((a) => a.packageName == packageName);

  Future<List<String>> memberships(String packageName) async {
    final categories = await database.select(database.categories).get();
    final names = {for (final c in categories) c.id: c.name};
    final rows = await database.select(database.appsCategories).get();
    return rows.where((r) => r.appPackageName == packageName).map((r) => names[r.categoryId]!).toList();
  }

  Future<int> addCategory(String name, int order) =>
      database.into(database.categories).insert(CategoriesCompanion.insert(name: name, order: order));

  Future<void> link(int categoryId, String packageName) => database.insertAppsCategories([
        AppsCategoriesCompanion.insert(categoryId: categoryId, appPackageName: packageName, order: 0),
      ]);

  test("new and uncategorized apps go to the default category", () async {
    channel.add("first");
    final service = await start();
    expect(await memberships("first"), ["Apps"]);

    await channel.emitAdded("second");
    for (var i = 0; i < 200 && (await memberships("second")).isEmpty; i++) {
      await Future<void>.delayed(Duration(milliseconds: 10));
    }
    expect(await memberships("second"), ["Apps"]);

    channel.add("third");
    await database.persistApps([AppsCompanion.insert(packageName: "third", name: "third", version: "1")]);
    service.dispose();
    await start();
    expect(await memberships("third"), ["Apps"]);

    channel.add("installed.while.closed");
    await start();
    expect(await memberships("installed.while.closed"), ["Apps"]);

    final defaults = (await database.select(database.categories).get()).where((c) => c.name == "Apps");
    expect(defaults.length, 1);
    expect(defaults.single.type, CategoryType.grid);
    expect(defaults.single.columnsCount, 3);
  });

  test("startup migration keeps one category and prefers a custom category", () async {
    channel.add("duplicate");
    channel.add("hidden");
    channel.add("single");
    await database.persistApps([
      AppsCompanion.insert(packageName: "duplicate", name: "duplicate", version: "1"),
      AppsCompanion.insert(packageName: "hidden", name: "hidden", version: "1", hidden: Value(true)),
      AppsCompanion.insert(packageName: "single", name: "single", version: "1"),
    ]);
    final games = await addCategory("Games", 0);
    final videos = await addCategory("Videos", 1);
    final defaults = await addCategory("Apps", 2);
    await link(defaults, "duplicate");
    await link(videos, "duplicate");
    await link(games, "duplicate");
    await link(defaults, "hidden");
    await link(videos, "hidden");
    await link(videos, "single");

    final service = await start();
    expect(await memberships("duplicate"), ["Games"]);
    expect(await memberships("hidden"), ["Videos"]);
    expect(await memberships("single"), ["Videos"]);

    await database.normalizeCategories();
    expect((await database.select(database.appsCategories).get()).length, 3);

    channel.listener!({"action": "PACKAGE_CHANGED", "activitiyInfo": channel.info("single")});
    await Future<void>.delayed(Duration(milliseconds: 30));
    expect(await memberships("single"), ["Videos"]);
    service.dispose();
  });

  test("moving, removing and deleting categories keeps a single membership", () async {
    channel.add("one");
    final service = await start();
    await service.addCategory("Games");
    await service.addCategory("Videos");

    await service.addToCategory(await app("one"), await category("Games"));
    expect(await memberships("one"), ["Games"]);

    await service.addToCategory(await app("one"), await category("Videos"));
    expect(await memberships("one"), ["Videos"]);

    await service.addToCategory(await app("one"), await category("Videos"));
    expect(await memberships("one"), ["Videos"]);

    await service.removeFromCategory(await app("one"), await category("Videos"));
    expect(await memberships("one"), ["Apps"]);

    await service.addToCategory(await app("one"), await category("Games"));
    await service.deleteCategory(await category("Games"));
    expect(await memberships("one"), ["Apps"]);

    await service.deleteCategory(await category("Apps"));
    expect(await memberships("one"), ["Apps"]);
    expect((await category("Apps")).name, "Apps");
  });
}
