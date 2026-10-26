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

import 'amazon_apps.dart';
import 'provision_service.dart';
import 'reclaim_channel.dart';
import 'reclaim_settings.dart';

/// Work done once per launch, after the app list has loaded: hiding the launcher's own tile and,
/// on Fire OS, the Amazon system apps, then the first-run provision.json import (which may unhide
/// some of them again). Afterwards it carries out setup commands sent over ADB
/// (ReclaimCommandReceiver): `importProvision` imports the file again, changed or not.
class ReclaimStartup {
  static const String importProvisionCommand = 'importProvision';

  final AppsService appsService;
  final SettingsService settingsService;
  final WallpaperService wallpaperService;
  final ProvisionService provisionService;
  final ReclaimSettings reclaimSettings;
  final bool isFireOs;
  final String ownPackage;

  Future<void>? _run;

  ReclaimStartup({
    required this.appsService,
    required this.settingsService,
    required this.wallpaperService,
    required this.provisionService,
    required this.reclaimSettings,
    this.isFireOs = false,
    String? ownPackage,
  }) : ownPackage = ownPackage ?? ReclaimDevice.packageName;

  Future<void> run() => _run ??= _runOnce();

  Future<void> _runOnce() async {
    await _waitForApps();
    await _hideApps();
    ReclaimChannel.setCommandHandler(runCommand);
    final command = await ReclaimChannel.instance.takeLaunchCommand();
    if (command == importProvisionCommand) {
      await runCommand(command); // a forced import; the first-run pass would import the same file again
    } else {
      await _importProvisionOnFirstRun();
      if (command.isNotEmpty) await runCommand(command);
    }
  }

  /// Carries out a command from ReclaimCommandReceiver.
  Future<void> runCommand(String command) async {
    debugPrint('Reclaim: command $command');
    if (command == importProvisionCommand) {
      await importProvision(force: true);
    } else {
      debugPrint('Reclaim: unknown command $command');
    }
  }

  Future<void> _hideApps() async {
    try {
      final count = await autoHideApps(appsService, reclaimSettings, ownPackage: ownPackage, fireOs: isFireOs);
      if (count > 0) debugPrint('Reclaim: hid $count apps (the launcher itself, Amazon system apps)');
    } catch (e) {
      debugPrint('Reclaim: hiding apps failed: $e');
    }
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

  /// Imports provision.json when the launcher finds one it hasn't tried yet: a new file, or one
  /// that changed since. A file that failed isn't retried until it changes. Setup scripts grant
  /// READ_EXTERNAL_STORAGE with `pm grant`, so this never prompts.
  Future<void> _importProvisionOnFirstRun() => importProvision(force: false);

  /// Imports the provision file; with [force], even one that was tried before.
  Future<void> importProvision({required bool force}) async {
    File? file;
    try {
      final granted = await ReclaimChannel.instance.hasStoragePermission();
      file = await ProvisionService.locate(storageGranted: granted);
      if (file == null) {
        if (force) debugPrint('Reclaim: no provision.json to import');
        return;
      }
      if (!force && !await provisionService.isNew(file)) return;
      await provisionService.markTried(file);
      final result = await provisionService.importFile(
        file: file,
        settingsService: settingsService,
        wallpaperService: wallpaperService,
      );
      await appsService.refreshState();
      debugPrint('Reclaim: ${file.path}: ${result.summary()}');
    } catch (e) {
      debugPrint('Reclaim: ${file?.path ?? 'provision.json'} import failed: $e');
    }
  }
}
