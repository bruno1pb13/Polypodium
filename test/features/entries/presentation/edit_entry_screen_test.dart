import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/storage/photo_storage.dart';
import 'package:polypodium/core/storage/photo_storage_provider.dart';
import 'package:polypodium/features/entries/data/entries_repository.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';
import 'package:polypodium/features/entries/domain/carencia.dart';
import 'package:polypodium/features/entries/presentation/providers/carencia_providers.dart';
import 'package:polypodium/features/entries/presentation/providers/entries_providers.dart';
import 'package:polypodium/features/entries/presentation/screens/edit_entry_screen.dart';
import 'package:polypodium/features/pots/presentation/widgets/pot_selection_field.dart';
import 'package:polypodium/features/soils/presentation/widgets/soil_selection_field.dart';
import 'package:polypodium/l10n/app_localizations.dart';

import '../../../helpers/accessibility.dart';

class _FakeEntryMutations implements EntryMutations {
  final edits = <(String, String?, List<String>)>[];
  final dates = <DateTime?>[];
  final datas = <EntryData?>[];

  @override
  Future<void> edit(String entryId,
      {required String? note,
      required List<String> photoPaths,
      Iterable<String> newPhotoPaths = const [],
      DateTime? date,
      EntryData? data}) async {
    edits.add((entryId, note, List.of(photoPaths)));
    dates.add(date);
    datas.add(data);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCarenciaChecker implements CarenciaChecker {
  _FakeCarenciaChecker(this.affected);
  final List<PlantCarencia> affected;

  @override
  Future<List<PlantCarencia>> plantsInCarencia(
          List<String> plantIds, DateTime day) async =>
      affected;
}

void main() {
  late _FakeEntryMutations mutations;

  final entry = EntryModel(
    id: 'e1',
    plantId: 'p1',
    date: DateTime(2026, 3, 4, 10, 30),
    type: EntryType.observation,
    note: 'folhas novas',
    photoPath: '/a.jpg',
    extraPhotos: const [EntryPhoto(id: 'e1-ph2', path: '/b.jpg')],
    createdAt: DateTime(2026, 3, 4),
  );

  Future<void> pump(WidgetTester tester,
      {EntryModel? of,
      ThemeData? theme,
      List<PlantCarencia> inCarencia = const []}) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    mutations = _FakeEntryMutations();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        entryMutationsProvider.overrideWithValue(mutations),
        carenciaCheckerProvider
            .overrideWithValue(_FakeCarenciaChecker(inCarencia)),
        photoStorageProvider
            .overrideWithValue(PhotoStorage(baseDirName: 'test_photos')),
      ],
      child: MaterialApp(
        theme: theme,
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => EditEntryScreen(entry: of ?? entry)),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('opens with the entry note and photos', (tester) async {
    await pump(tester);

    expect(find.text('Editar registro'), findsOneWidget);
    expect(find.text('folhas novas'), findsOneWidget);
    expect(find.text('2 de 5'), findsOneWidget);
  });

  testWidgets('saves the edited note and the photos left', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), '  brotou  ');
    await tester.tap(find.byTooltip('Remover foto 1'));
    await tester.pump();
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();

    final (id, note, photos) = mutations.edits.single;
    expect((id, note), ('e1', 'brotou'));
    expect(photos, ['/b.jpg']);
    expect(find.byType(EditEntryScreen), findsNothing);
  });

  testWidgets('a cleared note is saved as none', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();

    expect(mutations.edits.single.$2, isNull);
  });

  group('type-specific data', () {
    EntryModel recorded(EntryType type, {double? value, String? extraData}) =>
        EntryModel(
          id: 'e1',
          plantId: 'p1',
          date: DateTime(2026, 3, 4, 10, 30),
          type: type,
          numericValue: value,
          extraData: extraData,
          createdAt: DateTime(2026, 3, 4),
        );

    Finder field(String label) => find.widgetWithText(TextField, label);

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.text('Salvar alterações'));
      await tester.pumpAndSettle();
    }

    for (final entry in [
      recorded(EntryType.irrigation, value: 2),
      recorded(EntryType.irrigation),
      recorded(EntryType.pest, extraData: '{"pestType":"Pulgão"}'),
      recorded(EntryType.chlorosis),
      recorded(EntryType.height, value: 42.5),
      recorded(EntryType.fertilizer,
          extraData: '{"products":[{"name":"NPK","dose":5.0}]}'),
      recorded(EntryType.fertilizer),
      recorded(EntryType.pruning, extraData: '{"reason":"limpeza"}'),
      recorded(EntryType.pesticide,
          extraData: '{"products":[{"name":"Antigo"}],"recurrenceDays":7}'),
      recorded(EntryType.repotting,
          extraData: '{"potDiameterCm":15.0,"fromPotId":"v1"}'),
      recorded(EntryType.harvest,
          extraData: '{"quantity":1.5,"unit":"kg","duringCarencia":true}'),
    ]) {
      testWidgets(
          '${entry.type.name} ${entry.extraData ?? entry.numericValue} '
          'left alone is not rewritten', (tester) async {
        await pump(tester, of: entry);
        await save(tester);
        expect(mutations.edits, hasLength(1));
        expect(mutations.datas.single, isNull);
        expect(mutations.dates.single, isNull);
      });
    }

    testWidgets('a height is edited, and has to be valid', (tester) async {
      await pump(tester, of: recorded(EntryType.height, value: 42));
      expect(find.text('42'), findsOneWidget);
      await tester.enterText(field('Altura em cm *'), '');
      await save(tester);
      expect(find.text('Informe uma altura em cm válida'), findsOneWidget);
      expect(mutations.edits, isEmpty);

      await tester.enterText(field('Altura em cm *'), '24,5');
      await save(tester);
      expect(mutations.datas.single, (numericValue: 24.5, extraData: null));
      expect(mutations.dates.single, isNull);
    });

    testWidgets('a dose is edited keeping the product and newer fields',
        (tester) async {
      await pump(tester,
          of: recorded(EntryType.pesticide,
              extraData: '{"products":[{"defensivoId":"d1","name":"Neem",'
                  '"dose":"5 ml","carenciaDays":7}],"recurrenceDays":15,'
                  '"windSpeed":3}'));
      expect(find.text('Neem'), findsOneWidget);
      await tester.enterText(field('Dose/Quantidade'), '8 ml');
      await save(tester);
      expect(
        mutations.datas.single!.extraData,
        '{"windSpeed":3,"products":[{"defensivoId":"d1","name":"Neem",'
        '"dose":"8 ml","carenciaDays":7}],"recurrenceDays":15}',
      );
    });

    testWidgets('a repotting locks what moved the plant', (tester) async {
      await pump(tester,
          of: recorded(EntryType.repotting,
              extraData: '{"potDiameterCm":15.0,"newSoilId":"s1",'
                  '"newSoilName":"Franco","toPotId":"v1","toPotName":"Azul"}'));
      expect(find.text('Novo solo: Franco'), findsOneWidget);
      expect(find.text('Vaso: Azul'), findsOneWidget);
      expect(find.textContaining('a planta já foi movida'), findsOneWidget);
      expect(find.byType(SoilSelectionField), findsNothing);
      expect(find.byType(PotSelectionField), findsNothing);

      await tester.enterText(field('Diâmetro do vaso'), '18');
      await save(tester);
      expect(
        mutations.datas.single!.extraData,
        '{"potDiameterCm":18.0,"newSoilId":"s1","newSoilName":"Franco",'
        '"toPotId":"v1","toPotName":"Azul"}',
      );
    });

    testWidgets('a harvest moved into a carência asks first', (tester) async {
      await pump(tester,
          of: recorded(EntryType.harvest, extraData: '{"quantity":1.5}'),
          inCarencia: [
            (
              plantId: 'p1',
              plantName: 'Tomateiro',
              status: CarenciaStatus(
                  until: DateTime(2026, 3, 9), productNames: const ['Neem']),
            ),
          ]);
      await tester.tap(find.text('Alterar data e hora'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await save(tester);
      expect(mutations.edits, isEmpty);

      await tester.tap(find.text('Registrar mesmo assim'));
      await tester.pumpAndSettle();
      expect(mutations.dates.single, DateTime(2026, 3, 2, 10, 30));
      expect(mutations.datas.single!.extraData,
          '{"quantity":1.5,"duringCarencia":true}');
    });

    for (final (name, theme) in appThemes) {
      testWidgets('a repotting is readable in the $name theme',
          (tester) async {
        await pump(tester,
            theme: theme,
            of: recorded(EntryType.repotting,
                extraData: '{"newSoilId":"s1","newSoilName":"Franco"}'));
        await expectReadableText(tester);
        await expectTapTargetGuidelines(tester);
      });
    }
  });

  testWidgets('leaving asks only when something changed', (tester) async {
    await pump(tester);
    await tester.enterText(find.text('folhas novas'), 'folhas caindo');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Descartar alterações?'), findsOneWidget);
    await tester.tap(find.text('Continuar editando'));
    await tester.pumpAndSettle();

    await tester.enterText(find.text('folhas caindo'), 'folhas novas');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Descartar alterações?'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
