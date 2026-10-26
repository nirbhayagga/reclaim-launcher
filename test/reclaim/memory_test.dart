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

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flauncher/reclaim/memory.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<File> _png(Directory dir, int width, int height) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), Paint()..color = Colors.teal);
  final image = await recorder.endRecording().toImage(width, height);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return File('${dir.path}/wallpaper.png')..writeAsBytesSync(bytes!.buffer.asUint8List());
}

Future<void> _setLifecycle(WidgetTester tester, List<AppLifecycleState> states) async {
  for (final state in states) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pump();
}

void main() {
  test('wallpaperDecodeSize uses physical pixels capped at 1920 wide', () {
    expect(wallpaperDecodeSize(const Size(960, 540), 2), (width: 1920, height: 1080));
    expect(wallpaperDecodeSize(const Size(1920, 1080), 2), (width: 1920, height: 1080));
    expect(wallpaperDecodeSize(const Size(800, 600), 1), (width: 800, height: 600));
  });

  test('coverDecodeSize keeps the screen covered and never upscales', () {
    expect(coverDecodeSize(3840, 2160, 1920, 1080), (width: 1920, height: 1080));
    expect(coverDecodeSize(4000, 3000, 1920, 1080), (width: 1920, height: 1440));
    expect(coverDecodeSize(1080, 1920, 1920, 1080), isNull); // portrait: needs all its width
    expect(coverDecodeSize(6000, 1000, 1920, 1080), isNull); // panorama: needs all its height
    expect(coverDecodeSize(1280, 720, 1920, 1080), isNull);
  });

  test('CoverFileImage keys include size and version', () {
    final file = File('/sdcard/w.jpg');
    expect(CoverFileImage(file, width: 10, height: 10), CoverFileImage(file, width: 10, height: 10));
    expect(CoverFileImage(file, width: 10, height: 10, version: 1) == CoverFileImage(file, width: 10, height: 10),
        isFalse);
  });

  testWidgets('CoverFileImage decodes just large enough to cover', (tester) async {
    final dir = Directory.systemTemp.createTempSync('reclaim_memory');
    addTearDown(() => dir.deleteSync(recursive: true));

    final image = await tester.runAsync(() async {
      final file = await _png(dir, 400, 100);
      final stream = CoverFileImage(file, width: 80, height: 40).resolve(ImageConfiguration.empty);
      final info = await (() {
        final completer = Completer<ImageInfo>();
        stream.addListener(ImageStreamListener((info, _) => completer.complete(info),
            onError: (e, s) => completer.completeError(e, s)));
        return completer.future;
      })();
      return info.image;
    });

    // Scale max(80 / 400, 40 / 100) = 0.4.
    expect(image!.width, 160);
    expect(image.height, 40);
  });

  testWidgets('wallpaper is released after a while in the background and comes back', (tester) async {
    final provider = MemoryImage(kTransparentImage);
    await tester.pumpWidget(MaterialApp(home: ReclaimWallpaperImage(image: provider)));
    expect(find.byType(Image), findsOneWidget);

    await _setLifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]);
    await tester.pump(const Duration(seconds: 30));
    expect(find.byType(Image), findsOneWidget, reason: 'short trips keep it');

    await tester.pump(const Duration(seconds: 31));
    expect(find.byType(Image), findsNothing);

    await _setLifecycle(tester, [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('returning before the delay keeps the wallpaper', (tester) async {
    await tester.pumpWidget(MaterialApp(home: ReclaimWallpaperImage(image: MemoryImage(kTransparentImage))));
    await _setLifecycle(tester, [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]);
    await tester.pump(const Duration(seconds: 10));
    await _setLifecycle(tester, [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await tester.pump(const Duration(seconds: 120));
    expect(find.byType(Image), findsOneWidget);
  });
}

/// A 1x1 transparent PNG.
final kTransparentImage = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);
