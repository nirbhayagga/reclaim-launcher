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

import 'dart:typed_data';

import 'package:flauncher/database.dart';
import 'package:flauncher/models/app.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/reclaim/amazon_apps.dart';
import 'package:flauncher/reclaim/reclaim_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mocks.dart';
import '../mocks.mocks.dart';

const _self = 'dev.nirb.reclaim.launcher';

void main() {
  test('isAmazonSystemApp matches the list and the dummy prefix only', () {
    for (final packageName in [
      'com.amazon.tv.launcher',
      'com.amazon.ftv.profilepicker',
      'com.amazon.ssm',
      'com.amazon.vizzini.ftvcds',
      'com.amazon.tv.localgallery',
      'com.amazon.ftv.screensaver',
      'com.amazon.dummy.netflix',
    ]) {
      expect(isAmazonSystemApp(packageName), isTrue, reason: packageName);
    }
    expect(isAmazonSystemApp('com.amazon.tv.settings.v2'), isFalse);
    expect(isAmazonSystemApp('com.amazon.venezia'), isFalse);
    expect(isAmazonSystemApp('com.amazon.avod'), isFalse);
    expect(isAmazonSystemApp('com.google.android.youtube.tv'), isFalse);
    expect(isAmazonSystemApp(_self), isFalse);
  });

  test('isAutoHiddenApp is the launcher itself everywhere and Amazon system apps on Fire OS', () {
    expect(isAutoHiddenApp(_self, ownPackage: _self), isTrue);
    expect(isAutoHiddenApp(_self, ownPackage: _self, fireOs: false), isTrue);
    expect(isAutoHiddenApp('com.amazon.ssm', ownPackage: _self), isTrue);
    expect(isAutoHiddenApp('com.amazon.ssm', ownPackage: _self, fireOs: false), isFalse);
    expect(isAutoHiddenApp('com.leanbitlab.ltvL', ownPackage: _self), isFalse);
  });

  test('appsToAutoHide skips hidden, seen and other apps', () {
    final apps = [
      fakeApp(packageName: 'com.amazon.tv.launcher'),
      fakeApp(packageName: 'com.amazon.tv.oobe', hidden: true),
      fakeApp(packageName: 'com.amazon.vizzini'),
      fakeApp(packageName: 'org.jellyfin.androidtv'),
      fakeApp(packageName: _self),
    ];
    final result = appsToAutoHide(apps, {'com.amazon.vizzini'}, ownPackage: _self);
    expect(result.map((app) => app.packageName), ['com.amazon.tv.launcher', _self]);
    final offFireOs = appsToAutoHide(apps, {}, ownPackage: _self, fireOs: false);
    expect(offFireOs.map((app) => app.packageName), [_self]);
  });

  group('autoHideApps', () {
    late MockAppsService appsService;
    late ReclaimSettings settings;
    late List<App> apps;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      settings = ReclaimSettings(await SharedPreferences.getInstance());
      apps = [
        fakeApp(packageName: 'com.amazon.tv.launcher'),
        fakeApp(packageName: 'com.amazon.tv.oobe', hidden: true),
        fakeApp(packageName: 'com.amazon.tv.settings.v2'),
        fakeApp(packageName: _self),
      ];
      appsService = MockAppsService();
      when(appsService.applications).thenAnswer((_) => apps);
      when(appsService.hideApplication(any)).thenAnswer((invocation) async {
        (invocation.positionalArguments[0] as App).hidden = true;
      });
    });

    test('hides once and remembers every hidden app', () async {
      expect(await autoHideApps(appsService, settings, ownPackage: _self), 2);
      verify(appsService.hideApplication(apps[0])).called(1);
      verify(appsService.hideApplication(apps[3])).called(1);
      expect(settings.amazonHiddenSeen, {'com.amazon.tv.launcher', 'com.amazon.tv.oobe', _self});

      // The user unhides them; the next launch leaves them alone.
      for (final app in apps) {
        app.hidden = false;
      }
      expect(await autoHideApps(appsService, settings, ownPackage: _self), 0);
      verifyNever(appsService.hideApplication(any));
    });

    test('hides only the launcher itself off Fire OS', () async {
      expect(await autoHideApps(appsService, settings, ownPackage: _self, fireOs: false), 1);
      expect([for (final app in apps) app.hidden], [false, true, false, true]);
      expect(settings.amazonHiddenSeen, {_self});
    });

    test('ignoreSeen hides them again', () async {
      await settings.addAmazonHiddenSeen(['com.amazon.tv.launcher', 'com.amazon.tv.oobe', _self]);
      apps[1].hidden = false;
      expect(await autoHideApps(appsService, settings, ownPackage: _self, ignoreSeen: true), 3);
      expect(apps[2].hidden, isFalse);
    });
  });

  group('AppsService package events', () {
    const home = 'com.amazon.tv.launcher';
    const jellyfin = 'org.jellyfin.androidtv';
    late MockFLauncherChannel channel;
    late MockFLauncherDatabase database;

    Map<String, dynamic> info(String packageName, String name) =>
        {'packageName': packageName, 'name': name, 'version': '1', 'sideloaded': false};

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      channel = MockFLauncherChannel();
      database = MockFLauncherDatabase();
    });

    test('keep a hidden app out of its categories when its package changes', () async {
      final category = fakeCategory(name: 'TV Apps');
      when(channel.getApplications()).thenAnswer((_) async => [info(home, 'Home'), info(jellyfin, 'Jellyfin')]);
      when(channel.getApplicationIcon(any)).thenAnswer((_) async => Uint8List(0));
      when(channel.getApplicationBanner(any)).thenAnswer((_) async => Uint8List(0));
      when(database.getApplications()).thenAnswer((_) async => [
            fakeApp(packageName: home, name: 'Home', hidden: true),
            fakeApp(packageName: jellyfin, name: 'Jellyfin'),
          ]);
      when(database.getAppsCategories()).thenAnswer((_) async => [
            AppCategory(categoryId: category.id, appPackageName: home, order: 0),
            AppCategory(categoryId: category.id, appPackageName: jellyfin, order: 1),
          ]);
      when(database.getCategories()).thenAnswer((_) async => [category]);
      when(database.getLauncherSpacers()).thenAnswer((_) async => []);
      when(database.transaction(any)).thenAnswer((invocation) => invocation.positionalArguments[0]());
      when(database.persistApps(any)).thenAnswer((_) async {});
      when(database.wasCreated).thenReturn(false);

      final appsService = AppsService(channel, database);
      while (!appsService.initialized) {
        await Future.delayed(const Duration(milliseconds: 10));
      }
      final emit = verify(channel.addAppsChangedListener(captureAny)).captured.single
          as void Function(Map<String, dynamic>);
      List<String> shown() => [for (final app in appsService.categories.single.applications) app.name];
      expect(shown(), ['Jellyfin']);

      // Fire OS reports changes to its own packages often, sometimes under another activity label.
      emit({'action': 'PACKAGE_CHANGED', 'activityInfo': info(home, 'AmazonSettings')});
      emit({'action': 'PACKAGES_AVAILABLE', 'activitiesInfo': [info(home, 'Home'), info(jellyfin, 'Jellyfin 2')]});
      await pumpEventQueue();

      expect(shown(), ['Jellyfin 2']);
      expect(appsService.getApp(home)!.hidden, isTrue);
    });
  });
}
