import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/features/agenda/domain/agenda_task.dart';
import 'package:polypodium/features/dashboard/domain/garden_overview.dart';
import 'package:polypodium/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:polypodium/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:polypodium/features/dashboard/presentation/widgets/dashboard_add_actions.dart';
import 'package:polypodium/features/dashboard/presentation/widgets/dashboard_card.dart';
import 'package:polypodium/features/dashboard/presentation/widgets/dashboard_other_platform_card.dart';
import 'package:polypodium/features/entries/presentation/providers/entries_providers.dart';
import 'package:polypodium/features/entries/presentation/screens/add_entry_screen.dart';
import 'package:polypodium/features/locations/domain/location_model.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/plants/presentation/providers/plants_providers.dart';
import 'package:polypodium/features/settings/data/settings_repository.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/accessibility.dart';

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
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime daysAgo(int days) =>
      DateTime(today.year, today.month, today.day - days, 10);

  final varanda = LocationModel(
    id: 'varanda',
    name: 'Varanda',
    createdAt: DateTime(2024, 1, 1),
  );

  PlantWithSpecies plant(String id, {int wateredDaysAgo = 0}) =>
      PlantWithSpecies(
        plant: PlantModel(
          id: id,
          speciesId: 's1',
          nickname: id,
          soilId: 'loamy',
          acquisitionDate: DateTime(2024, 1, 1),
          lastIrrigatedAt: daysAgo(wateredDaysAgo),
          locationId: varanda.id,
          createdAt: DateTime(2024, 1, 1),
        ),
        species: SpeciesModel(
          id: 's1',
          popularName: 'Samambaia-de-metro',
          scientificName: 'Nephrolepis exaltata',
          defaultIrrigationFrequencyDays: 3,
          recommendedSoilIds: const [],
          createdAt: DateTime(2024, 1, 1),
        ),
        location: varanda,
      );

  final samambaia = plant('Samambaia', wateredDaysAgo: 5);
  final jiboia = plant('Jiboia', wateredDaysAgo: 4);
  final hera = plant('Hera');

  AgendaTask waterTask(PlantWithSpecies p, int daysRelative) => AgendaTask(
        plant: p,
        kind: AgendaTaskKind.irrigation,
        entryType: EntryType.irrigation,
        dueDate: DateTime(today.year, today.month, today.day - daysRelative),
        daysRelative: daysRelative,
      );

  final garden = [samambaia, jiboia, hera];
  final overview = buildGardenOverview(
    plants: garden,
    tasks: [waterTask(samambaia, 2), waterTask(jiboia, 1)],
    conditionEntries: const [],
  );
  final empty = buildGardenOverview(
    plants: const [],
    tasks: const [],
    conditionEntries: const [],
  );

  late _FakeEntryMutations mutations;
  late SharedPreferences prefs;

  Future<void> pump(
    WidgetTester tester,
    GardenOverview overview, {
    List<PlantWithSpecies>? plants,
    Size size = const Size(420, 900),
    Map<String, Object> settings = const {},
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    mutations = _FakeEntryMutations();
    SharedPreferences.setMockInitialValues(settings);
    prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWith((ref) => prefs),
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(prefs)),
        transparencyEnabledNotifierProvider
            .overrideWith(_FakeTransparencyNotifier.new),
        activeWorkspaceProvider.overrideWithValue(Workspace.newLocal()),
        plantsWithSpeciesProvider.overrideWith((ref) async => plants ?? garden),
        gardenOverviewProvider.overrideWith((ref) async => overview),
        entryMutationsProvider.overrideWithValue(mutations),
        plantCoverPhotoProvider.overrideWith((ref, id) => Stream.value(null)),
      ],
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DashboardScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('summarizes the garden', (tester) async {
    await pump(tester, overview);

    expect(find.text('2 cuidados para hoje'), findsOneWidget);
    // No headline numbers, plants per location or activity.
    expect(find.text('Plantas'), findsNothing);
    expect(find.text('Por local'), findsNothing);
    expect(find.text('Atividade recente'), findsNothing);
    expect(find.text('Cuidados de hoje'), findsOneWidget);
    expect(find.text('Rega • Atrasado há 2 dias'), findsOneWidget);
    expect(find.text('Saúde do jardim'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('Precisam de água'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Seu jardim'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Hera'), findsOneWidget);
  });

  testWidgets('waters a single plant or all the due ones', (tester) async {
    await pump(tester, overview);

    await tester.tap(find.byTooltip('Reguei').first);
    await tester.pumpAndSettle();
    expect(mutations.irrigated, [
      ['Samambaia'],
    ]);

    // Past the window in which a repeated tap is ignored.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2100)));
    await tester.tap(find.text('Regar todas (2)'));
    await tester.pumpAndSettle();
    expect(mutations.irrigated.last, ['Samambaia', 'Jiboia']);
  });

  testWidgets('welcomes a garden without plants', (tester) async {
    await pump(tester, empty, plants: const []);

    expect(find.text('Tudo em dia por aqui 🌿'), findsOneWidget);
    expect(find.text('Boas-vindas ao seu jardim'), findsOneWidget);
    expect(find.text('Cuidados de hoje'), findsNothing);
  });

  testWidgets('"+" records care for the picked plants', (tester) async {
    await pump(tester, overview);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Nova planta'), findsOneWidget);
    await tester.tap(find.text('Registrar cuidado'));
    await tester.pumpAndSettle();

    final sheet = find.byType(PlantsForCareSheet);
    Finder inSheet(String text) =>
        find.descendant(of: sheet, matching: find.text(text));
    expect(inSheet('Escolha as plantas'), findsOneWidget);
    await tester.tap(inSheet('Jiboia'));
    await tester.tap(inSheet('Hera'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet('Continuar com 2 plantas'));
    await tester.pumpAndSettle();
    final form = tester.widget<AddEntryScreen>(find.byType(AddEntryScreen));
    expect(form.plantIds, ['Jiboia', 'Hera']);
  });

  testWidgets('the plant strip scrolls with a mouse drag', (tester) async {
    final many = [for (var i = 0; i < 10; i++) plant('Planta $i')];
    await pump(
      tester,
      buildGardenOverview(
          plants: many, tasks: const [], conditionEntries: const []),
      plants: many,
      size: const Size(1400, 1000),
    );

    final strip = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.right);
    double offset() => tester.state<ScrollableState>(strip).position.pixels;
    expect(offset(), 0);

    await tester.dragFrom(
        tester.getCenter(find.text('Planta 3')), const Offset(-300, 0),
        kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(offset(), greaterThan(0));
  });

  testWidgets('pairs the cards side by side when wide', (tester) async {
    await pump(tester, overview, size: const Size(1400, 1000));

    Offset cardOf(String title) => tester.getTopLeft(find
        .ancestor(of: find.text(title), matching: find.byType(DashboardCard))
        .first);
    final today = cardOf('Cuidados de hoje');
    final health = cardOf('Saúde do jardim');
    expect(health.dy, today.dy);
    expect(health.dx, greaterThan(today.dx));
  });

  group('other platform card', () {
    test('offers the other kind of device', () {
      expect(otherPlatformFor(TargetPlatform.android), OtherPlatform.desktop);
      expect(otherPlatformFor(TargetPlatform.windows), OtherPlatform.android);
      expect(otherPlatformFor(TargetPlatform.linux), OtherPlatform.android);
      expect(otherPlatformFor(TargetPlatform.iOS), isNull);
    });

    testWidgets('Android offers the desktop versions until dismissed',
        (tester) async {
      await pump(tester, overview);
      final dismiss = find.text('Não mostrar novamente');
      await tester.ensureVisible(dismiss);
      await tester.pumpAndSettle();
      expect(find.text('Polypodium no computador'), findsOneWidget);
      expect(find.text('Ver downloads'), findsOneWidget);

      await tester.tap(dismiss);
      await tester.pumpAndSettle();
      expect(find.text('Polypodium no computador'), findsNothing);
      expect(prefs.getBool('other_platform_card_dismissed'), isTrue);
    });

    testWidgets('stays hidden once dismissed', (tester) async {
      await pump(tester, overview,
          settings: {'other_platform_card_dismissed': true});
      expect(find.text('Polypodium no computador', skipOffstage: false),
          findsNothing);
    });

    testWidgets('computers offer the Android app', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      await pump(tester, overview);
      expect(find.text('Polypodium no celular', skipOffstage: false),
          findsOneWidget);
      expect(find.text('Abrir na Google Play', skipOffstage: false),
          findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('accessibility', () {
    for (final scale in [1.5, 2.0]) {
      testWidgets('lays out without overflow at text scale $scale',
          (tester) async {
        setTextScale(tester, scale);
        await pump(tester, overview);
        await tester.scrollUntilVisible(find.text('Seu jardim'), 300,
            scrollable: find.byType(Scrollable).first);
      });
    }
  });
}
