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
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Image cache bounds. Fire TV Edition TVs have 1.5 GB of RAM shared with the TV's own video
/// pipeline, and Fire OS kills the launcher in the background when memory runs short, which
/// shows as a slow cold start on Home.
///
/// The budget: the wallpaper, decoded at 1920x1080 RGBA, is 7.9 MiB; app banners are 320x180
/// (225 KiB) to 640x360 (900 KiB), icons up to 192x192 (144 KiB). 20 MiB holds the wallpaper
/// plus 13 to 50 banners, more than a debloated TV shows at once. Images on screen stay decoded
/// regardless (Flutter keeps live images outside these bounds), so a smaller cache only means
/// re-decoding banners that scrolled away. Upstream used 35 MiB and 80 entries.
const int reclaimImageCacheBytes = 20 << 20;
const int reclaimImageCacheEntries = 60;

/// Wallpapers are never decoded wider than this, even on a 4K surface: the launcher renders at
/// 1080p on Fire OS and a 4K RGBA wallpaper alone would take 32 MiB.
const int maxWallpaperWidth = 1920;

/// The decode size for a full-screen image: the screen in physical pixels, capped at
/// [maxWallpaperWidth] wide.
({int width, int height}) wallpaperDecodeSize(Size logicalSize, double devicePixelRatio) {
  var width = logicalSize.width * devicePixelRatio;
  var height = logicalSize.height * devicePixelRatio;
  if (width > maxWallpaperWidth) {
    height = height * maxWallpaperWidth / width;
    width = maxWallpaperWidth.toDouble();
  }
  return (width: math.max(1, width.round()), height: math.max(1, height.round()));
}

/// The size to decode a [width]x[height] image at so it still covers [targetWidth]x[targetHeight]
/// (BoxFit.cover) without upscaling, or null to decode at full size.
({int width, int height})? coverDecodeSize(int width, int height, int targetWidth, int targetHeight) {
  if (width <= 0 || height <= 0) return null;
  final scale = math.max(targetWidth / width, targetHeight / height);
  if (scale >= 1) return null;
  return (width: math.max(1, (width * scale).round()), height: math.max(1, (height * scale).round()));
}

/// A file image decoded just large enough to cover [width]x[height]. [version] is part of the
/// cache key, because WallpaperService replaces wallpaper files in place.
@immutable
class CoverFileImage extends ImageProvider<CoverFileImage> {
  final File file;
  final int width;
  final int height;
  final int version;

  const CoverFileImage(this.file, {required this.width, required this.height, this.version = 0});

  @override
  Future<CoverFileImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture<CoverFileImage>(this);

  @override
  ImageStreamCompleter loadImage(CoverFileImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(
        codec: _load(key, decode),
        scale: 1.0,
        debugLabel: key.file.path,
        informationCollector: () => <DiagnosticsNode>[ErrorDescription('Path: ${file.path}')],
      );

  Future<ui.Codec> _load(CoverFileImage key, ImageDecoderCallback decode) async {
    if (await key.file.length() == 0) {
      PaintingBinding.instance.imageCache.evict(key);
      throw StateError('${key.file.path} is empty and cannot be loaded as an image.');
    }
    // Read natively, without a copy of the compressed file on the Dart heap.
    final buffer = await ui.ImmutableBuffer.fromFilePath(key.file.path);
    return decode(buffer, getTargetSize: (intrinsicWidth, intrinsicHeight) {
      final size = coverDecodeSize(intrinsicWidth, intrinsicHeight, key.width, key.height);
      return size == null
          ? const ui.TargetImageSize()
          : ui.TargetImageSize(width: size.width, height: size.height);
    });
  }

  @override
  bool operator ==(Object other) =>
      other is CoverFileImage &&
      other.file.path == file.path &&
      other.width == width &&
      other.height == height &&
      other.version == version;

  @override
  int get hashCode => Object.hash(file.path, width, height, version);

  @override
  String toString() => 'CoverFileImage("${file.path}", ${width}x$height, v$version)';
}

/// The home screen wallpaper, decoded at screen size, and dropped from memory when the launcher
/// has been in the background for [releaseAfter] (it is decoded again on return). Quick trips to
/// an app keep it, so coming back doesn't flash.
class ReclaimWallpaperImage extends StatefulWidget {
  final ImageProvider image;
  final int version;
  final Duration releaseAfter;

  const ReclaimWallpaperImage({
    super.key,
    required this.image,
    this.version = 0,
    this.releaseAfter = const Duration(seconds: 60),
  });

  @override
  State<ReclaimWallpaperImage> createState() => _ReclaimWallpaperImageState();
}

class _ReclaimWallpaperImageState extends State<ReclaimWallpaperImage> with WidgetsBindingObserver {
  Timer? _releaseTimer;
  bool _released = false;
  ImageProvider? _decoded;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _releaseTimer?.cancel();
    _decoded?.evict();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _releaseTimer ??= Timer(widget.releaseAfter, _release);
      case AppLifecycleState.resumed:
        _releaseTimer?.cancel();
        _releaseTimer = null;
        if (_released) setState(() => _released = false);
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  void _release() {
    _releaseTimer = null;
    if (!mounted || _released) return;
    setState(() => _released = true);
    // Frames are off in the background; force one so the Image leaves the tree and lets go of
    // the decoded wallpaper, then drop it from the cache too.
    SchedulerBinding.instance.scheduleForcedFrame();
    SchedulerBinding.instance.addPostFrameCallback((_) => _decoded?.evict());
  }

  ImageProvider _sized(BuildContext context) {
    final image = widget.image;
    if (image is! FileImage) return image;
    final size = wallpaperDecodeSize(MediaQuery.sizeOf(context), MediaQuery.devicePixelRatioOf(context));
    return CoverFileImage(image.file, width: size.width, height: size.height, version: widget.version);
  }

  @override
  Widget build(BuildContext context) {
    if (_released) return const SizedBox.expand();
    final sized = _sized(context);
    if (_decoded != null && _decoded != sized) _decoded!.evict(); // screen size or file changed
    _decoded = sized;
    final size = MediaQuery.sizeOf(context);
    return Image(
      image: sized,
      fit: BoxFit.cover,
      width: size.width,
      height: size.height,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) => wasSynchronouslyLoaded
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 250),
              child: child,
            ),
    );
  }
}
