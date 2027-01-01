import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import 'data_export_service.dart';

/// Why the selected file could not be imported. The UI maps each kind to a
/// localized message.
enum InvalidBackupKind {
  /// Structurally broken data (missing sections, bad rows, decode failures).
  corrupt,

  /// Not a .zip/.json backup file, or a zip without data.json.
  unrecognized,

  /// A readable file that is not a Polypodium backup.
  notPolypodiumBackup,

  /// Produced by a newer app version than this one understands.
  newerVersion,
}

/// Thrown when the selected file is not a readable Polypodium backup.
/// [detail] is diagnostic only, never shown to the user.
class InvalidBackupException implements Exception {
  const InvalidBackupException(this.kind, [this.detail]);
  final InvalidBackupKind kind;
  final String? detail;

  @override
  String toString() =>
      'InvalidBackupException($kind${detail == null ? '' : ': $detail'})';
}

/// A backup read from disk.
class BackupArchive {
  const BackupArchive({required this.data, required this.photos});

  /// The decoded data.json, known to be a Polypodium backup this version
  /// understands.
  final Map<String, dynamic> data;

  /// Unpacked files by their name inside the archive's photos/ folder.
  final Map<String, String> photos;
}

/// Reads the backup at [path] in a separate isolate, unpacking its photos one
/// by one into the folder [stagingDir]. Also accepts the bare data.json, for
/// hand-carried or edited backups. Throws [InvalidBackupException].
Future<BackupArchive> readBackupArchive(String path, String stagingDir) =>
    Isolate.run(() => _read(path, stagingDir));

Future<BackupArchive> _read(String path, String stagingDir) async {
  final input = InputFileStream(path);
  try {
    Archive? archive;
    try {
      archive = ZipDecoder().decodeBuffer(input);
    } catch (_) {
      // Not a zip.
    }
    if (archive == null || archive.isEmpty) {
      return BackupArchive(
          data: _decodeData(await File(path).readAsBytes()), photos: const {});
    }

    final dataFile = archive.findFile(DataExportService.dataFileName);
    if (dataFile == null) {
      throw const InvalidBackupException(
          InvalidBackupKind.unrecognized, 'zip without data.json');
    }
    final data = _decodeData(_contentOf(dataFile));

    const prefix = '${DataExportService.photosDirName}/';
    final photos = <String, String>{};
    for (final file in archive.files) {
      if (!file.isFile || !file.name.startsWith(prefix)) continue;
      // Numbered, whatever the archive calls it.
      final unpacked = p.join(stagingDir, '${photos.length}');
      await File(unpacked).writeAsBytes(_contentOf(file));
      file.clear();
      photos[file.name.substring(prefix.length)] = unpacked;
    }
    return BackupArchive(data: data, photos: photos);
  } finally {
    await input.close();
  }
}

Uint8List _contentOf(ArchiveFile file) {
  final Uint8List content;
  try {
    content = Uint8List.fromList(file.content as List<int>);
  } catch (e) {
    throw InvalidBackupException(
        InvalidBackupKind.corrupt, '${file.name}: $e');
  }
  if (file.crc32 != null && getCrc32(content) != file.crc32) {
    throw InvalidBackupException(
        InvalidBackupKind.corrupt, '${file.name}: bad checksum');
  }
  return content;
}

Map<String, dynamic> _decodeData(Uint8List bytes) {
  final Object? decoded;
  try {
    decoded = jsonDecode(utf8.decode(bytes));
  } on FormatException {
    throw const InvalidBackupException(InvalidBackupKind.unrecognized);
  }
  if (decoded is! Map<String, dynamic> ||
      decoded['format'] != DataExportService.formatName) {
    throw const InvalidBackupException(InvalidBackupKind.notPolypodiumBackup);
  }
  final version = decoded['version'];
  if (version is! int || version > DataExportService.formatVersion) {
    throw const InvalidBackupException(InvalidBackupKind.newerVersion);
  }
  return decoded;
}
