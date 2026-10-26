import 'dart:io';

import 'package:flauncher/reclaim/file_browser.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('FileBrowserModel', () {
    late Directory root;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('reclaim_fb');
      await Directory(p.join(root.path, 'Wallpapers')).create();
      await Directory(p.join(root.path, 'apps')).create();
      await Directory(p.join(root.path, '.hidden')).create();
      await File(p.join(root.path, 'b.PNG')).writeAsBytes([1, 2, 3]);
      await File(p.join(root.path, 'a.jpg')).writeAsBytes([1]);
      await File(p.join(root.path, 'notes.txt')).writeAsString('x');
      await File(p.join(root.path, '.thumb.jpg')).writeAsBytes([1]);
    });

    tearDown(() => root.delete(recursive: true));

    test('lists folders first, then matching files, sorted and without hidden entries', () async {
      final model = FileBrowserModel(roots: [root.path], extensions: ReclaimFilePicker.imageExtensions);

      final entries = await model.list(root.path);

      expect(entries.map((e) => e.name), ['apps', 'Wallpapers', 'a.jpg', 'b.PNG']);
      expect(entries.first.isDirectory, isTrue);
      expect(entries.last.size, 3);
    });

    test('an empty extension set accepts every file', () async {
      final model = FileBrowserModel(roots: [root.path]);

      final names = (await model.list(root.path)).map((e) => e.name);

      expect(names, contains('notes.txt'));
    });

    test('adds a parent row below a root, but not at the root', () async {
      final model = FileBrowserModel(roots: [root.path]);
      final sub = p.join(root.path, 'Wallpapers');

      final entries = await model.list(sub);

      expect(entries.first.isParent, isTrue);
      expect(entries.first.path, root.path);
      expect(model.parentOf(root.path), isNull);
      expect(model.parentOf('${root.path}/'), isNull);
      expect(model.parentOf(sub), root.path);
    });

    test('lists the other roots at a root so USB drives can be reached', () async {
      final model = FileBrowserModel(roots: [root.path, '/storage/ABCD-1234']);

      final entries = await model.list(root.path);

      expect(entries.first.path, '/storage/ABCD-1234');
      expect(entries.first.isDirectory, isTrue);
    });

    test('formats sizes', () {
      expect(FileBrowserModel.formatSize(512), '512 B');
      expect(FileBrowserModel.formatSize(2048), '2 KB');
      expect(FileBrowserModel.formatSize(3 * 1024 * 1024), '3.0 MB');
    });
  });

  group('FileBrowserDialog', () {
    testWidgets('opens folders and returns the chosen file with the D-pad', (tester) async {
      final model = _FakeModel({
        '/sdcard': [
          const FileBrowserEntry(path: '/sdcard/ReclaimLauncher', name: 'ReclaimLauncher', isDirectory: true),
        ],
        '/sdcard/ReclaimLauncher': [
          const FileBrowserEntry(path: '/sdcard', name: '..', isDirectory: true, isParent: true),
          const FileBrowserEntry(path: '/sdcard/ReclaimLauncher/wall.jpg', name: 'wall.jpg', isDirectory: false, size: 10),
        ],
      });
      File? picked;

      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              picked = await showDialog<File>(
                context: context,
                builder: (_) => FileBrowserDialog(model: model, initialDir: '/sdcard', title: 'Pick'),
              );
            },
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('ReclaimLauncher'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('wall.jpg'), findsOneWidget);
      expect(find.text('/sdcard/ReclaimLauncher'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(picked?.path, '/sdcard/ReclaimLauncher/wall.jpg');
      expect(find.byType(FileBrowserDialog), findsNothing);
    });

    testWidgets('Back goes up a folder before closing', (tester) async {
      final model = _FakeModel({
        '/sdcard': [const FileBrowserEntry(path: '/sdcard/Pictures', name: 'Pictures', isDirectory: true)],
        '/sdcard/Pictures': [const FileBrowserEntry(path: '/sdcard', name: '..', isDirectory: true, isParent: true)],
      });

      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<File>(
              context: context,
              builder: (_) => FileBrowserDialog(model: model, initialDir: '/sdcard/Pictures', title: 'Pick'),
            ),
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Pictures'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(FileBrowserDialog), findsNothing);
    });
  });
}

class _FakeModel extends FileBrowserModel {
  final Map<String, List<FileBrowserEntry>> tree;

  _FakeModel(this.tree) : super(roots: ['/sdcard']);

  @override
  Future<List<FileBrowserEntry>> list(String dir) async => tree[dir] ?? const [];
}
