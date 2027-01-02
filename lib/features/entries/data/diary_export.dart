import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/pdf_text.dart';

/// An entry of the diary already in words.
typedef DiaryRow = ({
  DateTime date,
  String type,
  String details,
  String note,
  int photos,
});

/// The diary as a spreadsheet with a [header] row. [separator] is the one
/// the user's spreadsheets expect (`;` where the comma marks decimals).
Uint8List buildDiaryCsv(
  List<DiaryRow> rows, {
  required List<String> header,
  String separator = ',',
}) {
  final text = ListToCsvConverter(fieldDelimiter: separator).convert([
    header,
    for (final row in rows)
      [
        _isoDateTime(row.date),
        csvSafeCell(row.type),
        csvSafeCell(row.details),
        csvSafeCell(row.note),
        row.photos,
      ],
  ]);
  // Without the byte order mark Excel reads the accents wrong.
  return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(text)]);
}

/// Spreadsheets run a cell starting with one of these as a formula, and the
/// diary of a shared garden has text other people wrote. An apostrophe in
/// front makes it plain text.
String csvSafeCell(String text) =>
    RegExp(r'^\s*[=+\-@\t\r|%＝＋－＠]').hasMatch(text) ? "'$text" : text;

String _isoDateTime(DateTime date) {
  String two(int v) => v.toString().padLeft(2, '0');
  final d = date.toLocal();
  return '${d.year}-${two(d.month)}-${two(d.day)} '
      '${two(d.hour)}:${two(d.minute)}';
}

/// The diary as an A4 document: [title], the [subtitle] lines and then one
/// block per entry, under [formatDate]. Pure: no platform channels or assets.
Future<Uint8List> buildDiaryPdf(
  List<DiaryRow> rows, {
  required String title,
  required List<String> subtitle,
  required String Function(DateTime date) formatDate,
  bool compress = true,
}) {
  final doc =
      pw.Document(title: title, creator: 'Polypodium', compress: compress);

  // Spans pages, so a very long note doesn't fail the whole document.
  pw.Widget paragraph(String text, pw.TextStyle style) => pw.Text(
        text.split('\n').map(pdfSafeText).join('\n').trim(),
        style: style,
        overflow: pw.TextOverflow.span,
      );
  const body = pw.TextStyle(fontSize: 10, lineSpacing: 2);
  const muted = pw.TextStyle(fontSize: 10, color: PdfColors.grey800);

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(2 * PdfPageFormat.cm),
    maxPages: 10000,
    footer: (context) => pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text('${context.pageNumber} / ${context.pagesCount}',
          style: muted),
    ),
    build: (_) => [
      paragraph(
          title, pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
      for (final line in subtitle)
        if (pdfSafeText(line).isNotEmpty) paragraph(line, muted),
      pw.SizedBox(height: 8),
      for (final row in rows) ...[
        pw.Divider(color: PdfColors.grey400, thickness: 0.5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(pdfSafeText(row.type),
                style:
                    pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
            pw.Text(pdfSafeText(formatDate(row.date)), style: muted),
          ],
        ),
        if (pdfSafeText(row.details).isNotEmpty) paragraph(row.details, muted),
        if (pdfSafeText(row.note).isNotEmpty) paragraph(row.note, body),
        pw.SizedBox(height: 4),
      ],
    ],
  ));
  return doc.save();
}
