import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/features/entries/presentation/providers/entries_providers.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/plants/presentation/providers/plants_providers.dart';
import 'package:polypodium/features/plants/presentation/screens/plant_detail_screen.dart';
import 'package:polypodium/features/plants/presentation/screens/plant_group_screen.dart';
import 'package:polypodium/features/plants/presentation/widgets/plant_list_item.dart';
import 'package:polypodium/features/plants/presentation/widgets/plant_menu.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTransparencyNotifier extends TransparencyEnabledNotifier {
  @override
  bool build() => true;
}

class _FakeEntryMutations implements EntryMutations {
  final irrigated = <List<String>>[];

  @override
  Future<CreatedEntries> recordIrrigation(Iterable<String> plantIds) async {
    irrigated.add(plantIds.toList());
    return const CreatedEntries();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  PlantWithSpecies plant(String id, {required int wateredDaysAgo}) =>
      PlantWithSpecies(
        plant: PlantModel(
          id: id,
          speciesId: 's1',
          nickname: id,
          soilId: 'loamy',
          locationId: 'l1',
          acquisitionDate: DateTime(2024, 1, 1),
          lastIrrigatedAt:
              DateTime.now().subtract(Duration(days: wateredDaysAgo)),
          createdAt: DateTime(2024, 1, 1),
        ),
        species: SpeciesModel(
          id: 's1',
          popularName: 'Samambaia',
          scientificName: 'Polypodium vulgare',
          defaultIrrigationFrequencyDays: 3,
          recommendedSoilIds: const [],
          createdAt: DateTime(2024, 1, 1),
        ),
      );

  late _FakeEntryMutations mutations;

  Future<void> pump(WidgetTester tester, List<PlantWithSpecies> plants) async {
    mutations = _FakeEntryMutations();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        transparencyEnabledNotifierProvider
            .overrideWith(_FakeTransparencyNotifier.new),
        plantsWithSpeciesProvider.overrideWith((ref) async => plants),
        plantAlertStatusProvider.overrideWith((ref, id) => Stream.value((
              hasActiveChlorosis: false,
              chlorosisSeverity: null,
              hasActivePest: false,
              pestSeverity: null,
            ))),
        plantCoverPhotoProvider.overrideWith((ref, id) => Stream.value(null)),
        entryMutationsProvider.overrideWithValue(mutations),
      ],
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PlantGroupScreen.byLocation(locationId: 'l1', title: 'Varanda'),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('waters only the plants that are due, or all of them',
      (tester) async {
    await pump(tester, [
      plant('Seca', wateredDaysAgo: 5),
      plant('Molhada', wateredDaysAgo: 0),
    ]);

    await tester.tap(find.byTooltip('Regar plantas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Regar só as que precisam (1)'));
    await tester.pumpAndSettle();
    expect(mutations.irrigated, [
      ['Seca'],
    ]);

    // Past the double tap window.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2100)));
    await tester.tap(find.byTooltip('Regar plantas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Regar todas (2)'));
    await tester.pumpAndSettle();
    expect(mutations.irrigated.last, unorderedEquals(['Seca', 'Molhada']));
  });

  testWidgets('says when no plant is due', (tester) async {
    await pump(tester, [plant('Molhada', wateredDaysAgo: 0)]);
    await tester.tap(find.byTooltip('Regar plantas'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nenhuma planta precisa de água agora'));
    await tester.pumpAndSettle();
    expect(mutations.irrigated, isEmpty);
  });

  testWidgets('tapping the photo opens the plant', (tester) async {
    await pump(tester, [plant('Seca', wateredDaysAgo: 5)]);
    await tester.tapAt(tester.getTopLeft(find.byType(PlantListItem)) +
        const Offset(16 + 12 + 36, 6 + 12 + 36));
    // The detail screen has providers of its own; its route is enough here.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(PlantDetailScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    tester.takeException();
  });

  testWidgets('the plant menu has no selection to offer', (tester) async {
    await pump(tester, [plant('Seca', wateredDaysAgo: 5)]);
    await tester.tap(find.byTooltip('Opções de Seca'));
    await tester.pumpAndSettle();
    expect(find.text('Selecionar'), findsNothing);
    await tester
        .tap(find.widgetWithText(PopupMenuItem<PlantMenuAction>, 'Regar'));
    await tester.pumpAndSettle();
    expect(mutations.irrigated, [
      ['Seca'],
    ]);
  });
}
