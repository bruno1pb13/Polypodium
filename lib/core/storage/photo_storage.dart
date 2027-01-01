import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PhotoStorage {
  PhotoStorage({this.baseDirName = 'plant_photos'});

  /// Subfolder of the app documents directory this instance reads/writes,
  /// so each workspace can keep its photos isolated from the others.
  final String baseDirName;

  Future<Directory> _photosDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, baseDirName));
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  /// Saves a new file in [dir] named after the current time, filled by
  /// [write], and returns its path. Several photos saved within the same
  /// millisecond (one entry's photos, parallel downloads) get a suffix
  /// instead of overwriting each other. The content goes to a `.part` file
  /// first, so an interrupted save never leaves half a photo under the name.
  Future<String> _saveNew(
      Directory dir, String ext, Future<void> Function(File part) write) async {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0;; i++) {
      final name = i == 0 ? '$stamp$ext' : '${stamp}_$i$ext';
      final dest = File(p.join(dir.path, name));
      final part = File('${dest.path}.part');
      try {
        part.createSync(exclusive: true);
      } on PathExistsException {
        continue;
      }
      if (dest.existsSync()) {
        part.deleteSync();
        continue;
      }
      return _finish(part, dest, write);
    }
  }

  Future<String> _finish(
      File part, File dest, Future<void> Function(File part) write) async {
    try {
      await write(part);
      await part.rename(dest.path);
      return dest.path;
    } catch (_) {
      if (part.existsSync()) part.deleteSync();
      rethrow;
    }
  }

  /// Copies [sourceFile] into app storage and returns the saved path.
  Future<String> savePhoto(File sourceFile) async {
    final dir = await _photosDir();
    return _saveNew(dir, p.extension(sourceFile.path),
        (part) => sourceFile.copy(part.path));
  }

  Future<void> deletePhoto(String path) async {
    final file = File(path);
    if (file.existsSync()) await file.delete();
  }

  /// Saves raw [bytes] as a new photo file and returns the saved path.
  Future<String> savePhotoBytes(List<int> bytes, String fileName) async {
    final dir = await _photosDir();
    return _saveNew(
        dir, p.extension(fileName), (part) => part.writeAsBytes(bytes));
  }

  /// Writes [bytes] under [fileName] (basename only) in this workspace's
  /// photo dir, reusing an existing file of the same name and size so
  /// repeated imports of the same backup stay idempotent. Another photo that
  /// happens to have the name is kept, and this one gets a new name. Returns
  /// the absolute path.
  Future<String> restorePhoto(List<int> bytes, String fileName) async {
    final dir = await _photosDir();
    final dest = File(p.join(dir.path, p.basename(fileName)));
    if (dest.existsSync()) {
      if (await dest.length() == bytes.length) return dest.path;
      return savePhotoBytes(bytes, fileName);
    }
    return _finish(File('${dest.path}.part'), dest,
        (part) => part.writeAsBytes(bytes));
  }
}
