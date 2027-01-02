import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// The kinds of file the app hands over to the user.
enum OutputFileType {
  pdf('PDF', 'pdf', 'application/pdf'),
  csv('CSV', 'csv', 'text/csv');

  const OutputFileType(this.label, this.extension, this.mimeType);

  final String label;
  final String extension;
  final String mimeType;
}

/// Hands a generated file to the user.
abstract interface class FileOutput {
  /// Whether [export] saves to a file (desktop) rather than sharing.
  bool get savesToFile;

  /// Shares the file (mobile) or asks where to save it (desktop). Returns
  /// the saved path, or null when shared or cancelled.
  Future<String?> export(Uint8List bytes,
      {required String fileName, required OutputFileType type, Rect? origin});
}

class PlatformFileOutput implements FileOutput {
  const PlatformFileOutput();

  @override
  bool get savesToFile => !(Platform.isAndroid || Platform.isIOS);

  @override
  Future<String?> export(Uint8List bytes,
      {required String fileName,
      required OutputFileType type,
      Rect? origin}) async {
    if (!savesToFile) {
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, fileName));
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: type.mimeType)],
        sharePositionOrigin: origin,
      ));
      return null;
    }
    final location = await getSaveLocation(
      suggestedName: fileName,
      acceptedTypeGroups: [
        XTypeGroup(label: type.label, extensions: [type.extension]),
      ],
    );
    if (location == null) return null;
    await File(location.path).writeAsBytes(bytes);
    return location.path;
  }
}

final fileOutputProvider =
    Provider<FileOutput>((ref) => const PlatformFileOutput());
