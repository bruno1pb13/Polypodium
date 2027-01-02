import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/storage/file_output.dart';
import 'package:polypodium/features/entries/data/diary_export.dart';
import 'package:polypodium/features/entries/domain/entry_details.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';
import 'package:polypodium/features/entries/presentation/diary_export_action.dart';
import 'package:polypodium/features/entries/presentation/providers/entries_providers.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/plants/presentation/widgets/plant_detail/plant_entries_header.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
import 'package:polypodium/features/species/presentation/providers/species_providers.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:polypodium/l10n/app_localizations_pt.dart';
import 'package:shared_preferences/shared_preferences.dart';

EntryModel _entry(String id, EntryType type, DateTime date,
        {String? note, double? value, String? extraData}) =>
    EntryModel(
      id: id,
      plantId: 'p1',
      type: type,
      date: date,
      note: note,
      numericValue: value,
      extraData: extraData,
      createdAt: date,
    );

DiaryRow _row(String note) =>
    (date: DateTime(2026, 3, 4, 9, 5), type: 'Rega', details: '', note: note, photos: 0);

const _header = ['Data', 'Tipo', 'Detalhes', 'Nota', 'Fotos'];

List<List<dynamic>> _parse(Uint8List bytes, {String separator = ','}) =>
    const CsvToListConverter().convert(utf8.decode(bytes),
        fieldDelimiter: separator, shouldParseNumbers: false);

class _Output implements FileOutput {
  final files = <(String, OutputFileType, Uint8List)>[];

  @override
  bool get savesToFile => true;

  @override
  Future<String?> export(Uint8List bytes,
      {required String fileName,
      required OutputFileType type,
      Rect? origin}) async {
    files.add((fileName, type, bytes));
    return '/home/$fileName';
  }
}

class _Entries extends EntriesNotifier {
  @override
  Stream<List<EntryModel>> build(String plantId) => Stream.value([
        _entry('b', EntryType.observation, DateTime(2026, 2, 1), note: 'Broto'),
        _entry('a', EntryType.height, DateTime(2026, 1, 1), value: 12),
      ]);
}

class _Species extends SpeciesNotifier {
  @override
  Stream<List<SpeciesModel>> build() => Stream.value(const []);
}

void main() {
  final l10n = AppLocalizationsPt();

  test('rows are in order and spell out every product', () {
    final rows = diaryRows(l10n, [
      _entry('2', EntryType.pesticide, DateTime(2026, 2, 1),
          extraData: const PesticideDetails(products: [
            PesticideProduct(name: 'Neem', dose: '5 ml/L'),
            PesticideProduct(name: 'Calda'),
          ]).encode()),
      _entry('1', EntryType.height, DateTime(2026, 1, 1), value: 12.5),
    ]);
    expect(rows.map((r) => r.details), ['12.5 cm', 'Neem · 5 ml/L, Calda']);
    expect(rows.first.type, EntryType.height.label(l10n));
  });

  group('CSV', () {
    test('keeps accents, line breaks, quotes and separators', () {
      const note = 'Folhas; "amarelas", água\nsegunda linha';
      for (final separator in [',', ';']) {
        final bytes = buildDiaryCsv([_row(note)],
            header: _header, separator: separator);
        expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
        final rows = _parse(bytes, separator: separator);
        expect(rows, hasLength(2));
        expect(rows[1], ['2026-03-04 09:05', 'Rega', '', note, '0']);
      }
    });

    test('no cell starts a formula', () {
      for (final note in [
        '=HYPERLINK("http://x","y")',
        '+1+1',
        '-2+3',
        '@SUM(A1)',
        '\t=1+1',
        '  =1+1',
        '\r=1+1',
        'ok\n=1+1',
      ]) {
        final rows = _parse(buildDiaryCsv([_row(note)], header: _header));
        expect(rows, hasLength(2), reason: note);
        final cell = rows[1][3] as String;
        expect(cell, endsWith(note), reason: note);
        expect(cell.startsWith("'"), !note.startsWith('ok'), reason: note);
      }
      expect(csvSafeCell('Rega - 2 L'), 'Rega - 2 L');
    });
  });

  test('the PDF has the texts and survives notes longer than a page',
      () async {
    Future<String> build(List<DiaryRow> rows) async =>
        latin1.decode(await buildDiaryPdf(rows,
            title: 'Samambaia',
            subtitle: ['Nephrolepis'],
            formatDate: (d) => '${d.day}/${d.month}',
            compress: false));
    int pages(String pdf) =>
        RegExp(r'/Type\s*/Page\b').allMatches(pdf).length;

    final short = await build([_row('Broto novo 🌱')]);
    expect(pages(short), 1);
    expect(short, allOf(contains('Samambaia'), contains('Broto')));

    expect(pages(await build([_row('palavra ' * 5000)])), greaterThan(2));
    expect(pages(await build([for (var i = 0; i < 600; i++) _row('n $i')])),
        greaterThan(20));
  });

  testWidgets('the diary header exports the whole diary', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final output = _Output();
    final plant = PlantModel(
      id: '3f1c2b9e-1',
      speciesId: 's',
      nickname: 'Samambaia / da Sala',
      soilId: 'soil',
      acquisitionDate: DateTime(2024),
      createdAt: DateTime(2024),
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        fileOutputProvider.overrideWithValue(output),
        speciesNotifierProvider.overrideWith(_Species.new),
        entriesNotifierProvider(plant.id).overrideWith(_Entries.new),
      ],
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
            body: PlantEntriesHeader(plantId: plant.id, plant: plant)),
      ),
    ));

    for (final (item, type) in [
      ('Planilha (CSV)', OutputFileType.csv),
      ('Diário em PDF', OutputFileType.pdf),
    ]) {
      await tester.tap(find.byTooltip('Exportar diário'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(item));
      await tester.pumpAndSettle();
      final (name, exported, bytes) = output.files.last;
      expect(name, 'diario-samambaia-da-sala-3f1c2b.${type.extension}');
      expect(exported, type);
      if (type == OutputFileType.csv) {
        final rows = _parse(bytes, separator: ';');
        expect(rows.map((r) => r[2]), ['Detalhes', '12 cm', '']);
        expect(rows.last[3], 'Broto');
      }
    }
    expect(find.textContaining('Diário salvo em /home/diario-'), findsOneWidget);
  });
}
