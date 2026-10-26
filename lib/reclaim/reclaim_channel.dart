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
import 'package:flutter/services.dart';

/// Root navigator of the app, so fork code (file picker, Home handling) can show and close
/// dialogs without a BuildContext. Set on the MaterialApp in flauncher_app.dart.
final GlobalKey<NavigatorState> reclaimNavigatorKey = GlobalKey<NavigatorState>();

/// The root navigator's context, or null before the app is running (and in unit tests).
BuildContext? reclaimNavigatorContext() {
  try {
    return reclaimNavigatorKey.currentContext;
  } catch (_) {
    return null; // no WidgetsBinding yet
  }
}

/// What the platform side knows about the device. Loaded once at startup; the defaults
/// (not Fire OS) are what widget tests see.
class ReclaimDevice {
  static bool isFireOs = false;
  static int sdkInt = 0;
  static String model = '';
  static String packageName = 'dev.nirb.reclaim.launcher';

  static String manufacturer = '';

  static Future<void> load([ReclaimChannel? channel]) async {
    final info = await (channel ?? ReclaimChannel.instance).getDeviceInfo();
    isFireOs = info['isFireOs'] == true;
    sdkInt = (info['sdkInt'] as num?)?.toInt() ?? 0;
    model = info['model'] as String? ?? '';
    manufacturer = info['manufacturer'] as String? ?? '';
    packageName = info['packageName'] as String? ?? packageName;
  }
}

/// Dart side of ReclaimPlugin.java. Every call is safe to make in tests or on a platform without
/// the plugin: failures come back as empty/false values instead of exceptions.
class ReclaimChannel {
  static const MethodChannel _channel = MethodChannel('dev.nirb.reclaim/method');
  static final ReclaimChannel instance = ReclaimChannel();

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('ReclaimChannel.$method failed: ${e.message}');
      return null;
    }
  }

  Future<Map<String, dynamic>> getDeviceInfo() async {
    final map = await _invoke<Map<dynamic, dynamic>>('getDeviceInfo');
    return map?.cast<String, dynamic>() ?? const {};
  }

  /// The command the launcher was started with by ReclaimCommandReceiver (`importProvision`),
  /// once; '' when there is none or on a warm start (then it arrives through [setCommandHandler]).
  Future<String> takeLaunchCommand() async => await _invoke<String>('takeLaunchCommand') ?? '';

  Future<bool> hasStoragePermission() async => await _invoke<bool>('hasStoragePermission') ?? false;

  /// Shows the system permission dialog if needed. Resolves to whether access is granted.
  Future<bool> requestStoragePermission() async => await _invoke<bool>('requestStoragePermission') ?? false;

  /// System settings shortcuts whose intents resolve on this device, in display order:
  /// `[{key, action, component}]`.
  Future<List<Map<String, dynamic>>> getSettingsShortcuts() async {
    final list = await _invoke<List<dynamic>>('getSettingsShortcuts');
    return [for (final item in list ?? const []) (item as Map).cast<String, dynamic>()];
  }

  Future<bool> openSettingsShortcut(String key) async =>
      await _invoke<bool>('openSettingsShortcut', key) ?? false;

  /// Passthrough (HDMI etc.) inputs: `[{id, type, label, customLabel, parentId, hidden, state}]`.
  Future<List<Map<String, dynamic>>> getInputs() async {
    final list = await _invoke<List<dynamic>>('getInputs');
    return [for (final item in list ?? const []) (item as Map).cast<String, dynamic>()];
  }

  /// Switches to input [id]. [method] is `auto` or a single strategy; null uses the saved setting.
  /// [name] labels the input in the built-in player's messages; null uses the system label.
  /// Resolves to the strategy that started an activity, or null if none did.
  Future<String?> switchInput(String id, {String? method, String? name}) async {
    final result =
        await _invoke<Map<dynamic, dynamic>>('switchInput', {'id': id, 'method': method, 'name': name});
    return result?['ok'] == true ? result!['strategy'] as String? : null;
  }

  // --- Calls from the platform side ----------------------------------------------------------

  /// Handlers by method name for calls the platform side makes (see ReclaimPlugin.java). One
  /// channel has one handler, so they are dispatched from here.
  static final Map<String, void Function(Map<dynamic, dynamic> args)> _handlers = {};

  static void _setHandler(String method, void Function(Map<dynamic, dynamic> args)? handler) {
    if (handler == null) {
      _handlers.remove(method);
    } else {
      _handlers[method] = handler;
    }
    _channel.setMethodCallHandler(_handlers.isEmpty
        ? null
        : (call) async {
            final args = call.arguments is Map ? call.arguments as Map : const <dynamic, dynamic>{};
            _handlers[call.method]?.call(args);
            return null;
          });
  }

  /// Called when the launcher activity receives a new MAIN intent: the Home button (or Fire OS
  /// HomeRedirect) while it is running. [alreadyHome] is true when the launcher had window focus,
  /// i.e. Home was pressed on the home screen itself rather than in another app.
  static void setHomePressedHandler(void Function(bool alreadyHome)? handler) =>
      _setHandler('homePressed', handler == null ? null : (args) => handler(args['alreadyHome'] == true));

  /// Called when TvInputManager reports an input added, removed, changed, or plugged in or out.
  static void setInputsChangedHandler(void Function()? handler) =>
      _setHandler('inputsChanged', handler == null ? null : (_) => handler());

  /// Called with a command from ReclaimCommandReceiver (an ADB broadcast) while the launcher runs.
  static void setCommandHandler(void Function(String command)? handler) =>
      _setHandler('command', handler == null ? null : (args) => handler('${args['command'] ?? ''}'));
}
