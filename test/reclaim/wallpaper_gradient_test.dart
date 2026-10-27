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

import 'package:flauncher/gradients.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../mocks.mocks.dart';

class _PathProvider extends Fake with MockPlatformInterfaceMixin implements PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async => '.';
}

void main() {
  setUpAll(() => PathProviderPlatform.instance = _PathProvider());

  test('a gradient imported behind the service (provision.json) shows without a restart', () async {
    final settingsService = MockSettingsService();
    when(settingsService.timeBasedWallpaperEnabled).thenReturn(false);
    when(settingsService.gradientUuid).thenReturn(null);
    VoidCallback? onSettings;
    when(settingsService.addListener(any)).thenAnswer((i) => onSettings = i.positionalArguments.first as VoidCallback);
    final wallpaperService = WallpaperService(MockFLauncherChannel(), settingsService);
    await Future<void>.delayed(Duration.zero);
    expect(wallpaperService.gradient, FLauncherGradients.pitchBlack);

    var notified = 0;
    wallpaperService.addListener(() => notified++);
    // SettingsService.importSettingsMap writes the preference and notifies its own listeners only.
    when(settingsService.gradientUuid).thenReturn(FLauncherGradients.greatWhale.uuid);
    onSettings!();
    expect(notified, 1);
    expect(wallpaperService.gradient, FLauncherGradients.greatWhale);

    onSettings!(); // the same value again: nothing to redraw
    expect(notified, 1);
  });
}
