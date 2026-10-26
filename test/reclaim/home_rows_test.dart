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

import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/l10n/app_localizations_en.dart';
import 'package:flauncher/reclaim/home_rows.dart';
import 'package:flauncher/reclaim/reclaim_card.dart';
import 'package:flauncher/reclaim/reclaim_channel.dart';
import 'package:flauncher/reclaim/reclaim_settings.dart';
import 'package:flauncher/reclaim/settings_shortcuts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeChannel extends ReclaimChannel {
  final List<String> opened = [];

  @override
  Future<List<Map<String, dynamic>>> getSettingsShortcuts() async => [
        {'key': 'settings', 'action': 'android.settings.SETTINGS', 'component': ''},
        {'key': 'network', 'action': 'android.settings.WIFI_SETTINGS', 'component': ''},
        {'key': 'storage', 'action': 'android.settings.INTERNAL_STORAGE_SETTINGS', 'component': ''},
      ];

  @override
  Future<bool> openSettingsShortcut(String key) async {
    opened.add(key);
    return true;
  }
}

ReclaimHomeRow _row(String id, int order) => ReclaimHomeRow(id, order, (first) => Text('$id:$first'));

List<String> _texts(List<Widget> widgets) => [for (final w in widgets) (w as Text).data!];

void main() {
  group('ReclaimHomeRows', () {
    test('places rows before their section and the rest at the end', () {
      final rows = ReclaimHomeRows([_row('bottom', 999), _row('b', 1), _row('a', 1), _row('top', 0)]);
      final children = <Widget>[];

      expect(rows.addBefore(0, children, isFirstSection: true), isTrue);
      expect(rows.addBefore(1, children, isFirstSection: false), isTrue);
      expect(rows.addBefore(2, children, isFirstSection: false), isFalse);
      expect(rows.addRest(children, isFirstSection: false), isTrue);
      expect(rows.isEmpty, isTrue);

      // Same order keeps the listed order; only the very first row gets isFirstSection.
      expect(_texts(children), ['top:true', 'b:false', 'a:false', 'bottom:false']);
    });

    test('an order past a skipped index still lands in place', () {
      final rows = ReclaimHomeRows([_row('x', 2)]);
      final children = <Widget>[];
      rows.addBefore(0, children, isFirstSection: true);
      rows.addBefore(3, children, isFirstSection: true);
      expect(_texts(children), ['x:true']);
    });
  });

  group('ReclaimSettings', () {
    test('shortcuts row defaults on for Fire OS only', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      expect(ReclaimSettings(prefs, isFireOs: true).shortcutsRow, isTrue);
      expect(ReclaimSettings(prefs).shortcutsRow, isFalse);
      expect(ReclaimSettings(prefs).shortcutsRowOrder, ReclaimSettings.bottom);
      expect(ReclaimSettings(prefs).shortcutsRowItems, ReclaimSettings.defaultShortcutsRowItems);
    });

    test('notifies when SettingsService reloads after an import', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settingsService = SettingsService(prefs);
      final settings = ReclaimSettings(prefs, settingsService: settingsService);
      var notified = 0;
      settings.addListener(() => notified++);
      await settingsService.importSettingsMap({ReclaimSettings.shortcutsRowKey: true});
      expect(notified, greaterThan(0));
      expect(settings.shortcutsRow, isTrue);
    });
  });

  test('ReclaimShortcutsService labels and picks in platform order', () async {
    final service = ReclaimShortcutsService(channel: _FakeChannel());
    await Future<void>.delayed(Duration.zero);
    expect(service.loaded, isTrue);
    expect(service.pick(['storage', 'settings', 'missing']).map((s) => s.key), ['settings', 'storage']);
    expect(service.available.first.label(AppLocalizationsEn()), 'Settings');
  });

  testWidgets('shortcuts row shows the chosen shortcuts and opens them with OK', (tester) async {
    SharedPreferences.setMockInitialValues({
      ReclaimSettings.shortcutsRowKey: true,
      ReclaimSettings.shortcutsRowItemsKey: ['network', 'settings'],
    });
    final prefs = await SharedPreferences.getInstance();
    final channel = _FakeChannel();
    final shortcuts = ReclaimShortcutsService(channel: channel);

    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ReclaimSettings(prefs)),
        ChangeNotifierProvider.value(value: shortcuts),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(builder: (context) {
            final children = <Widget>[];
            ReclaimHomeRows.of(context).addRest(children, isFirstSection: true);
            return Column(children: children);
          }),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(ReclaimCard), findsNWidgets(2));
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Network'), findsOneWidget);
    expect(find.text('Storage'), findsNothing);

    // Settings comes first: the platform's order wins over the saved order.
    final first = tester.widget<ReclaimCard>(find.byType(ReclaimCard).first);
    expect(first.label, 'Settings');
    await tester.tap(find.text('Network'));
    await tester.pump();
    expect(channel.opened, ['network']);

    // OK on the focused card opens it too.
    Focus.of(tester.element(find.text('Settings'))).requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(channel.opened, ['network', 'settings']);
  });

  testWidgets('no rows without the fork providers', (tester) async {
    late ReclaimHomeRows rows;
    await tester.pumpWidget(Builder(builder: (context) {
      rows = ReclaimHomeRows.of(context);
      return const SizedBox();
    }));
    expect(rows.isEmpty, isTrue);
  });
}
