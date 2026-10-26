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

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'inputs.dart';
import 'provision_service.dart';
import 'reclaim_channel.dart';
import 'reclaim_l10n.dart';
import 'reclaim_settings.dart';
import 'settings_shortcuts.dart';

/// Everything a bug report about the fork's parts needs, as `key: value` lines: versions, the
/// device, storage access, where provision.json is and whether it was imported, the inputs with
/// their state and switching method, the shortcuts the device offers, and the image cache.
class ReclaimDiagnostics {
  final String version;
  final String packageName;
  final String device;
  final int sdkInt;
  final bool isFireOs;
  final bool storageGranted;
  final List<({String path, bool exists})> provisionFiles;
  final String? importedAt;
  final String? lastTried;
  final List<TvInput> inputs;
  final String switchMethod;
  final bool backToDevice;
  final List<String> shortcuts;
  final int imageCacheBytes;
  final int imageCacheMaxBytes;
  final Map<String, Object> settings;

  const ReclaimDiagnostics({
    required this.version,
    required this.packageName,
    required this.device,
    required this.sdkInt,
    required this.isFireOs,
    required this.storageGranted,
    required this.provisionFiles,
    required this.importedAt,
    required this.lastTried,
    required this.inputs,
    required this.switchMethod,
    required this.backToDevice,
    required this.shortcuts,
    required this.imageCacheBytes,
    required this.imageCacheMaxBytes,
    required this.settings,
  });

  static Future<ReclaimDiagnostics> collect(BuildContext context) async {
    final settings = context.read<ReclaimSettings?>();
    final inputs = context.read<ReclaimInputsService?>();
    final shortcuts = context.read<ReclaimShortcutsService?>();
    final provision = context.read<ProvisionService?>();
    String version = '?';
    try {
      final info = await PackageInfo.fromPlatform();
      version = '${info.version}+${info.buildNumber}';
    } catch (_) {}
    final granted = await ReclaimChannel.instance.hasStoragePermission();
    final files = <({String path, bool exists})>[];
    for (final file in await ProvisionService.candidates()) {
      bool exists;
      try {
        exists = await file.exists();
      } on FileSystemException {
        exists = false;
      }
      files.add((path: file.path, exists: exists));
    }
    final cache = PaintingBinding.instance.imageCache;
    return ReclaimDiagnostics(
      version: version,
      packageName: ReclaimDevice.packageName,
      device: '${ReclaimDevice.manufacturer} ${ReclaimDevice.model}'.trim(),
      sdkInt: ReclaimDevice.sdkInt,
      isFireOs: ReclaimDevice.isFireOs,
      storageGranted: granted,
      provisionFiles: files,
      importedAt: provision?.importedAt,
      lastTried: provision?.lastTriedSource,
      inputs: inputs?.inputs ?? const [],
      switchMethod: settings?.inputSwitchMethod ?? 'auto',
      backToDevice: settings?.backToDevice ?? false,
      shortcuts: [for (final s in shortcuts?.available ?? const <SettingsShortcut>[]) '${s.key} (${s.action})'],
      imageCacheBytes: cache.currentSizeBytes,
      imageCacheMaxBytes: cache.maximumSizeBytes,
      settings: {
        for (final key in ReclaimSettings.defaults.keys)
          if (settings != null && settings.rawValue(key) != null) key: settings.rawValue(key)!,
      },
    );
  }

  String report() {
    final lines = <String>[
      'Reclaim Launcher $version ($packageName)',
      'Device: $device, Android API $sdkInt, Fire OS: ${isFireOs ? 'yes' : 'no'}',
      'Storage access: ${storageGranted ? 'granted' : 'not granted'}',
      'provision.json:',
      for (final f in provisionFiles) '  ${f.path}: ${f.exists ? 'found' : 'none'}',
      '  last imported: ${importedAt ?? 'never'}',
      '  last tried: ${lastTried ?? 'none'}',
      'Inputs (${inputs.length}), switching: $switchMethod, Back to device: ${backToDevice ? 'on' : 'off'}',
      for (final i in inputs)
        '  ${i.id}: ${i.label}${i.customLabel.isNotEmpty ? ' / ${i.customLabel}' : ''}'
            '${i.isPort ? '' : ' (behind ${i.parentId})'}${i.state.isEmpty ? '' : ', ${i.state}'}'
            '${i.systemHidden ? ', hidden by the TV' : ''}',
      'Settings shortcuts (${shortcuts.length}):',
      for (final s in shortcuts) '  $s',
      'Image cache: ${(imageCacheBytes / 1048576).toStringAsFixed(1)} of '
          '${(imageCacheMaxBytes / 1048576).toStringAsFixed(1)} MiB',
      'Fork settings:',
      for (final e in settings.entries) '  ${e.key} = ${e.value}',
    ];
    return lines.join('\n');
  }
}

/// Shows the diagnostics in a scrollable dialog. Nothing leaves the TV; read it off the screen or
/// with `adb logcat -s flutter`, where it is printed too.
Future<void> showReclaimDiagnostics(BuildContext context) async {
  final diagnostics = await ReclaimDiagnostics.collect(context);
  final text = diagnostics.report();
  debugPrint('Reclaim diagnostics:\n$text');
  if (!context.mounted) return;
  final l = reclaimL10n(context);
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l.reclaimDiagnostics),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Text(text, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
        ),
      ),
      actions: [
        TextButton(autofocus: true, onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l.reclaimOk)),
      ],
    ),
  );
}
