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
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The fork's preferences. They live in the same SharedPreferences as upstream's, under a
/// `reclaim_` prefix, so backups and provision.json `settings` carry them too.
class ReclaimSettings extends ChangeNotifier {
  static const shortcutsRowKey = 'reclaim_shortcuts_row';
  static const shortcutsRowOrderKey = 'reclaim_shortcuts_row_order';
  static const shortcutsRowItemsKey = 'reclaim_shortcuts_row_items';
  static const amazonHiddenSeenKey = 'reclaim_amazon_hidden_seen';
  static const inputsRowKey = 'reclaim_inputs_row';
  static const inputsRowOrderKey = 'reclaim_inputs_row_order';
  static const inputNamesKey = 'reclaim_input_names';
  static const inputsHiddenKey = 'reclaim_inputs_hidden';
  static const inputSwitchMethodKey = 'reclaim_input_switch_method';
  static const backToDeviceKey = 'reclaim_back_to_device';

  /// Input switching strategies (see ReclaimInputs.java): `auto`, or one strategy forced.
  static const List<String> inputSwitchMethods = [
    'auto', 'amazon_player', 'tunenow', 'tunenow_inputId', 'tunenow_input_id', 'passthrough', 'tvview',
  ];

  /// What `auto` tries, in order (ReclaimInputs.AUTO_CHAIN). `tvview` is the launcher's own
  /// full-screen TvView, the only one that works on Fire TV Edition TVs without Amazon's permission.
  static const List<String> inputSwitchAutoChain = ['amazon_player', 'tunenow', 'passthrough', 'tvview'];

  /// Row positions are section indexes, like Continue Watching's; anything past the last section
  /// puts the row at the bottom.
  static const int bottom = 999;

  static const List<String> defaultShortcutsRowItems = [
    'settings', 'network', 'display', 'sound', 'apps', 'bluetooth', 'developer', 'about',
  ];

  /// Every fork preference with a value of its type, so provision.json imports can check and
  /// coerce what they are given before writing it (a wrong type crashes the first read).
  static const Map<String, Object> defaults = {
    shortcutsRowKey: true,
    shortcutsRowOrderKey: bottom,
    shortcutsRowItemsKey: defaultShortcutsRowItems,
    inputsRowKey: true,
    inputsRowOrderKey: bottom,
    inputNamesKey: <String>[],
    inputsHiddenKey: <String>[],
    inputSwitchMethodKey: 'auto',
    backToDeviceKey: false,
    amazonHiddenSeenKey: <String>[],
  };

  final SharedPreferences _prefs;
  final SettingsService? _settingsService;
  final bool _isFireOs;

  ReclaimSettings(this._prefs, {SettingsService? settingsService, bool isFireOs = false})
      : _settingsService = settingsService,
        _isFireOs = isFireOs {
    // Backup and provision imports write the prefs, then reload SettingsService.
    _settingsService?.addListener(notifyListeners);
  }

  @override
  void dispose() {
    _settingsService?.removeListener(notifyListeners);
    super.dispose();
  }

  /// The system settings shortcuts row. On by default on Fire OS, where the settings app is the
  /// only other way in.
  bool get shortcutsRow => _prefs.getBool(shortcutsRowKey) ?? _isFireOs;
  int get shortcutsRowOrder => _prefs.getInt(shortcutsRowOrderKey) ?? bottom;

  List<String> get shortcutsRowItems => _prefs.getStringList(shortcutsRowItemsKey) ?? defaultShortcutsRowItems;

  Future<void> setShortcutsRow(bool value) => _set(() => _prefs.setBool(shortcutsRowKey, value));
  Future<void> setShortcutsRowOrder(int value) => _set(() => _prefs.setInt(shortcutsRowOrderKey, value));
  Future<void> setShortcutsRowItems(List<String> keys) =>
      _set(() => _prefs.setStringList(shortcutsRowItemsKey, keys));

  /// The HDMI inputs row. On by default on Fire OS; only shown when the TV has inputs.
  bool get inputsRow => _prefs.getBool(inputsRowKey) ?? _isFireOs;
  int get inputsRowOrder => _prefs.getInt(inputsRowOrderKey) ?? bottom;

  Future<void> setInputsRow(bool value) => _set(() => _prefs.setBool(inputsRowKey, value));
  Future<void> setInputsRowOrder(int value) => _set(() => _prefs.setInt(inputsRowOrderKey, value));

  /// Names given to inputs, by input id. Stored as `id=name` entries (input ids have no `=`).
  Map<String, String> get inputNames => {
        for (final entry in _prefs.getStringList(inputNamesKey) ?? const <String>[])
          if (entry.indexOf('=') > 0) entry.substring(0, entry.indexOf('=')): entry.substring(entry.indexOf('=') + 1)
      };

  /// Renames input [id]; an empty [name] restores the system label.
  Future<void> setInputName(String id, String name) {
    final names = inputNames;
    name.trim().isEmpty ? names.remove(id) : names[id] = name.trim().replaceAll('\n', ' ');
    return _set(() => _prefs.setStringList(inputNamesKey, [for (final e in names.entries) '${e.key}=${e.value}']));
  }

  Set<String> get hiddenInputs => (_prefs.getStringList(inputsHiddenKey) ?? const []).toSet();

  Future<void> setInputHidden(String id, bool hidden) {
    final ids = hiddenInputs;
    hidden ? ids.add(id) : ids.remove(id);
    return _set(() => _prefs.setStringList(inputsHiddenKey, ids.toList()..sort()));
  }

  String get inputSwitchMethod {
    final method = _prefs.getString(inputSwitchMethodKey);
    return inputSwitchMethods.contains(method) ? method! : 'auto';
  }

  Future<void> setInputSwitchMethod(String method) =>
      _set(() => _prefs.setString(inputSwitchMethodKey, method));

  /// In the built-in player, a short Back goes to the input (an HDMI-CEC device's own menus) and
  /// holding Back returns home. Off: Back returns home. Read by ReclaimInputActivity.java.
  bool get backToDevice => _prefs.getBool(backToDeviceKey) ?? false;

  Future<void> setBackToDevice(bool value) => _set(() => _prefs.setBool(backToDeviceKey, value));

  /// Apps already hidden once by the launcher (Amazon system apps, the launcher itself), so
  /// unhiding one sticks. The key predates the launcher hiding itself.
  Set<String> get amazonHiddenSeen => (_prefs.getStringList(amazonHiddenSeenKey) ?? const []).toSet();

  Future<void> addAmazonHiddenSeen(Iterable<String> packages) async {
    final seen = amazonHiddenSeen..addAll(packages);
    await _prefs.setStringList(amazonHiddenSeenKey, seen.toList()..sort());
  }

  /// The stored value of a fork preference as is, for diagnostics.
  Object? rawValue(String key) => _prefs.get(key);

  Future<void> _set(Future<bool> Function() write) async {
    await write();
    notifyListeners();
  }
}
