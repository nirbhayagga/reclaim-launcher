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

import 'dart:io';

import 'package:flauncher/l10n/app_localizations_en.dart';
import 'package:flauncher/reclaim/home_rows.dart';
import 'package:flauncher/reclaim/inputs.dart';
import 'package:flauncher/reclaim/reclaim_card.dart';
import 'package:flauncher/reclaim/reclaim_channel.dart';
import 'package:flauncher/reclaim/reclaim_settings.dart';
import 'package:flauncher/reclaim/reclaim_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _hdmi1 = 'com.example.tv/.HdmiService/HW1';
const _hdmi2 = 'com.example.tv/.HdmiService/HW2';
const _hdmi10 = 'com.example.tv/.HdmiService/HW10';

final _platformInputs = [
  {'id': _hdmi10, 'type': 1007, 'label': 'HDMI 10', 'customLabel': '', 'parentId': '', 'hidden': false},
  {'id': _hdmi2, 'type': 1007, 'label': 'HDMI 2', 'customLabel': 'Console', 'parentId': '', 'hidden': false},
  {'id': _hdmi1, 'type': 1007, 'label': 'HDMI 1', 'customLabel': '', 'parentId': '', 'hidden': false, 'state': 'standby'},
  {'id': 'cec/HDMI1/4', 'type': 1007, 'label': 'Blu-ray', 'customLabel': '', 'parentId': _hdmi1, 'hidden': false},
  {'id': 'composite', 'type': 1001, 'label': 'AV', 'customLabel': '', 'parentId': '', 'hidden': true},
];

const _hdmi3 = 'com.example.tv/.HdmiService/HW3';
final _hdmi3Map = {'id': _hdmi3, 'type': 1007, 'label': 'HDMI 3', 'customLabel': '', 'parentId': '', 'hidden': false, 'state': 'disconnected'};

class _FakeChannel extends ReclaimChannel {
  final List<(String, String?, String?)> switched = [];
  List<Map<String, dynamic>> inputs = _platformInputs;
  int reads = 0;

  @override
  Future<List<Map<String, dynamic>>> getInputs() async {
    reads++;
    return inputs;
  }

  @override
  Future<String?> switchInput(String id, {String? method, String? name}) async {
    switched.add((id, method, name));
    return 'amazon_player';
  }
}

/// The string array [name] in ReclaimInputs.java.
List<String> _javaStrategies(String name) {
  final source = File('android/app/src/main/java/com/leanbitlab/ltvL/reclaim/ReclaimInputs.java').readAsStringSync();
  final array = RegExp('String\\[\\] $name = \\{([^}]*)\\}').firstMatch(source)!;
  return [for (final m in RegExp(r'"([^"]+)"').allMatches(array[1]!)) m[1]!];
}

void main() {
  final inputs = [for (final map in _platformInputs) TvInput.fromMap(map)];

  test('naturalCompare orders numbers by value', () {
    final labels = ['HDMI 10', 'HDMI 2', 'hdmi 1', 'AV'];
    labels.sort(naturalCompare);
    expect(labels, ['AV', 'hdmi 1', 'HDMI 2', 'HDMI 10']);
  });

  test('inputEntries lists ports in order with names and CEC devices', () {
    final entries = inputEntries(inputs, names: {_hdmi10: 'Projector'});
    expect(entries.map((e) => e.input.id), [_hdmi1, _hdmi2, _hdmi10]);
    expect(entries.map((e) => e.name), ['HDMI 1', 'Console', 'Projector']);
    expect(entries.first.device, 'Blu-ray');
  });

  test('inputEntries leaves out inputs hidden here or in the TV settings', () {
    final entries = inputEntries(inputs, hidden: {_hdmi2});
    expect(entries.map((e) => e.input.id), [_hdmi1, _hdmi10]);
  });

  test('cards show the port state: standby in the subtitle, disconnected dimmed', () {
    final entries = inputEntries([...inputs, TvInput.fromMap(_hdmi3Map)]);
    final byId = {for (final e in entries) e.input.id: e};
    expect(byId[_hdmi1]!.subtitle(), 'Blu-ray · Standby');
    expect(byId[_hdmi1]!.dimmed, isFalse);
    expect(byId[_hdmi3]!.subtitle(), '');
    expect(byId[_hdmi3]!.dimmed, isTrue);
    expect(byId[_hdmi2]!.subtitle(), '');
    expect(byId[_hdmi2]!.dimmed, isFalse);
  });

  test('ReclaimInputsService reloads when the platform reports a change, and once per burst', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final channel = _FakeChannel();
    final service = ReclaimInputsService(channel: channel);
    await Future<void>.delayed(Duration.zero);
    expect(service.inputs.length, 5);
    expect(channel.reads, 1);

    channel.inputs = [..._platformInputs, _hdmi3Map];
    const codec = StandardMethodCodec();
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
        'dev.nirb.reclaim/method', codec.encodeMethodCall(const MethodCall('inputsChanged')), (_) {});
    await Future<void>.delayed(Duration.zero);
    expect(service.inputs.map((i) => i.id), contains(_hdmi3));
    expect(channel.reads, 2);

    // Two refreshes at once read once.
    await Future.wait([service.refresh(), service.refresh()]);
    expect(channel.reads, 3);
    service.dispose();
  });

  test('a repeat press right after a switch does not switch again', () async {
    final channel = _FakeChannel();
    final service = ReclaimInputsService(channel: channel, listen: false);
    final input = TvInput.fromMap(_platformInputs[2]);
    expect(await service.switchTo(input, name: 'TV box'), 'amazon_player');
    expect(await service.switchTo(input, name: 'TV box'), 'pending');
    expect(await service.switchTo(TvInput.fromMap(_platformInputs[1])), 'amazon_player');
    expect(channel.switched.length, 2);
  });

  group('switching strategies', () {
    test('auto tries the Fire OS player, tunenow and the standard intent, then the built-in player', () {
      expect(ReclaimSettings.inputSwitchAutoChain, ['amazon_player', 'tunenow', 'passthrough', 'tvview']);
      expect(ReclaimSettings.inputSwitchMethods.first, 'auto');
      expect(ReclaimSettings.inputSwitchMethods, containsAll(ReclaimSettings.inputSwitchAutoChain));
    });

    test('match ReclaimInputs.java', () {
      expect(_javaStrategies('AUTO_CHAIN'), ReclaimSettings.inputSwitchAutoChain);
      expect(['auto', ..._javaStrategies('STRATEGIES')], ReclaimSettings.inputSwitchMethods);
    });

    test('the built-in player can be forced', () async {
      SharedPreferences.setMockInitialValues({ReclaimSettings.inputSwitchMethodKey: 'tvview'});
      final settings = ReclaimSettings(await SharedPreferences.getInstance(), isFireOs: true);
      expect(settings.inputSwitchMethod, 'tvview');
      await settings.setInputSwitchMethod('auto');
      expect(settings.inputSwitchMethod, 'auto');
    });

    test('every method has a label, and auto describes its order', () {
      final l = AppLocalizationsEn();
      for (final method in ReclaimSettings.inputSwitchMethods.skip(1)) {
        expect(inputSwitchMethodLabel(method, l), isNot('Automatic'), reason: method);
      }
      expect(inputSwitchMethodLabel('tvview', l), 'Built-in player');
      expect(inputSwitchMethodDescription('auto', l),
          'Fire OS input player → tvinput://tunenow → Standard intent → Built-in player');
    });
  });

  group('ReclaimSettings inputs', () {
    late ReclaimSettings settings;

    setUp(() async {
      SharedPreferences.setMockInitialValues({ReclaimSettings.inputSwitchMethodKey: 'bogus'});
      settings = ReclaimSettings(await SharedPreferences.getInstance(), isFireOs: true);
    });

    test('defaults', () {
      expect(settings.inputsRow, isTrue);
      expect(settings.inputsRowOrder, ReclaimSettings.bottom);
      expect(settings.inputSwitchMethod, 'auto');
    });

    test('names survive "=" and clear when empty', () async {
      await settings.setInputName(_hdmi1, ' A=B ');
      await settings.setInputName(_hdmi2, 'Console');
      expect(settings.inputNames, {_hdmi1: 'A=B', _hdmi2: 'Console'});
      await settings.setInputName(_hdmi1, '');
      expect(settings.inputNames, {_hdmi2: 'Console'});
    });

    test('hidden inputs toggle', () async {
      await settings.setInputHidden(_hdmi1, true);
      expect(settings.hiddenInputs, {_hdmi1});
      await settings.setInputHidden(_hdmi1, false);
      expect(settings.hiddenInputs, isEmpty);
    });
  });

  test('ReclaimChannel.switchInput sends id, method and name and returns the strategy', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    MethodCall? call;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('dev.nirb.reclaim/method'), (c) async {
      call = c;
      return {'ok': true, 'strategy': 'tvview'};
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('dev.nirb.reclaim/method'), null));

    expect(await ReclaimChannel.instance.switchInput(_hdmi1, method: 'auto', name: 'Cable box'), 'tvview');
    expect(call!.method, 'switchInput');
    expect(call!.arguments, {'id': _hdmi1, 'method': 'auto', 'name': 'Cable box'});
  });

  testWidgets('inputs row switches with the saved method and the card name', (tester) async {
    SharedPreferences.setMockInitialValues({
      ReclaimSettings.inputsRowKey: true,
      ReclaimSettings.inputSwitchMethodKey: 'tunenow',
      ReclaimSettings.inputNamesKey: ['$_hdmi1=Cable box'],
    });
    final prefs = await SharedPreferences.getInstance();
    final channel = _FakeChannel();

    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ReclaimSettings(prefs)),
        ChangeNotifierProvider(create: (_) => ReclaimInputsService(channel: channel)),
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

    expect(find.byKey(const Key('reclaim_inputs_row')), findsOneWidget);
    expect(find.byType(ReclaimCard), findsNWidgets(3));
    expect(find.text('Cable box'), findsOneWidget);
    expect(find.text('Blu-ray · Standby'), findsOneWidget);

    await tester.tap(find.text('Console'));
    await tester.pump();
    expect(channel.switched, [(_hdmi2, 'tunenow', 'Console')]);
  });

  testWidgets('no inputs row without inputs', (tester) async {
    SharedPreferences.setMockInitialValues({ReclaimSettings.inputsRowKey: true});
    final prefs = await SharedPreferences.getInstance();
    late ReclaimHomeRows rows;
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ReclaimSettings(prefs)),
        ChangeNotifierProvider(create: (_) => ReclaimInputsService(channel: ReclaimChannel())),
      ],
      child: Builder(builder: (context) {
        rows = ReclaimHomeRows.of(context);
        return const SizedBox();
      }),
    ));
    await tester.pumpAndSettle();
    expect(rows.isEmpty, isTrue);
  });
}
