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

import 'dart:convert';
import 'dart:io';

import 'package:flauncher/database.dart';
import 'package:flauncher/models/category.dart';
import 'package:flauncher/providers/backup_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What an import did, for the confirmation dialog and the log.
class ProvisionResult {
  final int apps;
  final int categories;
  final int settings;
  final bool layoutReplaced;
  final List<String> wallpapers;
  final List<String> warnings;

  const ProvisionResult({
    required this.apps,
    required this.categories,
    required this.settings,
    required this.layoutReplaced,
    this.wallpapers = const [],
    this.warnings = const [],
  });

  String summary() {
    final parts = <String>[
      if (layoutReplaced) 'layout with $categories sections',
      '$apps apps',
      '$settings settings',
      if (wallpapers.isNotEmpty) wallpapers.join(', '),
    ];
    return 'Imported ${parts.join(', ')}.${warnings.isEmpty ? '' : '\n${warnings.join('\n')}'}';
  }
}

/// Imports /sdcard/ReclaimLauncher/provision.json so setup scripts can preconfigure a TV.
///
/// The file uses the backup v1 format (an exported backup works as is), with relaxed rules for
/// hand-written files; see README "provision.json". It is applied through
/// [BackupService.importBackup], so it stays in step with upstream's format.
class ProvisionService {
  static const String defaultPath = '/sdcard/ReclaimLauncher/provision.json';
  static const String importedKey = 'reclaim_provision_imported';
  static const List<String> wallpaperKeys = ['wallpaper', 'wallpaperDay', 'wallpaperNight'];

  final FLauncherDatabase _database;
  final BackupService _backupService;
  final SharedPreferences _prefs;

  ProvisionService(this._database, this._backupService, this._prefs);

  /// Set after the first successful import; the automatic first-run import only happens once.
  bool get alreadyImported => _prefs.containsKey(importedKey);

  /// The launcher's current state in backup v1 shape (without settings).
  Future<Map<String, dynamic>> currentState() async {
    final apps = await _database.getApplications();
    final categories = await _database.getCategories();
    final appsCategories = await _database.getAppsCategories();
    final spacers = await _database.getLauncherSpacers();
    return {
      "version": 1,
      "apps": [
        for (final a in apps)
          {
            "packageName": a.packageName,
            "name": a.name,
            "version": a.version,
            "hidden": a.hidden,
            "lastLaunchedAt": a.lastLaunchedAt?.millisecondsSinceEpoch,
          }
      ],
      "categories": [
        for (final c in categories)
          {
            "id": c.id,
            "name": c.name,
            "sort": c.sort.index,
            "type": c.type.index,
            "rowHeight": c.rowHeight,
            "columnsCount": c.columnsCount,
            "order": c.order,
          }
      ],
      "appsCategories": [
        for (final ac in appsCategories)
          {"categoryId": ac.categoryId, "appPackageName": ac.appPackageName, "order": ac.order}
      ],
      "spacers": [
        for (final s in spacers) {"id": s.id, "height": s.height, "order": s.order}
      ],
    };
  }

  /// Imports [file] (default: [defaultPath]). The caller refreshes AppsService afterwards.
  Future<ProvisionResult> importFile({
    File? file,
    SettingsService? settingsService,
    WallpaperService? wallpaperService,
  }) async {
    final source = file ?? File(defaultPath);
    final decoded = json.decode(await source.readAsString());
    if (decoded is! Map) {
      throw const FormatException('provision.json must contain a JSON object');
    }
    final provision = Map<String, dynamic>.from(decoded);
    final warnings = <String>[];
    final normalized = normalize(provision, await currentState(), warnings: warnings);

    Directory tmpDir;
    try {
      tmpDir = await getTemporaryDirectory();
    } catch (_) {
      tmpDir = Directory.systemTemp;
    }
    final tmp = File(p.join(tmpDir.path, 'reclaim_provision_normalized.json'));
    await tmp.writeAsString(json.encode(normalized));
    try {
      await _backupService.importBackup(tmp, settingsService);
    } finally {
      try {
        await tmp.delete();
      } catch (_) {}
    }

    final wallpapers = <String>[];
    for (final key in wallpaperKeys) {
      final value = provision[key];
      if (value is! String || value.isEmpty) continue;
      final image = File(p.isAbsolute(value) ? value : p.join(source.parent.path, value));
      if (!await image.exists()) {
        warnings.add('$key: ${image.path} not found');
        continue;
      }
      if (wallpaperService == null) continue;
      await wallpaperService.setWallpaperFromFile(image, day: key == 'wallpaperDay', night: key == 'wallpaperNight');
      wallpapers.add(key);
    }

    await _prefs.setString(importedKey, DateTime.now().toIso8601String());
    return ProvisionResult(
      apps: (provision['apps'] as List?)?.length ?? 0,
      categories: (normalized['categories'] as List).length,
      settings: (normalized['settings'] as Map).length,
      layoutReplaced: provision.containsKey('categories'),
      wallpapers: wallpapers,
      warnings: warnings,
    );
  }

  /// Turns a possibly partial provision map into a complete backup v1 map, filling the gaps from
  /// [current] (the launcher's state, as returned by [currentState]).
  ///
  /// - No `categories`: the current layout is kept and `apps` entries only change the apps they
  ///   name (e.g. `{"packageName": "...", "hidden": true}`).
  /// - With `categories`: the layout is replaced. Visible apps that the file doesn't mention are
  ///   left out, so the launcher sorts them into "TV Apps"/"Non-TV Apps" like new installs.
  ///   Apps that are hidden now stay hidden.
  /// - Categories may omit `id` and `order`, give `type`/`sort` by name, and list their apps
  ///   inline with `"apps": ["pkg", ...]`. `appsCategories` may name the category with
  ///   `"category": "<name>"` instead of `categoryId`.
  static Map<String, dynamic> normalize(
    Map<String, dynamic> provision,
    Map<String, dynamic> current, {
    List<String>? warnings,
  }) {
    final warn = warnings ?? <String>[];
    final version = provision['version'];
    if (version != null && version != 1) {
      throw FormatException('Unsupported provision version $version (expected 1)');
    }

    final settings = <String, dynamic>{};
    final rawSettings = provision['settings'];
    if (rawSettings is Map) {
      rawSettings.forEach((key, value) {
        if (value is bool || value is num || value is String) {
          settings['$key'] = value;
        } else if (value is List) {
          settings['$key'] = value.map((e) => '$e').toList();
        } else if (value != null) {
          warn.add('settings.$key: unsupported value ignored');
        }
      });
    }

    final currentApps = <String, Map<String, dynamic>>{
      for (final a in _maps(current['apps'])) a['packageName'] as String: a,
    };

    Map<String, dynamic> appEntry(String packageName, [Map<String, dynamic>? overrides]) {
      final base = currentApps[packageName];
      final o = overrides ?? const {};
      return {
        "packageName": packageName,
        "name": (o['name'] ?? base?['name'] ?? packageName).toString(),
        "version": (o['version'] ?? base?['version'] ?? '').toString(),
        "hidden": o['hidden'] is bool ? o['hidden'] : (base?['hidden'] ?? false),
        "lastLaunchedAt": o.containsKey('lastLaunchedAt') ? _intOrNull(o['lastLaunchedAt']) : base?['lastLaunchedAt'],
      };
    }

    final provisionApps = <String, Map<String, dynamic>>{};
    for (final a in _maps(provision['apps'])) {
      final pkg = a['packageName'];
      if (pkg is! String || pkg.isEmpty) {
        warn.add('apps: entry without packageName ignored');
        continue;
      }
      provisionApps[pkg] = a;
    }

    if (!provision.containsKey('categories')) {
      // Keep the layout; only touch the apps the file names (and that are installed).
      final apps = <Map<String, dynamic>>[];
      for (final pkg in currentApps.keys) {
        apps.add(appEntry(pkg, provisionApps[pkg]));
      }
      final missing = provisionApps.keys.where((pkg) => !currentApps.containsKey(pkg)).toList();
      if (missing.isNotEmpty) {
        warn.add('Not installed, skipped: ${missing.join(', ')}');
      }
      return {
        "version": 1,
        "settings": settings,
        "apps": apps,
        "categories": _maps(current['categories']).toList(),
        "appsCategories": _maps(current['appsCategories']).toList(),
        "spacers": _maps(current['spacers']).toList(),
      };
    }

    // Replace the layout.
    final categories = <Map<String, dynamic>>[];
    final idsByName = <String, int>{};
    final inlineApps = <int, List<String>>{};
    final rawCategories = _maps(provision['categories']).toList();
    final usedIds = rawCategories.map((c) => _intOrNull(c['id'])).whereType<int>().toSet();
    int nextId = 1;
    for (var i = 0; i < rawCategories.length; i++) {
      final c = rawCategories[i];
      final name = c['name'];
      if (name is! String || name.trim().isEmpty) {
        warn.add('categories[$i]: missing name, ignored');
        continue;
      }
      int? id = _intOrNull(c['id']);
      if (id == null || categories.any((e) => e['id'] == id)) {
        while (usedIds.contains(nextId)) {
          nextId++;
        }
        id = nextId;
        usedIds.add(id);
      }
      categories.add({
        "id": id,
        "name": name,
        "sort": _enumIndex(c['sort'], CategorySort.values, CategorySort.manual),
        "type": _enumIndex(c['type'], CategoryType.values, CategoryType.row),
        "rowHeight": _intOrNull(c['rowHeight']) ?? Category.RowHeight,
        "columnsCount": _intOrNull(c['columnsCount']) ?? Category.ColumnsCount,
        "order": _intOrNull(c['order']) ?? i,
      });
      idsByName.putIfAbsent(name.toLowerCase(), () => id!);
      final inline = c['apps'];
      if (inline is List) {
        inlineApps[id] = inline.whereType<String>().toList();
      }
    }
    final categoryIds = categories.map((c) => c['id'] as int).toSet();

    final appsCategories = <Map<String, dynamic>>[];
    final seenPairs = <String>{};
    final nextOrder = <int, int>{};
    void link(int categoryId, String pkg, int? order) {
      if (!seenPairs.add('$categoryId/$pkg')) return;
      final o = order ?? nextOrder[categoryId] ?? 0;
      nextOrder[categoryId] = o + 1;
      appsCategories.add({"categoryId": categoryId, "appPackageName": pkg, "order": o});
    }

    inlineApps.forEach((categoryId, pkgs) {
      for (final pkg in pkgs) {
        link(categoryId, pkg, null);
      }
    });
    for (final ac in _maps(provision['appsCategories'])) {
      final pkg = ac['appPackageName'];
      int? categoryId = _intOrNull(ac['categoryId']);
      final categoryName = ac['category'];
      if (categoryId == null && categoryName is String) {
        categoryId = idsByName[categoryName.toLowerCase()];
      }
      if (pkg is! String || categoryId == null || !categoryIds.contains(categoryId)) {
        warn.add('appsCategories: entry for ${pkg ?? '?'} has no known category, ignored');
        continue;
      }
      link(categoryId, pkg, _intOrNull(ac['order']));
    }

    // Apps: the file's entries, plus anything the layout references, plus apps hidden now.
    final apps = <String, Map<String, dynamic>>{};
    provisionApps.forEach((pkg, a) => apps[pkg] = appEntry(pkg, a));
    for (final ac in appsCategories) {
      final pkg = ac['appPackageName'] as String;
      apps.putIfAbsent(pkg, () => appEntry(pkg));
    }
    currentApps.forEach((pkg, a) {
      if (a['hidden'] == true) apps.putIfAbsent(pkg, () => appEntry(pkg));
    });

    final spacers = <Map<String, dynamic>>[];
    final rawSpacers = _maps(provision['spacers']).toList();
    for (var i = 0; i < rawSpacers.length; i++) {
      final s = rawSpacers[i];
      final height = _intOrNull(s['height']);
      if (height == null) {
        warn.add('spacers[$i]: missing height, ignored');
        continue;
      }
      spacers.add({
        "id": _intOrNull(s['id']) ?? i + 1,
        "height": height,
        "order": _intOrNull(s['order']) ?? categories.length + i,
      });
    }

    return {
      "version": 1,
      "settings": settings,
      "apps": apps.values.toList(),
      "categories": categories,
      "appsCategories": appsCategories,
      "spacers": spacers,
    };
  }

  static Iterable<Map<String, dynamic>> _maps(Object? list) sync* {
    if (list is! List) return;
    for (final e in list) {
      if (e is Map) yield Map<String, dynamic>.from(e);
    }
  }

  static int? _intOrNull(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static int _enumIndex<T extends Enum>(Object? v, List<T> values, T fallback) {
    if (v is num && v >= 0 && v < values.length) return v.toInt();
    if (v is String) {
      for (final e in values) {
        if (e.name.toLowerCase() == v.toLowerCase()) return e.index;
      }
    }
    return fallback.index;
  }
}
