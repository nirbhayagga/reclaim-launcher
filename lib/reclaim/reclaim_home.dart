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

class _ReclaimHomeShellState extends State<ReclaimHomeShell> {
  final FocusNode _scope = FocusNode(debugLabel: 'ReclaimHomeShell', canRequestFocus: false, skipTraversal: true);

  @override
  void initState() {
    super.initState();
    ReclaimChannel.setHomePressedHandler(_onHomePressed);
  }

  @override
  void dispose() {
    ReclaimChannel.setHomePressedHandler(null);
    _scope.dispose();
    super.dispose();
  }

  void _onHomePressed(bool alreadyHome) {
    if (!mounted) return;
    reclaimNavigatorKey.currentState?.popUntil((route) => route.isFirst);
    final launcherState = context.read<LauncherState?>();
    if (launcherState != null && !launcherState.launcherVisible) {
      launcherState.toggleLauncherVisibility(); // leave the Back-button clock view
    }
    if (alreadyHome) _resetToStart();
  }

  Future<void> _resetToStart() async {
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
