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

  /// Row positions are section indexes, like Continue Watching's; anything past the last section
  /// puts the row at the bottom.
  static const int bottom = 999;

  static const List<String> defaultShortcutsRowItems = [
    'settings', 'network', 'display', 'sound', 'apps', 'bluetooth', 'developer', 'about',
  ];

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

  /// Amazon system apps already hidden once, so unhiding one sticks.
  Set<String> get amazonHiddenSeen => (_prefs.getStringList(amazonHiddenSeenKey) ?? const []).toSet();

  Future<void> addAmazonHiddenSeen(Iterable<String> packages) async {
    final seen = amazonHiddenSeen..addAll(packages);
    await _prefs.setStringList(amazonHiddenSeenKey, seen.toList()..sort());
  }

  Future<void> _set(Future<bool> Function() write) async {
    await write();
    notifyListeners();
  }
}
