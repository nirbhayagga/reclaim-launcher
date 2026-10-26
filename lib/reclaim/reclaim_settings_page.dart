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

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'provision_service.dart';
import 'reclaim_channel.dart';

/// Settings > Fire TV & Reclaim: everything the fork adds.
class ReclaimSettingsPage extends StatefulWidget {
  static const String routeName = "reclaim_settings_panel";

  const ReclaimSettingsPage({super.key});

  @override
  State<ReclaimSettingsPage> createState() => _ReclaimSettingsPageState();
}

class _ReclaimSettingsPageState extends State<ReclaimSettingsPage> {
  bool? _storageGranted;

  @override
  void initState() {
    super.initState();
    _refreshStorage();
  }

  Future<void> _refreshStorage() async {
    final granted = await ReclaimChannel.instance.hasStoragePermission();
    if (mounted) setState(() => _storageGranted = granted);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(color: Colors.white54);

    return Column(
      children: [
        Text("Fire TV & Reclaim", style: theme.textTheme.titleLarge),
        const Divider(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _section(theme, "Setup"),
                FocusableSettingsTile(
                  autofocus: true,
                  leading: const Icon(Icons.file_download_outlined),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Import provision.json", style: theme.textTheme.bodyMedium),
                      Text(ProvisionService.defaultPath, style: small),
                    ],
                  ),
                  onPressed: () => _confirmProvisionImport(context),
                ),
                FocusableSettingsTile(
                  leading: Icon(
                    _storageGranted == true ? Icons.folder_open : Icons.folder_off_outlined,
                    color: _storageGranted == true ? Colors.green : Colors.orange,
                  ),
                  title: Text("Storage access", style: theme.textTheme.bodyMedium),
                  trailing: Text(
                    _storageGranted == null ? "" : (_storageGranted! ? "Allowed" : "Allow"),
                    style: small,
                  ),
                  onPressed: () async {
                    await ReclaimChannel.instance.requestStoragePermission();
                    await _refreshStorage();
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _section(ThemeData theme, String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(title, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
      );

  Future<void> _confirmProvisionImport(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Import provision.json?"),
        content: const Text(
          "Settings, hidden apps and wallpaper from the file replace the current ones. "
          "If the file has categories, the home screen layout is replaced too.",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text("Cancel")),
          TextButton(autofocus: true, onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text("Import")),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    String message;
    try {
      if (!await ReclaimChannel.instance.hasStoragePermission() &&
          !await ReclaimChannel.instance.requestStoragePermission()) {
        throw const FileSystemException("Storage access was denied");
      }
      if (!context.mounted) return;
      final appsService = context.read<AppsService>();
      final result = await context.read<ProvisionService>().importFile(
            settingsService: context.read<SettingsService>(),
            wallpaperService: context.read<WallpaperService>(),
          );
      await appsService.refreshState();
      message = result.summary();
    } on FileSystemException catch (e) {
      message = "Couldn't read ${e.path ?? ProvisionService.defaultPath}: ${e.osError?.message ?? e.message}";
    } catch (e) {
      message = "Import failed: $e";
    }
    await _refreshStorage();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("provision.json"),
        content: Text(message),
        actions: [
          TextButton(autofocus: true, onPressed: () => Navigator.of(dialogContext).pop(), child: const Text("OK")),
        ],
      ),
    );
  }
}
