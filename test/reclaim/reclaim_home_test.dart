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

import 'package:flauncher/providers/launcher_state.dart';
import 'package:flauncher/reclaim/reclaim_channel.dart';
import 'package:flauncher/reclaim/reclaim_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<void> _homePressed(WidgetTester tester, {required bool alreadyHome}) async {
  const codec = StandardMethodCodec();
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'dev.nirb.reclaim/method',
    codec.encodeMethodCall(MethodCall('homePressed', {'alreadyHome': alreadyHome})),
    (_) {},
  );
  await tester.pumpAndSettle();
}

Widget _card(String id) => Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        width: 120,
        height: 60,
        child: TextButton(key: Key(id), onPressed: () {}, child: Text(id)),
      ),
    );

Widget _home([LauncherState? launcherState]) => ChangeNotifierProvider<LauncherState>.value(
    value: launcherState ?? LauncherState(),
    child: MaterialApp(
      navigatorKey: reclaimNavigatorKey,
      home: Consumer<LauncherState>(
        // Like FLauncher: the Back-button clock view replaces (unmounts) the home body.
        builder: (_, state, child) =>
            Visibility(visible: state.launcherVisible, replacement: const Text('clock'), child: child!),
        child: Scaffold(
          body: ReclaimHomeShell(
            child: SingleChildScrollView(
              key: const Key('vertical'),
              child: Column(children: [
                for (var row = 0; row < 8; row++)
                  SizedBox(
                    height: 90,
                    child: ListView(
                      key: Key('row$row'),
                      scrollDirection: Axis.horizontal,
                      children: [for (var i = 0; i < 12; i++) _card('r${row}c$i')],
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    ));

ScrollPosition _position(WidgetTester tester, String key) => tester
    .state<ScrollableState>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(Scrollable)).first)
    .position;

void main() {
  testWidgets('Home on the home screen closes dialogs, scrolls back and focuses the first card', (tester) async {
    await tester.pumpWidget(_home());
    _position(tester, 'row0').jumpTo(600);
    _position(tester, 'vertical').jumpTo(200);
    await tester.pumpAndSettle();
    Focus.of(tester.element(find.text('r4c2'))).requestFocus();
    showDialog(context: tester.element(find.text('r4c2')), builder: (_) => const AlertDialog(title: Text('panel')));
    await tester.pumpAndSettle();
    expect(find.text('panel'), findsOneWidget);

    await _homePressed(tester, alreadyHome: true);

    expect(find.text('panel'), findsNothing);
    expect(_position(tester, 'vertical').pixels, 0);
    expect(_position(tester, 'row0').pixels, 0);
    expect(Focus.of(tester.element(find.text('r0c0'))).hasPrimaryFocus, isTrue);
  });

  testWidgets('Home from another app only closes dialogs', (tester) async {
    await tester.pumpWidget(_home());
    _position(tester, 'vertical').jumpTo(200);
    await tester.pumpAndSettle();
    Focus.of(tester.element(find.text('r3c1'))).requestFocus();
    showDialog(context: tester.element(find.text('r3c1')), builder: (_) => const AlertDialog(title: Text('panel')));
    await tester.pumpAndSettle();
    final scrolled = _position(tester, 'vertical').pixels;
    expect(scrolled, greaterThan(0));

    await _homePressed(tester, alreadyHome: false);

    expect(find.text('panel'), findsNothing);
    expect(_position(tester, 'vertical').pixels, scrolled);
    expect(Focus.of(tester.element(find.text('r3c1'))).hasPrimaryFocus, isTrue);
  });

  testWidgets('Home leaves the clock view and resets the home screen', (tester) async {
    final launcherState = LauncherState();
    await tester.pumpWidget(_home(launcherState));
    launcherState.toggleLauncherVisibility();
    await tester.pumpAndSettle();
    expect(find.text('clock'), findsOneWidget);

    await _homePressed(tester, alreadyHome: true);

    expect(launcherState.launcherVisible, isTrue);
    expect(find.text('clock'), findsNothing);
    expect(Focus.of(tester.element(find.text('r0c0'))).hasPrimaryFocus, isTrue);
  });
}
