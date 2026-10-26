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

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import 'reclaim_channel.dart';
import 'reclaim_l10n.dart';

/// Fire OS ships no handler for ACTION_GET_CONTENT, so the upstream pickers (image_picker) fail
/// there. This is a small built-in browser of shared storage instead, driven by the D-pad.
class ReclaimFilePicker {
  static const Set<String> imageExtensions = {'jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp'};

  /// Where setup scripts put files for the launcher. Opened first when it exists.
  static const String reclaimDir = '/sdcard/ReclaimLauncher';

  static String? _lastDir;

  /// Lets the user pick an image. Null when cancelled.
  static Future<File?> pickImage(BuildContext context, {String? title}) =>
      pick(context, extensions: imageExtensions, title: title ?? reclaimL10n(context).reclaimChoosePicture);

  static Future<File?> pick(
    BuildContext context, {
    required Set<String> extensions,
    String? title,
  }) async {
    final dialogTitle = title ?? reclaimL10n(context).reclaimChooseFile;
    final granted = await ReclaimChannel.instance.hasStoragePermission() ||
        await ReclaimChannel.instance.requestStoragePermission();
    if (!context.mounted) return null;

    final model = FileBrowserModel(roots: FileBrowserModel.detectRoots(), extensions: extensions);
    final start = _lastDir != null && Directory(_lastDir!).existsSync()
        ? _lastDir!
        : (Directory(reclaimDir).existsSync() ? reclaimDir : model.roots.first);

    final file = await showDialog<File>(
      context: context,
      builder: (_) => FileBrowserDialog(
        model: model,
        initialDir: start,
        title: dialogTitle,
        permissionGranted: granted,
      ),
    );
    if (file != null) _lastDir = file.parent.path;
    return file;
  }
}

/// One row in the browser.
class FileBrowserEntry {
  final String path;
  final String name;
  final bool isDirectory;

  /// The ".." row that goes up one level.
  final bool isParent;
  final int size;

  const FileBrowserEntry({
    required this.path,
    required this.name,
    required this.isDirectory,
    this.isParent = false,
    this.size = 0,
  });
}

/// Directory listing rules, kept free of widgets so they can be unit-tested.
class FileBrowserModel {
  /// Top-level folders the browser can't go above, e.g. /sdcard and USB drives.
  final List<String> roots;

  /// Lower-case extensions without the dot. Empty means every file.
  final Set<String> extensions;

  FileBrowserModel({required List<String> roots, this.extensions = const {}})
      : roots = roots.isEmpty ? const ['/sdcard'] : roots;

  /// /sdcard plus any mounted removable volumes under /storage.
  static List<String> detectRoots({String storage = '/storage'}) {
    final roots = <String>['/sdcard'];
    try {
      for (final entity in Directory(storage).listSync(followLinks: false)) {
        final name = p.basename(entity.path);
        if (entity is Directory && !const {'self', 'emulated', 'knox-emulated'}.contains(name)) {
          roots.add(entity.path);
        }
      }
    } catch (_) {
      // /storage isn't listable without the permission on some builds; /sdcard still works.
    }
    return roots;
  }

  bool isRoot(String dir) => roots.contains(_normalize(dir));

  /// The folder above [dir], or null at a root.
  String? parentOf(String dir) {
    final normalized = _normalize(dir);
    if (isRoot(normalized)) return null;
    final parent = p.dirname(normalized);
    return parent == normalized ? null : parent;
  }

  bool accepts(String fileName) {
    if (extensions.isEmpty) return true;
    final ext = p.extension(fileName).replaceFirst('.', '').toLowerCase();
    return extensions.contains(ext);
  }

  /// Folders first, then matching files, each sorted case-insensitively. Hidden (dot) entries are
  /// skipped. A ".." row leads the list below a root.
  Future<List<FileBrowserEntry>> list(String dir) async {
    final normalized = _normalize(dir);
    final folders = <FileBrowserEntry>[];
    final files = <FileBrowserEntry>[];
    await for (final entity in Directory(normalized).list(followLinks: true)) {
      final name = p.basename(entity.path);
      if (name.startsWith('.')) continue;
      if (entity is Directory) {
        folders.add(FileBrowserEntry(path: entity.path, name: name, isDirectory: true));
      } else if (entity is File && accepts(name)) {
        int size = 0;
        try {
          size = entity.lengthSync();
        } catch (_) {}
        files.add(FileBrowserEntry(path: entity.path, name: name, isDirectory: false, size: size));
      }
    }
    int byName(FileBrowserEntry a, FileBrowserEntry b) => a.name.toLowerCase().compareTo(b.name.toLowerCase());
    folders.sort(byName);
    files.sort(byName);

    final parent = parentOf(normalized);
    return [
      if (parent != null) FileBrowserEntry(path: parent, name: '..', isDirectory: true, isParent: true),
      // At a root, the other roots (USB drives) are listed first so they can be reached.
      if (parent == null)
        for (final root in roots)
          if (root != normalized) FileBrowserEntry(path: root, name: root, isDirectory: true),
      ...folders,
      ...files,
    ];
  }

  static String _normalize(String dir) {
    final n = p.normalize(dir);
    return n.length > 1 && n.endsWith('/') ? n.substring(0, n.length - 1) : n;
  }

  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class FileBrowserDialog extends StatefulWidget {
  final FileBrowserModel model;
  final String initialDir;
  final String title;
  final bool permissionGranted;

  const FileBrowserDialog({
    super.key,
    required this.model,
    required this.initialDir,
    required this.title,
    this.permissionGranted = true,
  });

  @override
  State<FileBrowserDialog> createState() => _FileBrowserDialogState();
}

class _FileBrowserDialogState extends State<FileBrowserDialog> {
  late String _dir;
  List<FileBrowserEntry>? _entries;
  String? _error;
  String? _previewPath;
  Timer? _previewDebounce;
  final Set<String> _previewed = {};

  @override
  void initState() {
    super.initState();
    _open(widget.initialDir);
  }

  @override
  void dispose() {
    _previewDebounce?.cancel();
    // The previews are only useful while browsing; don't let them sit in the image cache.
    for (final path in _previewed) {
      _previewProvider(path).evict();
    }
    super.dispose();
  }

  Future<void> _open(String dir) async {
    setState(() {
      _dir = dir;
      _entries = null;
      _error = null;
      _previewPath = null;
    });
    try {
      final entries = await widget.model.list(dir);
      if (!mounted || _dir != dir) return;
      setState(() => _entries = entries);
    } on FileSystemException catch (e) {
      if (!mounted || _dir != dir) return;
      final parent = widget.model.parentOf(dir);
      setState(() {
        _entries = [
          if (parent != null) FileBrowserEntry(path: parent, name: '..', isDirectory: true, isParent: true),
        ];
        _error = widget.permissionGranted
            ? "Can't open this folder (${e.osError?.message ?? e.message})."
            : 'Storage access was denied. Allow it in the permission prompt, or run:\n'
                'adb shell pm grant ${ReclaimDevice.packageName} android.permission.READ_EXTERNAL_STORAGE';
      });
    }
  }

  void _activate(FileBrowserEntry entry) {
    if (entry.isDirectory) {
      _open(entry.path);
    } else {
      Navigator.of(context).pop(File(entry.path));
    }
  }

  void _onFocus(FileBrowserEntry entry) {
    _previewDebounce?.cancel();
    final previewable = !entry.isDirectory && ReclaimFilePicker.imageExtensions.contains(
        p.extension(entry.name).replaceFirst('.', '').toLowerCase());
    _previewDebounce = Timer(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _previewPath = previewable ? entry.path : null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final entries = _entries;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final parent = widget.model.parentOf(_dir);
        if (parent != null) {
          _open(parent);
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Dialog(
        insetPadding: const EdgeInsets.all(24),
        child: SizedBox(
          width: size.width * 0.8,
          height: size.height * 0.85,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(_dir, style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54), maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const Divider(),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 3,
                        child: entries == null
                            ? const Center(child: CircularProgressIndicator())
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (_error != null)
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: Colors.orangeAccent)),
                                    ),
                                  if (_error == null && entries.every((e) => e.isDirectory))
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text(reclaimL10n(context).reclaimNoMatchingFiles,
                                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54)),
                                    ),
                                  Expanded(
                                    child: ListView.builder(
                                      key: ValueKey(_dir),
                                      itemCount: entries.length,
                                      itemBuilder: (context, index) => _EntryTile(
                                        entry: entries[index],
                                        autofocus: index == 0,
                                        onPressed: () => _activate(entries[index]),
                                        onFocused: () => _onFocus(entries[index]),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: _preview(theme)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _preview(ThemeData theme) {
    final path = _previewPath;
    if (path == null) {
      return Center(
        child: Icon(Icons.image_outlined, size: 64, color: Colors.white.withOpacity(0.15)),
      );
    }
    _previewed.add(path);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image(
        image: _previewProvider(path),
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Center(
          child: Text(reclaimL10n(context).reclaimCantPreview, style: theme.textTheme.bodySmall),
        ),
      ),
    );
  }
}

// Decode small: a phone photo is 12+ MP and the TV has 1.5 GB of RAM.
ImageProvider _previewProvider(String path) =>
    ResizeImage(FileImage(File(path)), width: 480, allowUpscaling: false);

class _EntryTile extends StatefulWidget {
  final FileBrowserEntry entry;
  final bool autofocus;
  final VoidCallback onPressed;
  final VoidCallback onFocused;

  const _EntryTile({
    required this.entry,
    required this.autofocus,
    required this.onPressed,
    required this.onFocused,
  });

  @override
  State<_EntryTile> createState() => _EntryTileState();
}

class _EntryTileState extends State<_EntryTile> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final theme = Theme.of(context);
    final icon = entry.isParent
        ? Icons.arrow_upward
        : entry.isDirectory
            ? Icons.folder_outlined
            : (ReclaimFilePicker.imageExtensions.contains(p.extension(entry.name).replaceFirst('.', '').toLowerCase())
                ? Icons.image_outlined
                : Icons.insert_drive_file_outlined);

    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed()),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => widget.onPressed()),
      },
      child: Focus(
        autofocus: widget.autofocus,
        onFocusChange: (hasFocus) {
          setState(() => _focused = hasFocus);
          if (hasFocus) {
            widget.onFocused();
            Scrollable.ensureVisible(context, alignment: 0.5, duration: const Duration(milliseconds: 100));
          }
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          behavior: HitTestBehavior.opaque,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _focused ? Colors.white.withOpacity(0.06) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _focused ? theme.colorScheme.primary : Colors.transparent, width: 2),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
                ),
                if (!entry.isDirectory)
                  Text(FileBrowserModel.formatSize(entry.size),
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
