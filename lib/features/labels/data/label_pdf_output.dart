import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../core/storage/file_output.dart';

/// Where a labels PDF goes: the system print dialog, or out as a file.
abstract interface class LabelPdfOutput {
  /// Whether [export] saves to a file (desktop) rather than sharing.
  bool get savesToFile;

  Future<void> printPdf(Uint8List bytes, {required String name});

  /// Shares the PDF (mobile) or asks where to save it (desktop). Returns the
  /// saved path, or null when shared or cancelled.
  Future<String?> export(Uint8List bytes,
      {required String fileName, Rect? origin});
}

class PlatformLabelPdfOutput implements LabelPdfOutput {
  const PlatformLabelPdfOutput();

  static const _files = PlatformFileOutput();

  @override
  bool get savesToFile => _files.savesToFile;

  @override
  Future<void> printPdf(Uint8List bytes, {required String name}) =>
      Printing.layoutPdf(onLayout: (_) async => bytes, name: name);

  @override
  Future<String?> export(Uint8List bytes,
          {required String fileName, Rect? origin}) =>
      _files.export(bytes,
          fileName: fileName, type: OutputFileType.pdf, origin: origin);
}

final labelPdfOutputProvider =
    Provider<LabelPdfOutput>((ref) => const PlatformLabelPdfOutput());
