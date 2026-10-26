/*
 * Reclaim Launcher
 * Copyright (C) 2026  Nirbhay Aggarwal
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

import 'dart:convert';
import 'dart:io';

import 'package:flauncher/database.dart';
import 'package:flauncher/models/category.dart';
import 'package:flauncher/providers/backup_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/reclaim/provision_service.dart';
import 'package:flauncher/reclaim/reclaim_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import '../mocks.mocks.dart';

Map<String, dynamic> _current() => {
      "version": 1,
      "apps": [
        {"packageName": "com.tv.app", "name": "TV App", "version": "1", "hidden": false, "lastLaunchedAt": null},
        {"packageName": "com.amazon.tv.launcher", "name": "Home", "version": "6", "hidden": true, "lastLaunchedAt": null},
        {"packageName": "org.jellyfin.androidtv", "name": "Jellyfin", "version": "0.19", "hidden": false, "lastLaunchedAt": 5},
      ],
      "categories": [
        {"id": 1, "name": "TV Apps", "sort": 0, "type": 1, "rowHeight": 110, "columnsCount": 6, "order": 0},
      ],
      "appsCategories": [
        {"categoryId": 1, "appPackageName": "com.tv.app", "order": 0},
        {"categoryId": 1, "appPackageName": "org.jellyfin.androidtv", "order": 1},
      ],
      "spacers": [],
    };

void main() {
  group('normalize', () {
    test('without categories keeps the layout and only changes the named apps', () {
      final warnings = <String>[];
      final out = ProvisionService.normalize({
        "version": 1,
        "settings": {"show_category_titles": false, "reclaim_input_names": ["HDMI 1=Apple TV"]},
        "apps": [
          {"packageName": "com.tv.app", "hidden": true},
          {"packageName": "com.not.installed", "hidden": true},
        ],
      }, _current(), warnings: warnings);

      expect(out["categories"], _current()["categories"]);
      expect(out["appsCategories"], _current()["appsCategories"]);
      final apps = {for (final a in out["apps"] as List) a["packageName"]: a};
      expect(apps.keys, unorderedEquals(["com.tv.app", "com.amazon.tv.launcher", "org.jellyfin.androidtv"]));
      expect(apps["com.tv.app"]["hidden"], isTrue);
      expect(apps["com.tv.app"]["name"], "TV App");
      expect(apps["org.jellyfin.androidtv"]["lastLaunchedAt"], 5);
      expect(out["settings"], {"show_category_titles": false, "reclaim_input_names": ["HDMI 1=Apple TV"]});
      expect(warnings.single, contains("com.not.installed"));
    });

    test('with categories replaces the layout and accepts the hand-written shorthands', () {
      final warnings = <String>[];
      final out = ProvisionService.normalize({
        "categories": [
          {"name": "Favorites", "type": "row", "apps": ["org.jellyfin.androidtv", "com.disney.disneyplus"]},
          {"name": "All", "type": "GRID", "sort": "alphabetical", "columnsCount": 5},
        ],
        "appsCategories": [
          {"category": "all", "appPackageName": "com.tv.app"},
          {"category": "Favorites", "appPackageName": "org.jellyfin.androidtv"},
          {"category": "Nope", "appPackageName": "com.tv.app"},
        ],
        "spacers": [
          {"height": 24},
        ],
      }, _current(), warnings: warnings);

      final categories = out["categories"] as List;
      expect(categories, [
        {"id": 1, "name": "Favorites", "sort": CategorySort.manual.index, "type": CategoryType.row.index,
          "rowHeight": 110, "columnsCount": 6, "order": 0},
        {"id": 2, "name": "All", "sort": CategorySort.alphabetical.index, "type": CategoryType.grid.index,
          "rowHeight": 110, "columnsCount": 5, "order": 1},
      ]);
      expect(out["appsCategories"], [
        {"categoryId": 1, "appPackageName": "org.jellyfin.androidtv", "order": 0},
        {"categoryId": 1, "appPackageName": "com.disney.disneyplus", "order": 1},
        {"categoryId": 2, "appPackageName": "com.tv.app", "order": 0},
      ]);
      expect(out["spacers"], [
        {"id": 1, "height": 24, "order": 2},
      ]);
      final apps = {for (final a in out["apps"] as List) a["packageName"]: a};
      // Referenced apps exist so the foreign keys hold; the hidden launcher stays hidden.
      expect(apps.keys, unorderedEquals(
          ["org.jellyfin.androidtv", "com.disney.disneyplus", "com.tv.app", "com.amazon.tv.launcher"]));
      expect(apps["com.disney.disneyplus"]["name"], "com.disney.disneyplus");
      expect(apps["com.amazon.tv.launcher"]["hidden"], isTrue);
      expect(warnings.single, contains("no known category"));
    });

    test('keeps explicit ids and avoids clashing with them', () {
      final out = ProvisionService.normalize({
        "categories": [
          {"name": "A"},
          {"id": 1, "name": "B"},
        ],
      }, _current());

      expect((out["categories"] as List).map((c) => c["id"]), [2, 1]);
    });

    test('rejects other versions', () {
      expect(() => ProvisionService.normalize({"version": 2}, _current()), throwsFormatException);
    });

    test('converts settings to the type of the preference, or drops them', () {
      final warnings = <String>[];
      final out = ProvisionService.normalize({
        "settings": {
          "reclaim_shortcuts_row_order": "1",
          "reclaim_shortcuts_row": "true",
          "reclaim_inputs_row": 0,
          "reclaim_input_names": "HDMI 1=Apple TV",
          "reclaim_input_switch_method": 3,
          "some_double": 2,
          "reclaim_inputs_row_order": "top",
          "reclaim_inputs_hidden": 7,
          "unknown_key": "kept as is",
        },
      }, _current(), warnings: warnings, settingTypes: {...ReclaimSettings.defaults, "some_double": 1.5});

      expect(out["settings"], {
        "reclaim_shortcuts_row_order": 1,
        "reclaim_shortcuts_row": true,
        "reclaim_inputs_row": false,
        "reclaim_input_names": ["HDMI 1=Apple TV"],
        "reclaim_input_switch_method": "3",
        "some_double": 2.0,
        "unknown_key": "kept as is",
      });
      expect(out["settings"]["some_double"], isA<double>());
      expect(warnings, [
        contains("reclaim_inputs_row_order: not a whole number"),
        contains("reclaim_inputs_hidden: not a list of strings"),
      ]);
    });

    test('gives spacers without an id, or with a repeated one, the next free id', () {
      final out = ProvisionService.normalize({
        "categories": [{"name": "A"}],
        "spacers": [
          {"id": 2, "height": 10},
          {"id": 2, "height": 20},
          {"height": 30},
          {"id": 1, "height": 40},
        ],
      }, _current());

      expect((out["spacers"] as List).map((s) => s["id"]), [2, 1, 3, 4]);
    });
  });

  group('importFile', () {
    late FLauncherDatabase database;
    late SharedPreferences prefs;
    late Directory dir;

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferencesStorePlatform.instance = InMemorySharedPreferencesStore.empty();
      SharedPreferences.resetStatic();
      prefs = await SharedPreferences.getInstance();
      database = FLauncherDatabase.inMemory();
      dir = await Directory.systemTemp.createTemp('reclaim_provision');
      ProvisionService.appDirectoryProvider = () async => dir;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => dir.path,
      );
      await database.persistApps([
        AppsCompanion.insert(packageName: "com.tv.app", name: "TV App", version: "1"),
        AppsCompanion.insert(packageName: "com.amazon.tv.launcher", name: "Home", version: "6"),
      ]);
      final id = await database.insertCategory(CategoriesCompanion.insert(name: "TV Apps", order: 0));
      await database.insertAppsCategories([
        AppsCategoriesCompanion.insert(categoryId: id, appPackageName: "com.tv.app", order: 0),
      ]);
    });

    tearDown(() async {
      await database.close();
      await dir.delete(recursive: true);
    });

    test('applies hidden apps, settings and the wallpaper, then marks the import done', () async {
      await File('${dir.path}/wall.jpg').writeAsBytes([1, 2, 3]);
      final file = File('${dir.path}/provision.json');
      await file.writeAsString(json.encode({
        "version": 1,
        "settings": {"show_category_titles": false},
        "apps": [
          {"packageName": "com.amazon.tv.launcher", "hidden": true},
        ],
        "wallpaper": "wall.jpg",
      }));
      final service = ProvisionService(database, BackupService(database, prefs), prefs);
      final wallpaperService = MockWallpaperService();
      when(wallpaperService.setWallpaperFromFile(any, day: anyNamed('day'), night: anyNamed('night')))
          .thenAnswer((_) async {});
      expect(service.alreadyImported, isFalse);

      final result = await service.importFile(file: file, wallpaperService: wallpaperService);

      final apps = {for (final a in await database.getApplications()) a.packageName: a};
      expect(apps["com.amazon.tv.launcher"]!.hidden, isTrue);
      expect(apps["com.tv.app"]!.hidden, isFalse);
      expect((await database.getCategories()).single.name, "TV Apps");
      expect((await database.getAppsCategories()).single.appPackageName, "com.tv.app");
      expect(prefs.getBool("show_category_titles"), isFalse);
      final captured = verify(wallpaperService.setWallpaperFromFile(captureAny, day: false, night: false)).captured;
      expect((captured.single as File).path, '${dir.path}/wall.jpg');
      expect(result.wallpapers, ["wallpaper"]);
      expect(result.layoutReplaced, isFalse);
      expect(service.alreadyImported, isTrue);
    });

    test('replaces the layout when the file has categories', () async {
      final file = File('${dir.path}/provision.json');
      await file.writeAsString(json.encode({
        "categories": [
          {"name": "Favorites", "apps": ["com.tv.app"]},
        ],
      }));
      final service = ProvisionService(database, BackupService(database, prefs), prefs);

      final result = await service.importFile(file: file);

      expect((await database.getCategories()).map((c) => c.name), ["Favorites"]);
      final links = await database.getAppsCategories();
      expect(links.single.appPackageName, "com.tv.app");
      // Not mentioned and visible: left for the launcher to sort in like a new install.
      expect((await database.getApplications()).map((a) => a.packageName), ["com.tv.app"]);
      expect(result.layoutReplaced, isTrue);
    });

    test('writes no settings when the layout import fails', () async {
      final file = File('${dir.path}/provision.json');
      await file.writeAsString(json.encode({
        "settings": {"show_category_titles": false},
        "categories": [{"name": "Favorites"}],
      }));
      final service = ProvisionService(database, _FailingBackupService(database, prefs), prefs);

      await expectLater(service.importFile(file: file), throwsStateError);

      expect(prefs.containsKey("show_category_titles"), isFalse);
      expect(service.alreadyImported, isFalse);
    });

    test('finds the file in the launcher folder without storage access, and notices changes', () async {
      final service = ProvisionService(database, BackupService(database, prefs), prefs);
      expect(await ProvisionService.locate(storageGranted: false), isNull);

      final file = File('${dir.path}/provision.json');
      await file.writeAsString('{}');
      expect((await ProvisionService.locate(storageGranted: false))?.path, file.path);
      expect(await service.isNew(file), isTrue);

      await service.markTried(file);
      expect(await service.isNew(file), isFalse);

      await file.writeAsString('{"version": 1}');
      expect(await service.isNew(file), isTrue);
    });
  });
}

class _FailingBackupService extends BackupService {
  _FailingBackupService(super.database, super.prefs);

  @override
  Future<void> importBackup([File? file, SettingsService? settingsService]) async {
    throw StateError('database is busy');
  }
}
