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

import 'package:flauncher/reclaim/image_tools.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fitWithin scales down keeping the aspect ratio', () {
    expect(fitWithin(4000, 3000, 640, 360), (width: 480, height: 360));
    expect(fitWithin(1920, 1080, 640, 360), (width: 640, height: 360));
    expect(fitWithin(3000, 1000, 640, 360), (width: 640, height: 213));
  });

  test('fitWithin never scales up', () {
    expect(fitWithin(320, 180, 640, 360), (width: 320, height: 180));
  });
}
