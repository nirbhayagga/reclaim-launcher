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

import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'reclaim_channel.dart';

/// A shortcut into the system settings. The platform side decides which ones exist on the device
/// (see ReclaimShortcuts.java); this side only labels them.
class SettingsShortcut {
  final String key;
  final String action;
  final String component;

  const SettingsShortcut(this.key, {this.action = '', this.component = ''});

  static const Map<String, IconData> _icons = {
    'settings': Icons.settings,
    'network': Icons.wifi,
    'display': Icons.tv,
    'sound': Icons.volume_up,
    'apps': Icons.apps,
    'bluetooth': Icons.bluetooth,
    'screensaver': Icons.nights_stay,
    'date': Icons.schedule,
    'language': Icons.language,
    'accessibility': Icons.accessibility_new,
    'storage': Icons.sd_storage,
    'developer': Icons.developer_mode,
    'about': Icons.info_outline,
  };

  String label(AppLocalizations l) => switch (key) {
        'settings' => l.settings,
        'network' => l.reclaimShortcutNetwork,
        'display' => l.reclaimShortcutDisplay,
        'sound' => l.reclaimShortcutSound,
        'apps' => l.reclaimShortcutApps,
        'bluetooth' => l.reclaimShortcutBluetooth,
        'screensaver' => l.reclaimShortcutScreensaver,
        'date' => l.reclaimShortcutDateTime,
        'language' => l.reclaimShortcutLanguage,
        'accessibility' => l.accessibility,
        'storage' => l.reclaimShortcutStorage,
        'developer' => l.reclaimShortcutDeveloper,
        'about' => l.reclaimShortcutAbout,
        _ => key,
      };

  IconData get icon => _icons[key] ?? Icons.settings;
}

/// The settings shortcuts available on this device, loaded once from the platform.
class ReclaimShortcutsService extends ChangeNotifier {
  final ReclaimChannel _channel;
  List<SettingsShortcut> _available = const [];
  bool _loaded = false;

  ReclaimShortcutsService({ReclaimChannel? channel}) : _channel = channel ?? ReclaimChannel.instance {
    _load();
  }

  List<SettingsShortcut> get available => _available;
  bool get loaded => _loaded;

  Future<void> _load() async {
    final list = await _channel.getSettingsShortcuts();
    _available = [
      for (final item in list)
        if (item['key'] is String)
          SettingsShortcut(item['key'] as String,
              action: item['action'] as String? ?? '', component: item['component'] as String? ?? '')
    ];
    _loaded = true;
    notifyListeners();
  }

  /// The available shortcuts among [keys], in the platform's display order.
  List<SettingsShortcut> pick(Iterable<String> keys) {
    final wanted = keys.toSet();
    return [for (final shortcut in _available) if (wanted.contains(shortcut.key)) shortcut];
  }

  Future<bool> open(SettingsShortcut shortcut) => _channel.openSettingsShortcut(shortcut.key);
}
