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

import 'package:flauncher/widgets/settings/settings_panel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'inputs.dart';
import 'reclaim_card.dart';
import 'reclaim_l10n.dart';
import 'reclaim_settings.dart';
import 'reclaim_settings_page.dart';
import 'settings_shortcuts.dart';

/// One of the fork's home screen rows. [order] is the index of the upstream section it goes
/// before; anything past the end puts it at the bottom.
class ReclaimHomeRow {
  final String id;
  final int order;
  final Widget Function(bool isFirstSection) build;

  const ReclaimHomeRow(this.id, this.order, this.build);
}

/// Places the fork's rows between upstream's sections. FLauncher._sections calls [addBefore] for
/// each section index and [addRest] at the end; that is the only hook in upstream's layout code.
class ReclaimHomeRows {
  final List<ReclaimHomeRow> _pending;

  ReclaimHomeRows(Iterable<ReclaimHomeRow> rows) : _pending = rows.toList() {
    // Stable sort: rows with the same order keep their listed order.
    final indexed = _pending.asMap().entries.toList()
      ..sort((a, b) {
        final byOrder = a.value.order.compareTo(b.value.order);
        return byOrder != 0 ? byOrder : a.key.compareTo(b.key);
      });
    _pending
      ..clear()
      ..addAll(indexed.map((e) => e.value));
  }

  /// The rows enabled in settings that have something to show. Watches the fork's providers
  /// from [context]; without them (upstream's widget tests) there are no rows.
  factory ReclaimHomeRows.of(BuildContext context) {
    final settings = context.watch<ReclaimSettings?>();
    final shortcuts = context.watch<ReclaimShortcutsService?>();
    final inputs = context.watch<ReclaimInputsService?>();
    final rows = <ReclaimHomeRow>[];
    if (settings != null && inputs != null && settings.inputsRow) {
      final entries = inputEntries(inputs.inputs, names: settings.inputNames, hidden: settings.hiddenInputs);
      if (entries.isNotEmpty) {
        rows.add(ReclaimHomeRow('inputs', settings.inputsRowOrder,
            (first) => InputsRow(key: const Key('reclaim_inputs_row'), entries: entries, isFirstSection: first)));
      }
    }
    if (settings != null && shortcuts != null && settings.shortcutsRow) {
      final items = shortcuts.pick(settings.shortcutsRowItems);
      if (items.isNotEmpty) {
        rows.add(ReclaimHomeRow('shortcuts', settings.shortcutsRowOrder,
            (first) => SettingsShortcutsRow(key: const Key('reclaim_shortcuts_row'), shortcuts: items, isFirstSection: first)));
      }
    }
    return ReclaimHomeRows(rows);
  }

  bool get isEmpty => _pending.isEmpty;

  /// Adds the rows due before upstream section [index] to [children]. Returns whether any were
  /// added, so the caller can mark the first section as taken.
  bool addBefore(int index, List<Widget> children, {required bool isFirstSection}) =>
      _add(children, isFirstSection, (row) => row.order <= index);

  /// Adds every row not placed yet.
  bool addRest(List<Widget> children, {required bool isFirstSection}) => _add(children, isFirstSection, (_) => true);

  bool _add(List<Widget> children, bool isFirstSection, bool Function(ReclaimHomeRow) due) {
    var added = false;
    while (_pending.isNotEmpty && due(_pending.first)) {
      children.add(_pending.removeAt(0).build(isFirstSection && !added));
      added = true;
    }
    return added;
  }
}

/// Opens the launcher settings on the fork's page, from a long press on a fork row.
void openReclaimSettings(BuildContext context) => showDialog(
      context: context,
      builder: (_) => const SettingsPanel(initialRoute: ReclaimSettingsPage.routeName),
    );

class SettingsShortcutsRow extends StatelessWidget {
  final List<SettingsShortcut> shortcuts;
  final bool isFirstSection;

  const SettingsShortcutsRow({super.key, required this.shortcuts, this.isFirstSection = false});

  @override
  Widget build(BuildContext context) => ReclaimRow(
        title: reclaimL10n(context).reclaimSectionSystemSettings,
        cards: [
          for (final shortcut in shortcuts)
            ReclaimCard(
              key: ValueKey('shortcut_${shortcut.key}'),
              icon: shortcut.icon,
              label: shortcut.label(reclaimL10n(context)),
              handleUpNavigationToSettings: isFirstSection,
              onPressed: () => context.read<ReclaimShortcutsService>().open(shortcut),
              onMenu: () => openReclaimSettings(context),
            ),
        ],
      );
}

class InputsRow extends StatelessWidget {
  final List<InputEntry> entries;
  final bool isFirstSection;

  const InputsRow({super.key, required this.entries, this.isFirstSection = false});

  @override
  Widget build(BuildContext context) => ReclaimRow(
        title: reclaimL10n(context).inputs,
        cards: [
          for (final entry in entries)
            ReclaimCard(
              key: ValueKey('input_${entry.input.id}'),
              icon: entry.input.icon,
              label: entry.name,
              subtitle: entry.subtitle(reclaimL10n(context).reclaimStandby),
              dimmed: entry.dimmed,
              handleUpNavigationToSettings: isFirstSection,
              onPressed: () => context.read<ReclaimInputsService>().switchTo(entry.input,
                  method: context.read<ReclaimSettings?>()?.inputSwitchMethod, name: entry.name),
              onMenu: () => openReclaimSettings(context),
            ),
        ],
      );
}
