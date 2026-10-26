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

import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/rounded_switch_list_tile.dart';
import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'amazon_apps.dart';
import 'diagnostics.dart';
import 'inputs.dart';
import 'provision_service.dart';
import 'reclaim_channel.dart';
import 'reclaim_l10n.dart';
import 'reclaim_settings.dart';
import 'settings_shortcuts.dart';

/// Settings > Fire TV & Reclaim: everything the fork adds.
class ReclaimSettingsPage extends StatefulWidget {
  static const String routeName = "reclaim_settings_panel";

  const ReclaimSettingsPage({super.key});

  @override
  State<ReclaimSettingsPage> createState() => _ReclaimSettingsPageState();
}

class _ReclaimSettingsPageState extends State<ReclaimSettingsPage> {
  bool? _storageGranted;
  List<String> _provisionPaths = const [ProvisionService.defaultPath];
  File? _provisionFile;

  @override
  void initState() {
    super.initState();
    _refreshStorage();
  }

  Future<void> _refreshStorage() async {
    final granted = await ReclaimChannel.instance.hasStoragePermission();
    final candidates = await ProvisionService.candidates();
    final found = await ProvisionService.locate(storageGranted: granted);
    if (!mounted) return;
    setState(() {
      _storageGranted = granted;
      _provisionPaths = [for (final f in candidates) f.path];
      _provisionFile = found;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(color: Colors.white54);
    final l = reclaimL10n(context);

    return Column(
      children: [
        Text(l.reclaimSettingsTitle, style: theme.textTheme.titleLarge),
        const Divider(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _section(theme, l.reclaimSectionSetup),
                FocusableSettingsTile(
                  autofocus: true,
                  leading: const Icon(Icons.file_download_outlined),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.reclaimImportProvision, style: theme.textTheme.bodyMedium),
                      Text(_provisionFile?.path ?? l.reclaimProvisionNotFound(_provisionPaths.join(", ")), style: small),
                    ],
                  ),
                  onPressed: () => _confirmProvisionImport(context),
                ),
                FocusableSettingsTile(
                  leading: Icon(
                    _storageGranted == true ? Icons.folder_open : Icons.folder_off_outlined,
                    color: _storageGranted == true ? Colors.green : Colors.orange,
                  ),
                  title: Text(l.reclaimStorageAccess, style: theme.textTheme.bodyMedium),
                  trailing: Text(
                    _storageGranted == null ? "" : (_storageGranted! ? l.reclaimAllowed : l.reclaimAllow),
                    style: small,
                  ),
                  onPressed: () async {
                    await ReclaimChannel.instance.requestStoragePermission();
                    await _refreshStorage();
                  },
                ),
                FocusableSettingsTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.reclaimDiagnostics, style: theme.textTheme.bodyMedium),
                      Text(l.reclaimDiagnosticsHint, style: small),
                    ],
                  ),
                  onPressed: () => showReclaimDiagnostics(context),
                ),
                ..._homeScreenSection(context, theme, small),
                ..._inputsSection(context, theme, small),
                ..._systemSettingsSection(context, theme),
                if (ReclaimDevice.isFireOs) ..._fireOsSection(context, theme, small),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _homeScreenSection(BuildContext context, ThemeData theme, TextStyle? small) {
    final settings = context.watch<ReclaimSettings?>();
    final shortcuts = context.watch<ReclaimShortcutsService?>();
    if (settings == null || shortcuts == null) return const [];
    final l = reclaimL10n(context);
    return [
      _section(theme, l.reclaimSectionHomeScreen),
      RoundedSwitchListTile(
        value: settings.shortcutsRow,
        onChanged: settings.setShortcutsRow,
        title: Text(l.reclaimShortcutsRow, style: theme.textTheme.bodyMedium),
        secondary: const Icon(Icons.settings_suggest_outlined),
      ),
      if (settings.shortcutsRow) ...[
        FocusableSettingsTile(
          leading: const Icon(Icons.vertical_align_center),
          title: Text(l.reclaimRowPosition, style: theme.textTheme.bodyMedium),
          trailing: Text(rowPositionLabel(settings.shortcutsRowOrder, l), style: small),
          onPressed: () => _chooseRowPosition(context, settings.shortcutsRowOrder, settings.setShortcutsRowOrder),
        ),
        FocusableSettingsTile(
          leading: const Icon(Icons.checklist),
          title: Text(l.reclaimShortcutsInRow, style: theme.textTheme.bodyMedium),
          trailing: Text("${shortcuts.pick(settings.shortcutsRowItems).length}", style: small),
          onPressed: () => _chooseShortcuts(context, settings, shortcuts),
        ),
      ],
    ];
  }

  List<Widget> _inputsSection(BuildContext context, ThemeData theme, TextStyle? small) {
    final settings = context.watch<ReclaimSettings?>();
    final inputs = context.watch<ReclaimInputsService?>();
    if (settings == null || inputs == null) return const [];
    final hidden = settings.hiddenInputs;
    final entries = inputEntries(inputs.inputs, names: settings.inputNames);
    final l = reclaimL10n(context);
    return [
      _section(theme, l.reclaimSectionInputs),
      RoundedSwitchListTile(
        value: settings.inputsRow,
        onChanged: settings.setInputsRow,
        title: Text(l.reclaimInputsRow, style: theme.textTheme.bodyMedium),
        secondary: const Icon(Icons.settings_input_hdmi),
      ),
      if (settings.inputsRow)
        FocusableSettingsTile(
          leading: const Icon(Icons.vertical_align_center),
          title: Text(l.reclaimRowPosition, style: theme.textTheme.bodyMedium),
          trailing: Text(rowPositionLabel(settings.inputsRowOrder, l), style: small),
          onPressed: () => _chooseRowPosition(context, settings.inputsRowOrder, settings.setInputsRowOrder),
        ),
      for (final entry in entries)
        FocusableSettingsTile(
          leading: Icon(entry.input.icon, color: hidden.contains(entry.input.id) ? Colors.white38 : null),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.name, style: theme.textTheme.bodyMedium),
              Text([entry.input.label, if (entry.device.isNotEmpty) entry.device].join(" · "), style: small),
            ],
          ),
          trailing: Text(hidden.contains(entry.input.id) ? l.reclaimHidden : "", style: small),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => _InputDialog(entry: entry, settings: settings, inputs: inputs),
          ),
        ),
      if (inputs.loaded && entries.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(l.reclaimNoInputs, style: small),
        ),
      if (entries.isNotEmpty) ...[
        FocusableSettingsTile(
          leading: const Icon(Icons.swap_horiz),
          title: Text(l.reclaimSwitchingMethod, style: theme.textTheme.bodyMedium),
          trailing: Text(inputSwitchMethodLabel(settings.inputSwitchMethod, l), style: small),
          onPressed: () => _chooseSwitchMethod(context, settings),
        ),
        RoundedSwitchListTile(
          value: settings.backToDevice,
          onChanged: settings.setBackToDevice,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.reclaimBackToDevice, style: theme.textTheme.bodyMedium),
              Text(l.reclaimBackToDeviceHint, style: small),
            ],
          ),
          secondary: const Icon(Icons.keyboard_return),
        ),
      ],
    ];
  }

  Future<void> _chooseSwitchMethod(BuildContext context, ReclaimSettings settings) async {
    final current = settings.inputSwitchMethod;
    final l = reclaimL10n(context);
    final chosen = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l.reclaimSwitchingMethod),
        children: [
          for (final method in ReclaimSettings.inputSwitchMethods)
            ListTile(
              autofocus: method == current,
              leading: Icon(method == current ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              title: Text(inputSwitchMethodLabel(method, l)),
              subtitle: Text(inputSwitchMethodDescription(method, l)),
              onTap: () => Navigator.of(dialogContext).pop(method),
            ),
        ],
      ),
    );
    if (chosen != null) await settings.setInputSwitchMethod(chosen);
  }

  List<Widget> _systemSettingsSection(BuildContext context, ThemeData theme) {
    final shortcuts = context.watch<ReclaimShortcutsService?>();
    if (shortcuts == null || shortcuts.available.isEmpty) return const [];
    final l = reclaimL10n(context);
    return [
      _section(theme, l.reclaimSectionSystemSettings),
      for (final shortcut in shortcuts.available)
        FocusableSettingsTile(
          leading: Icon(shortcut.icon),
          title: Text(shortcut.label(l), style: theme.textTheme.bodyMedium),
          trailing: const Icon(Icons.open_in_new, size: 16),
          onPressed: () => shortcuts.open(shortcut),
        ),
    ];
  }

  List<Widget> _fireOsSection(BuildContext context, ThemeData theme, TextStyle? small) {
    final settings = context.watch<ReclaimSettings?>();
    final l = reclaimL10n(context);
    return [
      _section(theme, l.reclaimSectionFireOs),
      if (settings != null)
        FocusableSettingsTile(
          leading: const Icon(Icons.visibility_off_outlined),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.reclaimHideAmazonApps, style: theme.textTheme.bodyMedium),
              Text(l.reclaimHideAmazonAppsHint, style: small),
            ],
          ),
          onPressed: () async {
            final count = await autoHideApps(context.read<AppsService>(), settings,
                ownPackage: ReclaimDevice.packageName, ignoreSeen: true);
            if (context.mounted) {
              ScaffoldMessenger.maybeOf(context)
                  ?.showSnackBar(SnackBar(content: Text(l.reclaimHidAmazonApps('$count'))));
            }
          },
        ),
      const ReclaimFireOsHomeInfo(),
    ];
  }

  Future<void> _chooseRowPosition(BuildContext context, int current, Future<void> Function(int) onChosen) async {
    final l = reclaimL10n(context);
    final chosen = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l.reclaimRowPosition),
        children: [
          for (final order in rowPositions)
            ListTile(
              autofocus: order == current || (current > 3 && order == ReclaimSettings.bottom),
              leading: Icon(order == current ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              title: Text(rowPositionLabel(order, l)),
              onTap: () => Navigator.of(dialogContext).pop(order),
            ),
        ],
      ),
    );
    if (chosen != null) await onChosen(chosen);
  }

  Future<void> _chooseShortcuts(
      BuildContext context, ReclaimSettings settings, ReclaimShortcutsService shortcuts) async {
    final selected = settings.shortcutsRowItems.toSet();
    final l = reclaimL10n(context);
    final result = await showDialog<Set<String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.reclaimShortcutsInRow),
          content: SizedBox(
            width: 320,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final (index, shortcut) in shortcuts.available.indexed)
                  CheckboxListTile(
                    autofocus: index == 0,
                    value: selected.contains(shortcut.key),
                    secondary: Icon(shortcut.icon),
                    title: Text(shortcut.label(l)),
                    onChanged: (value) => setState(() {
                      value == true ? selected.add(shortcut.key) : selected.remove(shortcut.key);
                    }),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l.reclaimCancel)),
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(selected), child: Text(l.save)),
          ],
        ),
      ),
    );
    if (result != null) {
      // Keep the platform's order; the row shows them in that order anyway.
      await settings.setShortcutsRowItems([
        for (final shortcut in shortcuts.available)
          if (result.contains(shortcut.key)) shortcut.key
      ]);
    }
  }

  Widget _section(ThemeData theme, String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(title, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
      );

  Future<void> _confirmProvisionImport(BuildContext context) async {
    final l = reclaimL10n(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.reclaimImportProvisionQuestion),
        content: Text(l.reclaimImportProvisionWarning),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l.reclaimCancel)),
          TextButton(autofocus: true, onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l.reclaimImport)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    String message;
    try {
      // The launcher's own folder needs no permission; /sdcard/ReclaimLauncher does.
      var file = await ProvisionService.locate(storageGranted: false);
      if (file == null) {
        if (!await ReclaimChannel.instance.hasStoragePermission() &&
            !await ReclaimChannel.instance.requestStoragePermission()) {
          throw FileSystemException(l.reclaimStorageDenied);
        }
        file = await ProvisionService.locate(storageGranted: true);
      }
      if (file == null) {
        throw FileSystemException(l.reclaimNoProvision(_provisionPaths.join(", ")));
      }
      if (!context.mounted) return;
      final appsService = context.read<AppsService>();
      final provisionService = context.read<ProvisionService>();
      await provisionService.markTried(file);
      final result = await provisionService.importFile(
        file: file,
        settingsService: context.read<SettingsService>(),
        wallpaperService: context.read<WallpaperService>(),
      );
      await appsService.refreshState();
      message = result.summary();
    } on FileSystemException catch (e) {
      message = e.path == null && e.osError == null
          ? e.message
          : l.reclaimCouldNotRead(e.path ?? ProvisionService.defaultPath, e.osError?.message ?? e.message);
    } catch (e) {
      message = l.reclaimImportFailed('$e');
    }
    await _refreshStorage();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("provision.json"),
        content: Text(message),
        actions: [
          TextButton(autofocus: true, onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l.reclaimOk)),
        ],
      ),
    );
  }
}

/// Positions offered for the fork's home rows: section indexes, as in ReclaimHomeRows.
const List<int> rowPositions = [0, 1, 2, 3, ReclaimSettings.bottom];

String rowPositionLabel(int order, AppLocalizations l) => switch (order) {
      0 => l.reclaimRowTop,
      1 => l.reclaimRowAfter1,
      2 => l.reclaimRowAfter2,
      3 => l.reclaimRowAfter3,
      >= ReclaimSettings.bottom => l.reclaimRowBottom,
      _ => l.reclaimRowAfterN('$order'),
    };

/// Explains why Fire OS has no default-launcher or Home Button Fix settings.
class ReclaimFireOsHomeInfo extends StatelessWidget {
  const ReclaimFireOsHomeInfo({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Text(
          reclaimL10n(context).reclaimFireOsHomeInfo,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54),
          textAlign: TextAlign.center,
        ),
      );
}

String inputSwitchMethodLabel(String method, AppLocalizations l) => switch (method) {
      'amazon_player' => l.reclaimMethodAmazonPlayer,
      'tunenow' => "tvinput://tunenow",
      'tunenow_inputId' => l.reclaimMethodTunenowInputId,
      'tunenow_input_id' => l.reclaimMethodTunenowInputIdSnake,
      'passthrough' => l.reclaimMethodPassthrough,
      'tvview' => l.reclaimMethodTvview,
      _ => l.reclaimMethodAuto,
    };

String inputSwitchMethodDescription(String method, AppLocalizations l) => switch (method) {
      'amazon_player' => l.reclaimMethodAmazonPlayerDesc,
      'tunenow' => l.reclaimMethodTunenowDesc,
      'tunenow_inputId' => "tvinput://tunenow?inputId=<id>",
      'tunenow_input_id' => "tvinput://tunenow?input_id=<id>",
      'passthrough' => l.reclaimMethodPassthroughDesc,
      'tvview' => l.reclaimMethodTvviewDesc,
      _ => ReclaimSettings.inputSwitchAutoChain.map((m) => inputSwitchMethodLabel(m, l)).join(" → "),
    };

/// Rename, hide or try an input.
class _InputDialog extends StatefulWidget {
  final InputEntry entry;
  final ReclaimSettings settings;
  final ReclaimInputsService inputs;

  const _InputDialog({required this.entry, required this.settings, required this.inputs});

  @override
  State<_InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<_InputDialog> {
  late final TextEditingController _name =
      TextEditingController(text: widget.settings.inputNames[widget.entry.input.id] ?? '');
  late bool _shown = !widget.settings.hiddenInputs.contains(widget.entry.input.id);
  String? _tested;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final id = widget.entry.input.id;
    await widget.settings.setInputName(id, _name.text);
    await widget.settings.setInputHidden(id, !_shown);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final input = widget.entry.input;
    final l = reclaimL10n(context);
    return AlertDialog(
      title: Text(widget.entry.name),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: l.name, hintText: displayName(input, const {})),
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _save(),
            ),
            CheckboxListTile(
              autofocus: true,
              contentPadding: EdgeInsets.zero,
              value: _shown,
              title: Text(l.reclaimShowOnHomeScreen),
              onChanged: (value) => setState(() => _shown = value ?? true),
            ),
            Text(input.id, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white38)),
            if (_tested != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_tested!, style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            final strategy = await widget.inputs
                .switchTo(input, method: widget.settings.inputSwitchMethod, name: widget.entry.name);
            if (mounted && strategy != 'pending') {
              setState(() => _tested = strategy == null ? l.reclaimNoMethodCouldSwitch : l.reclaimStartedWith(strategy));
            }
          },
          child: Text(l.reclaimSwitchNow),
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.reclaimCancel)),
        TextButton(onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}
