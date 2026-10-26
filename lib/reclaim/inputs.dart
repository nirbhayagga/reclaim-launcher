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

import 'package:flutter/material.dart';

import 'reclaim_channel.dart';

/// A passthrough input from TvInputManager: an HDMI port, or an HDMI-CEC device behind one.
class TvInput {
  // TvInputInfo.TYPE_* values.
  static const int typeComposite = 1001;
  static const int typeComponent = 1004;
  static const int typeVga = 1005;
  static const int typeDvi = 1006;
  static const int typeHdmi = 1007;
  static const int typeDisplayPort = 1008;

  final String id;
  final int type;

  /// The system label ("HDMI 1") and the label set in the TV's own settings, if any.
  final String label;
  final String customLabel;

  /// For an HDMI-CEC device, the id of the port it is connected to.
  final String parentId;

  /// Hidden in the TV's own input settings.
  final bool systemHidden;

  const TvInput({
    required this.id,
    this.type = typeHdmi,
    required this.label,
    this.customLabel = '',
    this.parentId = '',
    this.systemHidden = false,
  });

  factory TvInput.fromMap(Map<String, dynamic> map) => TvInput(
        id: map['id'] as String,
        type: (map['type'] as num?)?.toInt() ?? typeHdmi,
        label: map['label'] as String? ?? map['id'] as String,
        customLabel: map['customLabel'] as String? ?? '',
        parentId: map['parentId'] as String? ?? '',
        systemHidden: map['hidden'] == true,
      );

  bool get isPort => parentId.isEmpty;

  IconData get icon => switch (type) {
        typeHdmi => Icons.settings_input_hdmi,
        typeComponent || typeComposite => Icons.settings_input_component,
        typeVga || typeDvi || typeDisplayPort => Icons.settings_input_svideo,
        _ => Icons.input,
      };
}

/// One card of the inputs row: a port, with the name it shows and the CEC device behind it.
class InputEntry {
  final TvInput input;
  final String name;
  final String device;

  const InputEntry(this.input, this.name, {this.device = ''});
}

/// Builds the inputs row: ports only (CEC devices become the subtitle of their port), without the
/// ones hidden here or in the TV's settings, named by [names] (id to name), then the TV's custom
/// label, then the system label, and sorted naturally ("HDMI 2" before "HDMI 10").
List<InputEntry> inputEntries(List<TvInput> inputs, {Map<String, String> names = const {}, Set<String> hidden = const {}}) {
  final devices = <String, String>{};
  for (final input in inputs) {
    if (!input.isPort) devices.putIfAbsent(input.parentId, () => _systemName(input));
  }
  final entries = [
    for (final input in inputs)
      if (input.isPort && !input.systemHidden && !hidden.contains(input.id))
        InputEntry(input, displayName(input, names), device: devices[input.id] ?? '')
  ];
  entries.sort((a, b) => naturalCompare(a.input.label, b.input.label));
  return entries;
}

String displayName(TvInput input, Map<String, String> names) {
  final custom = names[input.id];
  return custom != null && custom.isNotEmpty ? custom : _systemName(input);
}

String _systemName(TvInput input) => input.customLabel.isNotEmpty ? input.customLabel : input.label;

/// Compares strings with runs of digits as numbers.
int naturalCompare(String a, String b) {
  final re = RegExp(r'(\d+)|(\D+)');
  final pa = re.allMatches(a.toLowerCase()).map((m) => m[0]!).toList();
  final pb = re.allMatches(b.toLowerCase()).map((m) => m[0]!).toList();
  for (var i = 0; i < pa.length && i < pb.length; i++) {
    final na = int.tryParse(pa[i]);
    final nb = int.tryParse(pb[i]);
    final c = na != null && nb != null ? na.compareTo(nb) : pa[i].compareTo(pb[i]);
    if (c != 0) return c;
  }
  return pa.length.compareTo(pb.length);
}

/// The TV's passthrough inputs, loaded from the platform.
class ReclaimInputsService extends ChangeNotifier {
  final ReclaimChannel _channel;
  List<TvInput> _inputs = const [];
  bool _loaded = false;

  ReclaimInputsService({ReclaimChannel? channel}) : _channel = channel ?? ReclaimChannel.instance {
    refresh();
  }

  List<TvInput> get inputs => _inputs;
  bool get loaded => _loaded;

  Future<void> refresh() async {
    final list = await _channel.getInputs();
    _inputs = [
      for (final map in list)
        if (map['id'] is String) TvInput.fromMap(map)
    ];
    _loaded = true;
    notifyListeners();
  }

  /// Switches to [input]. [name] is what the launcher calls it, shown by the built-in player.
  /// Returns the strategy that worked, or null.
  Future<String?> switchTo(TvInput input, {String? method, String? name}) async {
    final strategy = await _channel.switchInput(input.id, method: method, name: name);
    debugPrint('Reclaim: input ${input.id} via ${strategy ?? 'nothing'}');
    return strategy;
  }
}
