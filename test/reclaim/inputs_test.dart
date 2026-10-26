import 'package:flauncher/reclaim/home_rows.dart';
import 'package:flauncher/reclaim/inputs.dart';
import 'package:flauncher/reclaim/reclaim_card.dart';
import 'package:flauncher/reclaim/reclaim_channel.dart';
import 'package:flauncher/reclaim/reclaim_settings.dart';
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
  {'id': _hdmi1, 'type': 1007, 'label': 'HDMI 1', 'customLabel': '', 'parentId': '', 'hidden': false},
  {'id': 'cec/HDMI1/4', 'type': 1007, 'label': 'Blu-ray', 'customLabel': '', 'parentId': _hdmi1, 'hidden': false},
  {'id': 'composite', 'type': 1001, 'label': 'AV', 'customLabel': '', 'parentId': '', 'hidden': true},
];

class _FakeChannel extends ReclaimChannel {
  final List<(String, String?)> switched = [];

  @override
  Future<List<Map<String, dynamic>>> getInputs() async => _platformInputs;

  @override
  Future<String?> switchInput(String id, {String? method}) async {
    switched.add((id, method));
    return 'amazon_player';
  }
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

  test('ReclaimChannel.switchInput sends id and method and returns the strategy', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    MethodCall? call;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('dev.nirb.reclaim/method'), (c) async {
      call = c;
      return {'ok': true, 'strategy': 'tunenow'};
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('dev.nirb.reclaim/method'), null));

    expect(await ReclaimChannel.instance.switchInput(_hdmi1, method: 'auto'), 'tunenow');
    expect(call!.method, 'switchInput');
    expect(call!.arguments, {'id': _hdmi1, 'method': 'auto'});
  });

  testWidgets('inputs row switches with the saved method', (tester) async {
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
    expect(find.text('Blu-ray'), findsOneWidget);

    await tester.tap(find.text('Console'));
    await tester.pump();
    expect(channel.switched, [(_hdmi2, 'tunenow')]);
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
