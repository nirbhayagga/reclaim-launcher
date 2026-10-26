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

import 'dart:io';
import 'dart:ui' as ui;

/// Scales (width, height) down to fit inside (maxWidth, maxHeight), keeping the aspect ratio.
/// Never scales up.
({int width, int height}) fitWithin(int width, int height, int maxWidth, int maxHeight) {
  if (width <= 0 || height <= 0) return (width: width, height: height);
  final scale = [maxWidth / width, maxHeight / height, 1.0].reduce((a, b) => a < b ? a : b);
  return (
    width: (width * scale).round().clamp(1, width),
    height: (height * scale).round().clamp(1, height),
  );
}

/// Decodes [source] at no more than [maxWidth]x[maxHeight] and writes it to [target] as PNG.
///
/// App cards decode custom banners at their stored size, so a phone photo picked as a banner
/// would otherwise cost tens of MB of RAM per card.
Future<void> saveDownscaledPng(File source, File target, {int maxWidth = 640, int maxHeight = 360}) async {
  // fromFilePath hands the file to the engine directly: fromUint8List would hold the whole file
  // on the Dart heap as well as in the engine's buffer while it's decoded.
  final buffer = await ui.ImmutableBuffer.fromFilePath(source.path);
  final descriptor = await ui.ImageDescriptor.encoded(buffer);
  final size = fitWithin(descriptor.width, descriptor.height, maxWidth, maxHeight);
  final codec = await descriptor.instantiateCodec(targetWidth: size.width, targetHeight: size.height);
  try {
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    frame.image.dispose();
    if (data == null) throw const FileSystemException('Could not encode the picture');
    await target.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
  } finally {
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();
  }
}
