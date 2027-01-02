import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// On Linux the preferences, login tokens included, are a file created with
/// the default permissions: readable by every user of the computer. This
/// makes it the owner's only. The plugin rewrites the file in place, so once
/// is enough. Windows and macOS already keep the folder private.
Future<void> protectPreferencesFile({Directory? directory}) async {
  if (!Platform.isLinux) return;
  final dir = directory ?? await getApplicationSupportDirectory();
  final file = File(p.join(dir.path, 'shared_preferences.json'));
  final stat = await file.stat();
  if (stat.type == FileSystemEntityType.notFound) return;
  if (stat.mode & 0x3f == 0) return;
  final result = await Process.run('chmod', ['600', file.path]);
  if (result.exitCode != 0) {
    throw FileSystemException('chmod failed: ${result.stderr}');
  }
}
