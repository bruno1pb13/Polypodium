import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/l10n/l10n.dart';
import 'package:image_picker/image_picker.dart';
import 'package:polypodium/core/storage/photo_picker.dart';
import 'package:polypodium/core/storage/photo_storage.dart';
import 'package:polypodium/core/storage/photo_storage_provider.dart';
import 'package:polypodium/features/entries/data/entries_repository.dart';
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

import '../../../../helpers/accessibility.dart';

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

/// Ids of the locations and soils saved from the form, by name.
final _createdIds = <String, String>{};

class _FakeLocationsNotifier extends LocationsNotifier {
  @override
  Stream<List<LocationModel>> build() => Stream.value(_locations);

  @override
  Future<void> save(LocationModel location) async =>
      _createdIds[location.name] = location.id;
}

class _FakeSoilsNotifier extends SoilsNotifier {
  @override
  Stream<List<SoilModel>> build() => Stream.value(_soils);

  @override
  Future<void> save(SoilModel soil) async => _createdIds[soil.name] = soil.id;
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
  Future<void> save(PlantModel plant) async {
    saved.add(plant);
    final error = nextError;
    nextError = null;
    if (error != null) throw error;
  }

  Object? nextError;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeEntryMutations implements EntryMutations {
  final created = <EntryModel>[];

  @override
  Future<void> create(EntryModel entry) async {
    if (entry.type == failOnce) {
      failOnce = null;
      throw Exception('disk full');
    }
    created.add(entry);
  }

  EntryType? failOnce;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeEntriesRepository implements EntriesRepository {
  @override
  Future<EntryModel?> getById(String id) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePhotoPicker implements PhotoPicker {
  @override
  Future<List<String>> pick(ImageSource source, {int limit = 1}) async =>
      ['/picked/photo.jpg'];
}

class _FakePhotoStorage implements PhotoStorage {
  final deleted = <String>[];

  @override
  Future<String> savePhoto(File sourceFile) async => '/stored/photo.jpg';

  @override
  Future<void> deletePhoto(String path) async => deleted.add(path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late _FakePlantsRepository repository;
  late _FakeEntryMutations mutations;
  late _FakePhotoStorage photos;

  // Pushes the screen over a launcher route so the Navigator.pop on save has
  // somewhere to go back to. The launcher deliberately doesn't watch the
  // plants: saving must not depend on the list being alive.
  Future<void> pump(WidgetTester tester,
      {PlantModel? plant,
      List<PlantModel> others = const [],
      PlantModel? cuttingOf,
      ThemeData? theme}) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    repository =
        _FakePlantsRepository([if (plant != null) plant, ...others]);
    mutations = _FakeEntryMutations();
    _createdSpecies.clear();
    photos = _FakePhotoStorage();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        plantsRepositoryProvider.overrideWithValue(repository),
        entryMutationsProvider.overrideWithValue(mutations),
        entriesRepositoryProvider.overrideWithValue(_FakeEntriesRepository()),
        photoPickerProvider.overrideWithValue(_FakePhotoPicker()),
        photoStorageProvider.overrideWithValue(photos),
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
    expect(find.text('Tipo de solo (recomendado)'), findsOneWidget);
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
    expect(find.text('Tipo de solo'), findsOneWidget);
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

    // The species has no recommended soil; not knowing it is fine.
    await tester.enterText(field('Frequência de irrigação (dias)'), '');
    await save(tester, 'Adicionar planta');
    expect(repository.saved.single.soilId, SoilModel.notInformedId);
    expect(mutations.created.single.note, contains(systemL10n().notInformed));
  });

  Future<void> fillMinimum(WidgetTester tester) async {
    await tester.enterText(field('Apelido *'), 'Jiboia da sala');
    await pickSpecies(tester, 'jib', 'Jiboia');
  }

  testWidgets('without a frequency it warns and offers starting values',
      (tester) async {
    await pump(tester);
    await fillMinimum(tester);
    expect(find.textContaining('não recebe lembretes'), findsOneWidget);
    await tester.tap(find.text('Suculenta ou cacto: 14 dias'));
    await tester.pumpAndSettle();
    expect(find.textContaining('não recebe lembretes'), findsNothing);

    await save(tester, 'Adicionar planta');
    expect(repository.saved.single.irrigationFrequencyDays, 14);
  });

  testWidgets('a cleared frequency falls back to the one of the species',
      (tester) async {
    await pump(tester);
    await pickSpecies(tester, 'samam', 'Samambaia');
    await tester.enterText(
        field('Frequência de irrigação (dias) (recomendado)'), '');
    await tester.pumpAndSettle();
    expect(find.text('Em branco, vale o intervalo da espécie: 3 dias.'),
        findsOneWidget);
  });

  testWidgets('the last watering and the photo start the diary',
      (tester) async {
    await pump(tester);
    await fillMinimum(tester);
    await tester.tap(find.byTooltip('Galeria'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ontem'));
    await tester.pumpAndSettle();
    await save(tester, 'Adicionar planta');

    final plant = repository.saved.single;
    final entries = mutations.created
        .where((e) => e.type != EntryType.history)
        .toList();
    expect(entries.map((e) => e.type),
        [EntryType.irrigation, EntryType.observation]);
    expect(entries.every((e) => e.plantId == plant.id), isTrue);
    final now = DateTime.now();
    expect(entries[0].date, DateTime(now.year, now.month, now.day - 1, 12));
    expect(entries[1].photoPath, '/stored/photo.jpg');
    expect(photos.deleted, isEmpty);
  });

  testWidgets('leaving asks first and drops the photo copy', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Galeria'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Descartar alterações?'), findsOneWidget);
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.byType(AddEditPlantScreen), findsNothing);
    expect(photos.deleted, ['/stored/photo.jpg']);
  });

  testWidgets('an untouched form closes without asking', (tester) async {
    await pump(tester,
        plant: PlantModel(
          id: 'p1',
          speciesId: 's1',
          nickname: 'Samambaia',
          soilId: 'loamy',
          acquisitionDate: DateTime(2024, 1, 10),
          createdAt: DateTime(2024, 1, 10),
        ));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(AddEditPlantScreen), findsNothing);
  });

  testWidgets('a failed save is reported and retried without duplicating',
      (tester) async {
    await pump(tester);
    await fillMinimum(tester);
    await tester.tap(find.byTooltip('Galeria'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoje'));
    await tester.pumpAndSettle();

    repository.nextError = Exception('disk full');
    await save(tester, 'Adicionar planta');
    expect(find.textContaining('Não foi possível salvar'), findsOneWidget);
    expect(find.byType(AddEditPlantScreen), findsOneWidget);
    expect(mutations.created, isEmpty);

    // The plant goes in, the photo entry doesn't.
    mutations.failOnce = EntryType.observation;
    await save(tester, 'Adicionar planta');
    expect(find.byType(AddEditPlantScreen), findsOneWidget);

    await save(tester, 'Adicionar planta');
    expect(find.byType(AddEditPlantScreen), findsNothing);
    expect(repository.saved.map((p) => p.id).toSet(), hasLength(1));
    expect(mutations.created.where((e) => e.type == EntryType.irrigation),
        hasLength(1));
    expect(mutations.created.where((e) => e.type == EntryType.observation),
        hasLength(1));
    expect(photos.deleted, isEmpty);
  });

  testWidgets('a location or soil created from the form is selected',
      (tester) async {
    await pump(tester);
    await fillMinimum(tester);

    await tester.tap(find.byTooltip('Nova localização'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Nome *'), 'Cozinha');
    await tester.tap(find.text('Adicionar localização'));
    await tester.pumpAndSettle();
    expect(find.text('Cozinha'), findsOneWidget);

    // From the picker's own button.
    await tester.tap(find.byType(SoilSelectionField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novo Solo'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Nome do Solo *'), 'Turfa');
    await tester.tap(find.text('Criar solo'));
    await tester.pumpAndSettle();
    expect(find.text('Turfa'), findsOneWidget);

    await save(tester, 'Adicionar planta');
    final plant = repository.saved.single;
    expect(plant.locationId, _createdIds['Cozinha']);
    expect(plant.soilId, _createdIds['Turfa']);
  });

  for (final (name, theme) in appThemes) {
    testWidgets('the form is accessible in the $name theme', (tester) async {
      final semantics = tester.ensureSemantics();
      setTextScale(tester, 1.5);
      await pump(tester, theme: theme);
      tester.view.physicalSize = const Size(360, 3000);
      await tester.pumpAndSettle();
      await paintBackground(tester);
      await expectReadableText(tester);
      await expectTapTargetGuidelines(tester);
      semantics.dispose();
    });
  }

  testWidgets('validation scrolls to the first wrong field', (tester) async {
    await pump(tester);
    tester.view.physicalSize = const Size(400, 600);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Adicionar planta'));
    await tester.pumpAndSettle();
    await save(tester, 'Adicionar planta');
    expect(find.text('Informe um apelido').hitTestable(), findsOneWidget);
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
