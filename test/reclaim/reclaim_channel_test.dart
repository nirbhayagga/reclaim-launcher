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

// Pins the contract between lib/reclaim/reclaim_channel.dart and the Java side: every method
// name, argument and result key crosses the platform channel as a string, so a rename on one side
// only shows up on the TV. These tests read the Java sources and check the Dart side against them.

import 'dart:io';

import 'package:flauncher/reclaim/reclaim_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('dev.nirb.reclaim/method');
const _javaDir = 'android/app/src/main/java/com/leanbitlab/ltvL/reclaim';

String _java(String file) => File('$_javaDir/$file').readAsStringSync();

/// Every `"name"` matched by [pattern] (with one group) in [source], in order of appearance.
List<String> _quoted(String source, RegExp pattern) =>
    [for (final m in pattern.allMatches(source)) m[1]!];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final plugin = _java('ReclaimPlugin.java');
  final javaMethods = _quoted(plugin, RegExp(r'case "(\w+)" ->'));
  final javaCallbacks = _quoted(plugin, RegExp(r'invokeMethod\("(\w+)"'));

  final calls = <MethodCall>[];
  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel,
        (call) async {
      calls.add(call);
      return switch (call.method) {
        'getDeviceInfo' => {'isFireOs': true, 'manufacturer': 'Amazon', 'model': 'AFTKMST12', 'sdkInt': 25, 'packageName': 'p'},
        'hasStoragePermission' || 'requestStoragePermission' || 'openSettingsShortcut' => true,
        'takeLaunchCommand' => 'importProvision',
        'getSettingsShortcuts' => [{'key': 'settings', 'action': 'android.settings.SETTINGS', 'component': 'c'}],
        'getInputs' => [{'id': 'i', 'type': 1007, 'label': 'HDMI 1', 'customLabel': '', 'parentId': '', 'hidden': false, 'state': 'connected'}],
        'switchInput' => {'ok': true, 'strategy': 'tvview'},
        _ => throw MissingPluginException(call.method),
      };
    });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, null);
  });

  test('the channel name matches ReclaimPlugin.CHANNEL', () {
    expect(plugin, contains('CHANNEL = "${_channel.name}"'));
  });

  test('every Dart call is a case in ReclaimPlugin.onMethodCall, with the same arguments', () async {
    final channel = ReclaimChannel();
    await channel.getDeviceInfo();
    await channel.takeLaunchCommand();
    await channel.hasStoragePermission();
    await channel.requestStoragePermission();
    await channel.getSettingsShortcuts();
    await channel.openSettingsShortcut('settings');
    await channel.getInputs();
    await channel.switchInput('i', method: 'auto', name: 'Cable box');

    expect(calls.map((c) => c.method).toSet(), javaMethods.toSet(), reason: 'ReclaimPlugin.java cases: $javaMethods');

    final byName = {for (final c in calls) c.method: c.arguments};
    // The Java side reads these with call.arguments() (the bare value) or call.argument("key").
    expect(byName['openSettingsShortcut'], 'settings');
    expect(plugin, contains('ReclaimShortcuts.open(context(), call.arguments())'));
    expect(byName['switchInput'], {'id': 'i', 'method': 'auto', 'name': 'Cable box'});
    final switchArgs = _quoted(plugin, RegExp(r'call\.argument\("(\w+)"\)'));
    expect(switchArgs.toSet(), {'id', 'method', 'name'});
    for (final name in ['getDeviceInfo', 'takeLaunchCommand', 'hasStoragePermission', 'requestStoragePermission', 'getSettingsShortcuts', 'getInputs']) {
      expect(byName[name], isNull, reason: '$name takes no arguments');
    }
  });

  test('result keys match what the Java side puts in its maps', () {
    final inputs = _java('ReclaimInputs.java');
    final shortcuts = _java('ReclaimShortcuts.java');
    final listMethod = inputs.substring(inputs.indexOf('static List<Map<String, Object>> list('));
    expect(_quoted(listMethod.substring(0, listMethod.indexOf('static String stateOf(')), RegExp(r'map\.put\("(\w+)"')),
        ['id', 'type', 'label', 'customLabel', 'hidden', 'parentId', 'state']);
    final switchTo = inputs.substring(inputs.indexOf('static Map<String, Object> switchTo('));
    expect(_quoted(switchTo.substring(0, switchTo.indexOf('return result;')), RegExp(r'result\.put\("(\w+)"')).toSet(),
        {'ok', 'strategy'});
    expect(_quoted(shortcuts, RegExp(r'map\.put\("(\w+)"')), ['key', 'action', 'component']);
    final deviceInfo = plugin.substring(plugin.indexOf('private Map<String, Object> deviceInfo()'));
    expect(_quoted(deviceInfo.substring(0, deviceInfo.indexOf('return info;')), RegExp(r'info\.put\("(\w+)"')),
        ['isFireOs', 'manufacturer', 'model', 'sdkInt', 'packageName']);
    // The TvInput states the Dart side names.
    expect(_quoted(inputs, RegExp(r'STATES = \{([^}]*)\}')).single.replaceAll(RegExp(r'[" ]'), '').split(','),
        ['connected', 'standby', 'disconnected']);
  });

  test('every call the Java side makes has a Dart handler', () async {
    expect(javaCallbacks.toSet(), {'homePressed', 'inputsChanged', 'command'});
    final received = <String>[];
    ReclaimChannel.setHomePressedHandler((alreadyHome) => received.add('homePressed:$alreadyHome'));
    ReclaimChannel.setInputsChangedHandler(() => received.add('inputsChanged'));
    ReclaimChannel.setCommandHandler((command) => received.add('command:$command'));
    addTearDown(() {
      ReclaimChannel.setHomePressedHandler(null);
      ReclaimChannel.setInputsChangedHandler(null);
      ReclaimChannel.setCommandHandler(null);
    });
    const codec = StandardMethodCodec();
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final call in [
      const MethodCall('homePressed', {'alreadyHome': true}),
      const MethodCall('inputsChanged'),
      const MethodCall('command', {'command': 'importProvision'}),
      const MethodCall('somethingNew'),
    ]) {
      await messenger.handlePlatformMessage(_channel.name, codec.encodeMethodCall(call), (_) {});
    }
    expect(received, ['homePressed:true', 'inputsChanged', 'command:importProvision']);
    // The Java side sends homePressed and command with these keys.
    expect(plugin, contains('args.put("alreadyHome"'));
    expect(plugin, contains('args.put("command"'));
    // The receiver's command name is what ReclaimStartup acts on, and the manifest guards it.
    final receiver = _java('ReclaimCommandReceiver.java');
    expect(receiver, contains('COMMAND_IMPORT_PROVISION = "importProvision"'));
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:name=".reclaim.ReclaimCommandReceiver"'));
    expect(manifest, contains('android:permission="android.permission.DUMP"'));
    expect(manifest, contains('dev.nirb.reclaim.action.IMPORT_PROVISION'));
  });
}
