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

import 'package:flauncher/reclaim/diagnostics.dart';
import 'package:flauncher/reclaim/inputs.dart';
import 'package:flauncher/reclaim/reclaim_startup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the report lists versions, provision files, inputs with state and the settings', () {
    const diagnostics = ReclaimDiagnostics(
      version: '0.1.0+1',
      packageName: 'dev.nirb.reclaim.launcher',
      device: 'Amazon AFTKMST12',
      sdkInt: 25,
      isFireOs: true,
      storageGranted: true,
      provisionFiles: [
        (path: '/sdcard/Android/data/dev.nirb.reclaim.launcher/files/provision.json', exists: false),
        (path: '/sdcard/ReclaimLauncher/provision.json', exists: true),
      ],
      importedAt: '2026-10-26T10:00:00',
      lastTried: '/sdcard/ReclaimLauncher/provision.json|1|2',
      inputs: [
        TvInput(id: 'hw/HDMI1', label: 'HDMI 1', customLabel: 'Console', state: 'standby'),
        TvInput(id: 'cec/1', label: 'Blu-ray', parentId: 'hw/HDMI1', systemHidden: true),
      ],
      switchMethod: 'tvview',
      backToDevice: true,
      shortcuts: ['settings (android.settings.SETTINGS)'],
      imageCacheBytes: 5 * 1048576,
      imageCacheMaxBytes: 20 * 1048576,
      settings: {'reclaim_inputs_row': true},
    );

    final report = diagnostics.report();

    expect(report, contains('Reclaim Launcher 0.1.0+1 (dev.nirb.reclaim.launcher)'));
    expect(report, contains('Device: Amazon AFTKMST12, Android API 25, Fire OS: yes'));
    expect(report, contains('/sdcard/ReclaimLauncher/provision.json: found'));
    expect(report, contains('files/provision.json: none'));
    expect(report, contains('last imported: 2026-10-26T10:00:00'));
    expect(report, contains('Inputs (2), switching: tvview, Back to device: on'));
    expect(report, contains('hw/HDMI1: HDMI 1 / Console, standby'));
    expect(report, contains('cec/1: Blu-ray (behind hw/HDMI1), hidden by the TV'));
    expect(report, contains('Image cache: 5.0 of 20.0 MiB'));
    expect(report, contains('reclaim_inputs_row = true'));
  });

  test('the ADB command name is shared with the receiver', () {
    expect(ReclaimStartup.importProvisionCommand, 'importProvision');
  });
}
