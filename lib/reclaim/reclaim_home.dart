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

import 'package:flauncher/providers/launcher_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'inputs.dart';
import 'reclaim_channel.dart';

/// Wraps the home screen body and handles the Home button while the launcher is running.
///
/// Home pressed on the home screen itself closes any open panel or dialog, scrolls every row
/// back to the start and focuses the first card, like the stock Android TV home. Home pressed in
/// another app only closes panels left open, so the focus stays on the app that was launched.
class ReclaimHomeShell extends StatefulWidget {
  final Widget child;

  const ReclaimHomeShell({super.key, required this.child});

  @override
  State<ReclaimHomeShell> createState() => _ReclaimHomeShellState();
}

class _ReclaimHomeShellState extends State<ReclaimHomeShell> with WidgetsBindingObserver {
  /// The mounted shell. The Back-button clock view unmounts the home body, so the Home handler
  /// itself lives outside the widget.
  static _ReclaimHomeShellState? _current;

  final FocusNode _scope = FocusNode(debugLabel: 'ReclaimHomeShell', canRequestFocus: false, skipTraversal: true);

  @override
  void initState() {
    super.initState();
    _current = this;
    ReclaimChannel.setHomePressedHandler(onHomePressed);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (identical(_current, this)) _current = null;
    _scope.dispose();
    super.dispose();
  }

  /// Back in front (from an app, an input, standby): the inputs may have changed meanwhile, and
  /// not every TV reports that, so ask again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      Provider.of<ReclaimInputsService?>(context, listen: false)?.refresh();
    }
  }

  Future<void> _resetToStart() async {
    if (!mounted) return;
    void visit(Element element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        final position = (element.state as ScrollableState).position;
        if (position.hasContentDimensions && position.pixels != position.minScrollExtent) {
          position.jumpTo(position.minScrollExtent);
        }
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    // Rows build their first cards again after the jump; wait for that before focusing.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    firstFocusable(_scope)?.requestFocus();
  }

  @override
  Widget build(BuildContext context) => Focus(focusNode: _scope, child: widget.child);
}

/// Handles a Home press: closes dialogs and panels, leaves the Back-button clock view and, when
/// Home was pressed on the home screen itself, resets the home screen to its start.
@visibleForTesting
Future<void> onHomePressed(bool alreadyHome) async {
  reclaimNavigatorKey.currentState?.popUntil((route) => route.isFirst);
  final context = reclaimNavigatorContext();
  final launcherState = context == null ? null : Provider.of<LauncherState?>(context, listen: false);
  if (launcherState != null && !launcherState.launcherVisible) {
    launcherState.toggleLauncherVisibility();
    await WidgetsBinding.instance.endOfFrame; // the home body mounts again
  }
  if (alreadyHome) await _ReclaimHomeShellState._current?._resetToStart();
}

/// The top-left focusable descendant of [scope]: the first card of the first row.
@visibleForTesting
FocusNode? firstFocusable(FocusNode scope) {
  FocusNode? best;
  Rect? bestRect;
  for (final node in scope.traversalDescendants) {
    if (!node.canRequestFocus || node.context == null) continue;
    final rect = node.rect;
    if (rect.isEmpty) continue;
    // Cards in one row share a top edge, give or take the focus zoom.
    const rowTolerance = 12.0;
    if (bestRect == null ||
        rect.top < bestRect.top - rowTolerance ||
        ((rect.top - bestRect.top).abs() <= rowTolerance && rect.left < bestRect.left)) {
      best = node;
      bestRect = rect;
    }
  }
  return best;
}
