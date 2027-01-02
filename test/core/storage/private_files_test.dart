import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:polypodium/core/storage/private_files.dart';

void main() {
  test('the preferences file ends up readable by its owner only', () async {
    final dir = await Directory.systemTemp.createTemp('prefs-');
    addTearDown(() => dir.delete(recursive: true));
    await protectPreferencesFile(directory: dir); // Nothing there yet.

    final file = File(p.join(dir.path, 'shared_preferences.json'));
    await file.writeAsString('{"a": 1}');
    await Process.run('chmod', ['644', file.path]);
    await protectPreferencesFile(directory: dir);
    expect((await file.stat()).mode & 0x1ff, 0x180); // 0600
    file.writeAsStringSync('{"a": 2}');
    expect((await file.stat()).mode & 0x1ff, 0x180, reason: 'kept on rewrite');
  }, skip: !Platform.isLinux);
}
