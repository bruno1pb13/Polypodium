import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:polypodium/core/storage/photo_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory root;
  late PhotoStorage storage;

  setUp(() async {
    root = await Directory.systemTemp.createTemp();
    messenger.setMockMethodCallHandler(channel, (_) async => root.path);
    storage = PhotoStorage(baseDirName: 'photos');
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    await root.delete(recursive: true);
  });

  List<String> files() => [
        for (final f in Directory(p.join(root.path, 'photos')).listSync())
          p.basename(f.path),
      ];

  test('photos saved at once never overwrite each other', () async {
    final paths = await Future.wait([
      for (var i = 0; i < 20; i++)
        storage.savePhotoBytes(utf8.encode('$i'), 'x.jpg'),
    ]);

    expect(paths.toSet(), hasLength(20));
    for (final (i, path) in paths.indexed) {
      expect(File(path).readAsStringSync(), '$i');
    }
    expect(files().where((f) => f.endsWith('.part')), isEmpty);
  });

  test('a save that fails leaves nothing behind', () async {
    await expectLater(storage.savePhoto(File(p.join(root.path, 'gone.jpg'))),
        throwsA(isA<FileSystemException>()));
    expect(files(), isEmpty);
  });

  test('restoring the same photo twice reuses it, and another photo under '
      'the same name is kept', () async {
    final first = await storage.restorePhoto(utf8.encode('one'), '1.jpg');
    expect(await storage.restorePhoto(utf8.encode('one'), '1.jpg'), first);
    expect(files(), ['1.jpg']);

    final other = await storage.restorePhoto(utf8.encode('other'), '1.jpg');
    expect(other, isNot(first));
    expect(File(first).readAsStringSync(), 'one');
    expect(File(other).readAsStringSync(), 'other');
  });
}
