import 'package:flauncher/models/app.dart';
import 'package:flauncher/reclaim/amazon_apps.dart';
import 'package:flauncher/reclaim/reclaim_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mocks.dart';
import '../mocks.mocks.dart';

void main() {
  test('isAmazonSystemApp matches the list and the dummy prefix only', () {
    expect(isAmazonSystemApp('com.amazon.tv.launcher'), isTrue);
    expect(isAmazonSystemApp('com.amazon.dummy.netflix'), isTrue);
    expect(isAmazonSystemApp('com.amazon.tv.settings.v2'), isFalse);
    expect(isAmazonSystemApp('com.amazon.venezia'), isFalse);
    expect(isAmazonSystemApp('com.amazon.avod'), isFalse);
    expect(isAmazonSystemApp('com.google.android.youtube.tv'), isFalse);
  });

  test('amazonAppsToHide skips hidden, seen and non-Amazon apps', () {
    final apps = [
      fakeApp(packageName: 'com.amazon.tv.launcher'),
      fakeApp(packageName: 'com.amazon.tv.oobe', hidden: true),
      fakeApp(packageName: 'com.amazon.vizzini'),
      fakeApp(packageName: 'org.jellyfin.androidtv'),
    ];
    final result = amazonAppsToHide(apps, {'com.amazon.vizzini'});
    expect(result.map((app) => app.packageName), ['com.amazon.tv.launcher']);
  });

  group('hideAmazonSystemApps', () {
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
      ];
      appsService = MockAppsService();
      when(appsService.applications).thenAnswer((_) => apps);
      when(appsService.hideApplication(any)).thenAnswer((invocation) async {
        (invocation.positionalArguments[0] as App).hidden = true;
      });
    });

    test('hides once and remembers every hidden Amazon app', () async {
      expect(await hideAmazonSystemApps(appsService, settings), 1);
      verify(appsService.hideApplication(apps[0])).called(1);
      expect(settings.amazonHiddenSeen, {'com.amazon.tv.launcher', 'com.amazon.tv.oobe'});

      // The user unhides both; the next launch leaves them alone.
      apps[0].hidden = false;
      apps[1].hidden = false;
      expect(await hideAmazonSystemApps(appsService, settings), 0);
      verifyNever(appsService.hideApplication(any));
    });

    test('ignoreSeen hides them again', () async {
      await settings.addAmazonHiddenSeen(['com.amazon.tv.launcher', 'com.amazon.tv.oobe']);
      apps[1].hidden = false;
      expect(await hideAmazonSystemApps(appsService, settings, ignoreSeen: true), 2);
      expect(apps[2].hidden, isFalse);
    });
  });
}
