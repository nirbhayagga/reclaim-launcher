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

import 'package:flauncher/database.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/backup_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'inputs.dart';
import 'provision_service.dart';
import 'reclaim_channel.dart';
import 'reclaim_settings.dart';
import 'reclaim_startup.dart';
import 'settings_shortcuts.dart';

/// The fork's providers, appended to upstream's list in main.dart. They may read upstream
/// providers, so they must come after them.
List<SingleChildWidget> reclaimProviders(FLauncherDatabase database, SharedPreferences prefs) => [
      ChangeNotifierProvider<ReclaimSettings>(
        create: (context) => ReclaimSettings(prefs,
            settingsService: context.read<SettingsService>(), isFireOs: ReclaimDevice.isFireOs),
      ),
      ChangeNotifierProvider<ReclaimShortcutsService>(create: (_) => ReclaimShortcutsService()),
      ChangeNotifierProvider<ReclaimInputsService>(create: (_) => ReclaimInputsService()),
      Provider<ProvisionService>(
        create: (context) => ProvisionService(database, context.read<BackupService>(), prefs),
      ),
      Provider<ReclaimStartup>(
        lazy: false,
        create: (context) => ReclaimStartup(
          appsService: context.read<AppsService>(),
          settingsService: context.read<SettingsService>(),
          wallpaperService: context.read<WallpaperService>(),
          provisionService: context.read<ProvisionService>(),
          reclaimSettings: context.read<ReclaimSettings>(),
          isFireOs: ReclaimDevice.isFireOs,
        )..run(),
      ),
    ];
