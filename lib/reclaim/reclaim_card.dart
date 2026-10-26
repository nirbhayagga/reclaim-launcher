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

import 'package:flauncher/actions.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/app_card_keys.dart';
import 'package:flauncher/widgets/focus_keyboard_listener.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// A small 16:9 tile with an icon and a label, used by the fork's home rows (settings
/// shortcuts, HDMI inputs). Same keys as app cards: OK opens, long OK or Menu opens [onMenu],
/// Up from the first row moves to the status bar.
class ReclaimCard extends StatefulWidget {
  static const double height = 76;
  static const double width = height * 16 / 9;

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onPressed;
  final VoidCallback? onMenu;
  final bool handleUpNavigationToSettings;
  final FocusNode? focusNode;

  /// Drawn faded: an HDMI port with nothing plugged in. Still focusable and pressable.
  final bool dimmed;

  const ReclaimCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.subtitle,
    this.onMenu,
    this.handleUpNavigationToSettings = false,
    this.focusNode,
    this.dimmed = false,
  });

  @override
  State<ReclaimCard> createState() => _ReclaimCardState();
}

class _ReclaimCardState extends State<ReclaimCard> {
  FocusNode? _ownNode;
  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode());
  bool _focused = false;

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  void _onFocusChange(bool focused) {
    setState(() => _focused = focused);
    if (focused) {
      Scrollable.ensureVisible(context,
          alignment: 0.5, curve: Curves.easeInOut, duration: const Duration(milliseconds: 100));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService?>();
    final accent = settings?.accentColor ?? Theme.of(context).colorScheme.primary;
    final highlighted = _focused && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final radius = BorderRadius.circular(8);
    final hasSubtitle = widget.subtitle != null && widget.subtitle!.isNotEmpty;

    return FocusKeyboardListener(
      onPressed: (key) {
        if (key == LogicalKeyboardKey.arrowUp && widget.handleUpNavigationToSettings) {
          Actions.maybeInvoke(context, const MoveFocusToSettingsIntent());
          return KeyEventResult.handled;
        }
        if (AppCardKeys.validationKeys.contains(key)) {
          widget.onPressed();
          return KeyEventResult.handled;
        }
        if (AppCardKeys.menuKeys.contains(key) && widget.onMenu != null) {
          widget.onMenu!();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      onLongPress: (key) {
        if (widget.onMenu != null &&
            (AppCardKeys.longPressableKeys.contains(key) || AppCardKeys.menuKeys.contains(key))) {
          widget.onMenu!();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      builder: (context) => InkWell(
        focusNode: _node,
        onFocusChange: _onFocusChange,
        onTap: widget.onPressed,
        onLongPress: widget.onMenu,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        borderRadius: radius,
        child: AnimatedScale(
          scale: highlighted ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: Opacity(
            opacity: widget.dimmed && !highlighted ? 0.45 : 1.0,
            child: Container(
              width: ReclaimCard.width,
              height: ReclaimCard.height,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: radius,
                color: highlighted ? const Color(0xEE1E1F22) : const Color(0xCC111214),
                border: Border.all(
                  color: highlighted ? accent : Colors.white.withOpacity(0.08),
                  width: highlighted ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icon, size: hasSubtitle ? 20 : 24, color: highlighted ? Colors.white : Colors.white70),
                  SizedBox(height: hasSubtitle ? 3 : 6),
                  Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (hasSubtitle)
                    Text(
                      widget.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white54),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A titled horizontal row of [ReclaimCard]s, laid out like upstream's category rows.
class ReclaimRow extends StatelessWidget {
  final String title;
  final List<Widget> cards;

  const ReclaimRow({super.key, required this.title, required this.cards});

  @override
  Widget build(BuildContext context) {
    final showTitle = context.select<SettingsService?, bool>((s) => s?.showCategoryTitles ?? true);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle)
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 8),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  shadows: [const Shadow(color: Colors.black54, offset: Offset(1, 1), blurRadius: 8)],
                ),
              ),
            ),
          SizedBox(
            height: ReclaimCard.height + 16,
            child: ListView.builder(
              clipBehavior: Clip.none,
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.all(8),
              scrollDirection: Axis.horizontal,
              itemCount: cards.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: cards[index],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
