import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/l10n/l10n.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';
import 'package:polypodium/features/entries/presentation/providers/entries_providers.dart';
import 'package:polypodium/features/locations/data/locations_repository.dart';
import 'package:polypodium/features/locations/domain/location_model.dart';
import 'package:polypodium/features/locations/presentation/providers/locations_providers.dart';
import 'package:polypodium/features/plants/data/plants_repository.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/plants/presentation/providers/plants_providers.dart';
import 'package:polypodium/features/plants/presentation/screens/add_edit_plant_screen.dart';
import 'package:polypodium/features/soils/data/soils_repository.dart';
import 'package:polypodium/features/soils/domain/soil_model.dart';
import 'package:polypodium/features/soils/presentation/providers/soils_providers.dart';
import 'package:polypodium/features/soils/presentation/widgets/soil_selection_field.dart';
import 'package:polypodium/features/species/data/external_species_repository.dart';
import 'package:polypodium/features/species/data/species_repository.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
import 'package:polypodium/features/species/presentation/providers/species_providers.dart';
import 'package:polypodium/features/species/presentation/screens/add_species_screen.dart';
import 'package:polypodium/features/species/presentation/widgets/species_autocomplete.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _species = [
  SpeciesModel(
    id: 's1',
    popularName: 'Samambaia',
    scientificName: 'Polypodium vulgare',
    defaultIrrigationFrequencyDays: 3,
    recommendedSoilIds: const ['loamy'],
    createdAt: DateTime(2024, 1, 1),
  ),
  SpeciesModel(
    id: 's2',
    popularName: 'Jiboia',
    scientificName: 'Epipremnum aureum',
    defaultIrrigationFrequencyDays: null,
    recommendedSoilIds: const [],
    createdAt: DateTime(2024, 1, 1),
  ),
];

final _locations = [
  LocationModel(id: 'l1', name: 'Varanda', createdAt: DateTime(2024, 1, 1)),
  LocationModel(id: 'l2', name: 'Sala', createdAt: DateTime(2024, 1, 1)),
];

final _soils = [
  SoilModel(id: 'loamy', name: 'Franco', createdAt: DateTime(2024, 1, 1)),
  SoilModel(id: 'sandy', name: 'Arenoso', createdAt: DateTime(2024, 1, 1)),
];

class _FakeSpeciesNotifier extends SpeciesNotifier {
  @override
  Stream<List<SpeciesModel>> build() => Stream.value(_species);

  @override
  Future<void> save(SpeciesModel species) async => _createdSpecies.add(species);
}

final _createdSpecies = <SpeciesModel>[];

class _FakeLocationsNotifier extends LocationsNotifier {
  @override
  Stream<List<LocationModel>> build() => Stream.value(_locations);
}

class _FakeSoilsNotifier extends SoilsNotifier {
  @override
  Stream<List<SoilModel>> build() => Stream.value(_soils);
}

// The history note written on save looks the names up in the repositories.
class _FakeSpeciesRepository implements SpeciesRepository {
  @override
  Future<List<SpeciesModel>> getAll() async => _species;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLocationsRepository implements LocationsRepository {
  @override
  Future<List<LocationModel>> getAll() async => _locations;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSoilsRepository implements SoilsRepository {
  @override
  Future<List<SoilModel>> getAll() async => _soils;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeExternalSpeciesRepository extends ExternalSpeciesRepository {
  @override
  Future<void> build() async {}

  @override
  Future<List<ExternalSpecies>> search(String query) async => [];
}

class _FakePlantsRepository implements PlantsRepository {
  _FakePlantsRepository(this.plants);
  final List<PlantModel> plants;
  final saved = <PlantModel>[];

  @override
  Stream<List<PlantModel>> watchAll() => Stream.value(plants);

  @override
  Future<PlantModel?> getById(String id) async =>
      plants.where((p) => p.id == id).firstOrNull;

  @override
  Future<void> save(PlantModel plant) async => saved.add(plant);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeEntryMutations implements EntryMutations {
  final created = <EntryModel>[];

  @override
  Future<void> create(EntryModel entry) async => created.add(entry);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late _FakePlantsRepository repository;
  late _FakeEntryMutations mutations;

  // Pushes the screen over a launcher route so the Navigator.pop on save has
  // somewhere to go back to. The launcher deliberately doesn't watch the
  // plants: saving must not depend on the list being alive.
  Future<void> pump(WidgetTester tester,
      {PlantModel? plant,
      List<PlantModel> others = const [],
      PlantModel? cuttingOf}) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    repository =
        _FakePlantsRepository([if (plant != null) plant, ...others]);
    mutations = _FakeEntryMutations();
    _createdSpecies.clear();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        plantsRepositoryProvider.overrideWithValue(repository),
        entryMutationsProvider.overrideWithValue(mutations),
        speciesNotifierProvider.overrideWith(_FakeSpeciesNotifier.new),
        locationsNotifierProvider.overrideWith(_FakeLocationsNotifier.new),
        soilsNotifierProvider.overrideWith(_FakeSoilsNotifier.new),
        speciesRepositoryProvider.overrideWithValue(_FakeSpeciesRepository()),
        locationsRepositoryProvider
            .overrideWithValue(_FakeLocationsRepository()),
        soilsRepositoryProvider.overrideWithValue(_FakeSoilsRepository()),
        externalSpeciesRepositoryProvider
            .overrideWith(_FakeExternalSpeciesRepository.new),
      ],
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => cuttingOf != null
                        ? AddEditPlantScreen.cutting(parent: cuttingOf)
                        : AddEditPlantScreen(plant: plant)),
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

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder speciesField() => find.descendant(
      of: find.byType(SpeciesAutocomplete),
      matching: find.byType(TextFormField));

  Future<void> pickSpecies(
      WidgetTester tester, String query, String name) async {
    await tester.enterText(speciesField(), query);
    // Past the autocomplete's debounce.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('creates a plant from the filled form', (tester) async {
    await pump(tester);
    expect(find.text('Nova planta'), findsOneWidget);

    await tester.enterText(field('Apelido *'), '  Samambaia da sala  ');
    await pickSpecies(tester, 'samam', 'Samambaia');

    // Picking the species fills its recommended frequency and soil.
    expect(find.text('Samambaia (Polypodium vulgare)'), findsOneWidget);
    expect(find.text('Frequência de irrigação (dias) (recomendado)'),
        findsOneWidget);
    expect(find.text('Tipo de solo * (recomendado)'), findsOneWidget);
    expect(find.text('Franco'), findsOneWidget);

    // Both can still be overridden.
    await tester.enterText(
        field('Frequência de irrigação (dias) (recomendado)'), '5');
    await tester.pump();
    expect(find.text('Frequência de irrigação (dias)'), findsOneWidget);

    await tester.tap(find.byType(SoilSelectionField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arenoso'));
    await tester.pumpAndSettle();
    expect(find.text('Tipo de solo *'), findsOneWidget);
    expect(find.text('Arenoso'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Varanda').last);
    await tester.pumpAndSettle();

    final now = DateTime.now();
    await tester.tap(find.text('Data de aquisição'));
    await tester.pumpAndSettle();
    await tester.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text('1')));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await save(tester, 'Adicionar planta');

    final plant = repository.saved.single;
    expect(plant.id, isNotEmpty);
    expect(plant.nickname, 'Samambaia da sala');
    expect(plant.speciesId, 's1');
    expect(plant.soilId, 'sandy');
    expect(plant.irrigationFrequencyDays, 5);
    expect(plant.locationId, 'l1');
    expect(plant.acquisitionDate, DateTime(now.year, now.month, 1));
    expect(plant.status, PlantStatus.active);
    expect(plant.statusChangedAt, isNull);
    expect(plant.lastIrrigatedAt, isNull);
    expect(find.byType(AddEditPlantScreen), findsNothing);

    // The creation lands in the diary as a history entry.
    final entry = mutations.created.single;
    expect(entry.plantId, plant.id);
    expect(entry.type, EntryType.history);
    expect(entry.note, startsWith(systemL10n().historyPlantAdded));
  });

  testWidgets('a species without defaults clears the frequency',
      (tester) async {
    await pump(tester);
    await pickSpecies(tester, 'samam', 'Samambaia');
    expect(find.text('5'), findsNothing);
    expect(
        tester
            .widget<TextFormField>(
                field('Frequência de irrigação (dias) (recomendado)'))
            .controller!
            .text,
        '3');

    await pickSpecies(tester, 'jib', 'Jiboia');
    final frequency = tester
        .widget<TextFormField>(field('Frequência de irrigação (dias)'))
        .controller!;
    expect(frequency.text, isEmpty);
    // The soil picked for the previous species is kept.
    expect(find.text('Franco'), findsOneWidget);
  });

  testWidgets('changing the species keeps a frequency and soil set by hand',
      (tester) async {
    await pump(tester);
    await tester.enterText(field('Frequência de irrigação (dias)'), '11');
    await tester.tap(find.byType(SoilSelectionField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arenoso'));
    await tester.pumpAndSettle();

    await pickSpecies(tester, 'samam', 'Samambaia');
    expect(find.text('11'), findsOneWidget);
    expect(find.text('Arenoso'), findsOneWidget);
    expect(find.text('Franco'), findsNothing);
  });

  testWidgets('the typed text can be used as a new species', (tester) async {
    await pump(tester);
    await tester.enterText(field('Apelido *'), 'Da vovó');
    await pickSpecies(tester, 'planta da vovó', 'Usar "planta da vovó"');
    expect(find.text('Planta da vovó'), findsOneWidget);
    await tester.tap(find.byType(SoilSelectionField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arenoso'));
    await tester.pumpAndSettle();
    await save(tester, 'Adicionar planta');

    final species = _createdSpecies.single;
    expect(species.popularName, 'Planta da vovó');
    expect(species.scientificName, isEmpty);
    expect(repository.saved.single.speciesId, species.id);
  });

  testWidgets('a common plant suggests its frequency and care',
      (tester) async {
    await pump(tester);
    await tester.enterText(field('Apelido *'), 'Zami');
    // Right away, without waiting for the dataset, and without the accents
    // or hyphens of the name.
    await tester.enterText(speciesField(), 'espada de sao jorge');
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Espada-de-são-jorge'));
    await tester.pumpAndSettle();
    expect(find.text('14'), findsOneWidget);
    expect(find.text('Frequência de irrigação (dias) (recomendado)'),
        findsOneWidget);
    expect(find.textContaining('sugestões gerais'), findsOneWidget);

    await tester.tap(find.byType(SoilSelectionField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arenoso'));
    await tester.pumpAndSettle();
    await save(tester, 'Adicionar planta');
    expect(_createdSpecies.single.scientificName, 'Dracaena trifasciata');
    expect(_createdSpecies.single.petToxicity, PetToxicity.toxic);
    expect(repository.saved.single.irrigationFrequencyDays, 14);
  });

  testWidgets('the new species button carries the typed text', (tester) async {
    await pump(tester);
    await tester.enterText(speciesField(), 'bromélia rara');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Nova espécie'));
    await tester.pumpAndSettle();
    expect(find.byType(AddSpeciesScreen), findsOneWidget);
    expect(find.text('Bromélia rara'), findsOneWidget);
  });

  testWidgets('editing the species text drops the chosen species',
      (tester) async {
    await pump(tester);
    await tester.enterText(field('Apelido *'), 'Jiboia da sala');
    await pickSpecies(tester, 'samam', 'Samambaia');
    await tester.enterText(speciesField(), 'Jiboia');
    await tester.pumpAndSettle();

    await save(tester, 'Adicionar planta');
    expect(repository.saved, isEmpty);
    expect(find.text('Selecione uma espécie da lista'), findsOneWidget);
  });

  testWidgets('editing the species text of a saved plant drops its species',
      (tester) async {
    await pump(tester,
        plant: PlantModel(
          id: 'p1',
          speciesId: 's1',
          nickname: 'Samambaia',
          soilId: 'loamy',
          acquisitionDate: DateTime(2024, 1, 10),
          createdAt: DateTime(2024, 1, 10),
        ));
    await tester.enterText(speciesField(), 'Jiboia');
    await tester.pumpAndSettle();

    await save(tester, 'Salvar alterações');
    expect(repository.saved, isEmpty);
    expect(find.text('Selecione uma espécie da lista'), findsOneWidget);
  });

  testWidgets('editing keeps the fields that are not on the form',
      (tester) async {
    final original = PlantModel(
      id: 'p1',
      speciesId: 's1',
      nickname: 'Samambaia',
      soilId: 'loamy',
      irrigationFrequencyDays: 4,
      acquisitionDate: DateTime(2024, 1, 10),
      locationId: 'l1',
      lastIrrigatedAt: DateTime(2026, 3, 1, 8),
      lastPesticideAppliedAt: DateTime(2026, 2, 20),
      pesticideReapplicationDays: 15,
      status: PlantStatus.archived,
      statusChangedAt: DateTime(2026, 3, 10),
      createdAt: DateTime(2024, 1, 10),
    );
    await pump(tester, plant: original);

    expect(find.text('Editar planta'), findsOneWidget);
    expect(find.text('Samambaia (Polypodium vulgare)'), findsOneWidget);
    expect(find.text('Franco'), findsOneWidget);
    expect(find.text('Varanda'), findsOneWidget);
    expect(find.text('10/01/2024'), findsOneWidget);

    await tester.enterText(field('Apelido *'), 'Samambaia do quarto');
    await save(tester, 'Salvar alterações');

    final plant = repository.saved.single;
    expect(plant.id, 'p1');
    expect(plant.nickname, 'Samambaia do quarto');
    expect(plant.speciesId, 's1');
    expect(plant.soilId, 'loamy');
    expect(plant.irrigationFrequencyDays, 4);
    expect(plant.locationId, 'l1');
    expect(plant.acquisitionDate, DateTime(2024, 1, 10));
    expect(plant.lastIrrigatedAt, DateTime(2026, 3, 1, 8));
    expect(plant.lastPesticideAppliedAt, DateTime(2026, 2, 20));
    expect(plant.pesticideReapplicationDays, 15);
    expect(plant.status, PlantStatus.archived);
    expect(plant.statusChangedAt, DateTime(2026, 3, 10));
    expect(plant.createdAt, DateTime(2024, 1, 10));

    final l10n = systemL10n();
    final entry = mutations.created.single;
    expect(entry.plantId, 'p1');
    expect(entry.type, EntryType.history);
    expect(
      entry.note,
      '${l10n.historyUpdatedHeader}\n'
      '• ${l10n.historyFieldNickname}: Samambaia → Samambaia do quarto',
    );
  });

  testWidgets('saving an unchanged plant writes no history entry',
      (tester) async {
    final original = PlantModel(
      id: 'p1',
      speciesId: 's1',
      nickname: 'Samambaia',
      soilId: 'loamy',
      acquisitionDate: DateTime(2024, 1, 10),
      createdAt: DateTime(2024, 1, 10),
    );
    await pump(tester, plant: original);
    await save(tester, 'Salvar alterações');

    expect(repository.saved.single.nickname, 'Samambaia');
    expect(mutations.created, isEmpty);
  });

  testWidgets('required fields block saving', (tester) async {
    await pump(tester);

    await save(tester, 'Adicionar planta');
    expect(find.text('Informe um apelido'), findsOneWidget);
    expect(find.text('Selecione uma espécie'), findsOneWidget);
    expect(repository.saved, isEmpty);

    // Text typed in the species field without picking an option.
    await tester.enterText(field('Apelido *'), 'Jiboia da sala');
    await tester.enterText(speciesField(), 'Planta qualquer');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await save(tester, 'Adicionar planta');
    expect(find.text('Informe um apelido'), findsNothing);
    expect(find.text('Selecione uma espécie'), findsNothing);
    expect(find.text('Selecione uma espécie da lista'), findsOneWidget);
    expect(repository.saved, isEmpty);
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .hideCurrentSnackBar();

    await pickSpecies(tester, 'jib', 'Jiboia');
    await tester.enterText(field('Frequência de irrigação (dias)'), '0');
    await save(tester, 'Adicionar planta');
    expect(find.text('Informe um número positivo'), findsOneWidget);
    expect(repository.saved, isEmpty);

    // The species has no recommended soil, so it must be picked by hand.
    await tester.enterText(field('Frequência de irrigação (dias)'), '');
    await save(tester, 'Adicionar planta');
    expect(find.text('Selecione um tipo de solo'), findsOneWidget);
    expect(repository.saved, isEmpty);
  });

  group('lineage', () {
    PlantModel plantOf(String id, String nickname,
            {String? parent, PlantStatus status = PlantStatus.active}) =>
        PlantModel(
          id: id,
          speciesId: 's1',
          nickname: nickname,
          soilId: 'loamy',
          locationId: 'l1',
          irrigationFrequencyDays: 4,
          acquisitionDate: DateTime(2024, 1, 10),
          parentPlantId: parent,
          status: status,
          createdAt: DateTime(2024, 1, 10),
        );

    Finder parentDropdown() => find.byType(DropdownButtonFormField<String?>);

    testWidgets('the parent picker leaves out the plant and its descendants',
        (tester) async {
      final mother = plantOf('a', 'Mãe');
      await pump(tester, plant: mother, others: [
        plantOf('b', 'Filha', parent: 'a'),
        plantOf('c', 'Neta', parent: 'b'),
        plantOf('d', 'Vizinha'),
        plantOf('e', 'Antiga', status: PlantStatus.archived),
      ]);

      expect(find.text('Muda de'), findsOneWidget);
      await tester.tap(parentDropdown());
      await tester.pumpAndSettle();
      expect(find.text('Vizinha'), findsWidgets);
      expect(find.text('Antiga · Arquivada'), findsWidgets);
      expect(find.text('Filha'), findsNothing);
      expect(find.text('Neta'), findsNothing);

      await tester.tap(find.text('Vizinha').last);
      await tester.pumpAndSettle();
      await save(tester, 'Salvar alterações');

      expect(repository.saved.single.parentPlantId, 'd');
      final l10n = systemL10n();
      expect(
        mutations.created.single.note,
        '${l10n.historyUpdatedHeader}\n'
        '• ${l10n.historyFieldParent}: ${l10n.none} → Vizinha',
      );
    });

    testWidgets('a removed parent is kept and shown as such', (tester) async {
      await pump(tester,
          plant: plantOf('b', 'Filha', parent: 'gone'),
          others: [plantOf('d', 'Vizinha')]);

      expect(find.text('Planta removida'), findsOneWidget);
      await save(tester, 'Salvar alterações');
      expect(repository.saved.single.parentPlantId, 'gone');
      expect(mutations.created, isEmpty);
    });

    testWidgets('is hidden when there is no other plant', (tester) async {
      await pump(tester);
      expect(find.text('Muda de'), findsNothing);
    });

    testWidgets('creating a cutting prefills it from the parent',
        (tester) async {
      final mother = plantOf('a', 'Samambaia');
      await pump(tester, cuttingOf: mother, others: [mother]);

      expect(find.text('Nova planta'), findsOneWidget);
      expect(
          tester
              .widget<TextFormField>(field('Apelido *'))
              .controller!
              .text,
          'Samambaia (muda)');
      expect(find.text('Samambaia (Polypodium vulgare)'), findsOneWidget);
      expect(find.text('Franco'), findsOneWidget);
      expect(find.text('Varanda'), findsOneWidget);
      expect(
          find.descendant(
              of: parentDropdown(), matching: find.text('Samambaia')),
          findsOneWidget);

      await save(tester, 'Adicionar planta');

      final cutting = repository.saved.single;
      expect(cutting.id, isNot('a'));
      expect(cutting.nickname, 'Samambaia (muda)');
      expect(cutting.parentPlantId, 'a');
      expect(cutting.speciesId, 's1');
      expect(cutting.soilId, 'loamy');
      expect(cutting.locationId, 'l1');
      expect(cutting.irrigationFrequencyDays, isNull);
      expect(cutting.lastIrrigatedAt, isNull);
      final l10n = systemL10n();
      expect(mutations.created.single.note,
          contains('• ${l10n.historyFieldParent}: Samambaia'));
    });
  });
}
