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

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the launcher's own licence (GPL-3.0-or-later, from the bundled LICENSE file) to the
/// Open-source licenses page, under the three names in the attribution chain. The pub packages'
/// licences are collected by Flutter itself.
void registerReclaimLicenses() {
  LicenseRegistry.addLicense(() async* {
    try {
      final text = await rootBundle.loadString('LICENSE');
      yield LicenseEntryWithLineBreaks(const ['Reclaim Launcher', 'LTvLauncher', 'FLauncher'], text);
    } catch (e) {
      debugPrint('Reclaim: LICENSE asset missing: $e');
    }
  });
}
