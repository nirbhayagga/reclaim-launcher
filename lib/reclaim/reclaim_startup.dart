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

import 'dart:async';
import 'dart:io';

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flutter/foundation.dart';

import 'provision_service.dart';
import 'reclaim_channel.dart';

/// One-time work after the app list has loaded: the first-run provision.json import.
class ReclaimStartup {
  final AppsService appsService;
  final SettingsService settingsService;
  final WallpaperService wallpaperService;
  final ProvisionService provisionService;

  Future<void>? _run;

  ReclaimStartup({
    required this.appsService,
    required this.settingsService,
    required this.wallpaperService,
    required this.provisionService,
  });

  Future<void> run() => _run ??= _runOnce();

  Future<void> _runOnce() async {
    await _waitForApps();
    await _importProvisionOnFirstRun();
  }

  Future<void> _waitForApps() async {
    if (appsService.initialized) return;
    final ready = Completer<void>();
    void listener() {
      if (appsService.initialized && !ready.isCompleted) ready.complete();
    }

    appsService.addListener(listener);
    await ready.future;
    appsService.removeListener(listener);
  }

  /// Imports /sdcard/ReclaimLauncher/provision.json the first time the launcher finds it.
  /// Setup scripts grant READ_EXTERNAL_STORAGE with `pm grant`, so this never prompts.
  Future<void> _importProvisionOnFirstRun() async {
    if (provisionService.alreadyImported) return;
    try {
      if (!await ReclaimChannel.instance.hasStoragePermission()) return;
      if (!await File(ProvisionService.defaultPath).exists()) return;
      final result = await provisionService.importFile(
        settingsService: settingsService,
        wallpaperService: wallpaperService,
      );
      await appsService.refreshState();
      debugPrint('Reclaim: ${ProvisionService.defaultPath}: ${result.summary()}');
    } catch (e) {
      debugPrint('Reclaim: provision.json import failed: $e');
    }
  }
}
