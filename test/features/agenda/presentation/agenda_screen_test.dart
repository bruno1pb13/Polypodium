import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/features/agenda/domain/agenda_task.dart';
import 'package:polypodium/features/agenda/presentation/providers/agenda_providers.dart';
import 'package:polypodium/features/agenda/presentation/screens/agenda_screen.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';
import 'package:polypodium/features/entries/presentation/providers/entries_providers.dart';
import 'package:polypodium/features/locations/domain/location_model.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/plants/presentation/providers/plants_providers.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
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

  final created = <List<EntryModel>>[];

  @override
  Future<CreatedEntries> createMany(List<EntryModel> entries,
      {int? reminderIntervalDays}) async {
    created.add(entries);
    return CreatedEntries(entries: entries);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Reload extends Notifier<int> {
  @override
  int build() => 0;

  void again() => state++;
}

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  PlantWithSpecies plant(String id, {String? location, int? every = 3}) =>
      PlantWithSpecies(
        location: location == null
            ? null
            : LocationModel(
                id: location, name: location, createdAt: DateTime(2024)),
        plant: PlantModel(
          id: id,
          speciesId: 's1',
          nickname: id,
          soilId: 'loamy',
          acquisitionDate: DateTime(2024, 1, 1),
          createdAt: DateTime(2024, 1, 1),
        ),
        species: SpeciesModel(
          id: 's1',
          popularName: 'Fern',
          scientificName: 'Polypodium',
          defaultIrrigationFrequencyDays: every,
          recommendedSoilIds: const [],
          createdAt: DateTime(2024, 1, 1),
        ),
      );

  AgendaTask task(String plantId, int daysRelative,
          {AgendaTaskKind kind = AgendaTaskKind.irrigation,
          EntryType type = EntryType.irrigation,
          String? location,
          bool isPostponed = false}) =>
      AgendaTask(
        plant: plant(plantId, location: location),
        isPostponed: isPostponed,
        intervalDays: 10,
        kind: kind,
        entryType: type,
        dueDate: DateTime(today.year, today.month, today.day - daysRelative),
        daysRelative: daysRelative,
      );

  late _FakeEntryMutations mutations;

  Future<void> pump(WidgetTester tester, List<AgendaTask> tasks,
      {ThemeData? theme, Size? size, List<PlantWithSpecies>? plants}) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    mutations = _FakeEntryMutations();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        transparencyEnabledNotifierProvider
            .overrideWith(_FakeTransparencyNotifier.new),
        agendaTasksProvider.overrideWith((ref) async => tasks),
        plantsWithSpeciesProvider.overrideWith((ref) async =>
            plants ?? [for (final t in tasks) t.plant, plant('Outra')]),
        entryMutationsProvider.overrideWithValue(mutations),
      ],
      child: MaterialApp(
        theme: theme,
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AgendaScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('renders overdue, today and upcoming sections', (tester) async {
    await pump(tester, [
      task('Samambaia', 3),
      task('Jiboia', 0, kind: AgendaTaskKind.care, type: EntryType.fertilizer),
      task('Costela', -1),
      task('Hera', -3,
          kind: AgendaTaskKind.pesticide, type: EntryType.pesticide),
    ]);

    expect(find.text('Atrasados (1)'), findsOneWidget);
    expect(find.text('Atrasado há 3 dias'), findsOneWidget);
    expect(find.text('Hoje (1)'), findsOneWidget);
    expect(find.text('Próximos 7 dias (2)'), findsOneWidget);
    expect(find.text('Amanhã'), findsOneWidget);
    expect(find.text('Samambaia'), findsOneWidget);
    expect(find.text('Hera'), findsOneWidget);
    expect(find.text('Reaplicação de defensivo'), findsOneWidget);
    expect(find.text('Reguei'), findsNWidgets(2));
    expect(find.text('Registrar'), findsNWidgets(2));
  });

  testWidgets('wide screens show each section as a column', (tester) async {
    await pump(
        tester,
        [
          task('Samambaia', 3),
          task('Jiboia', 0,
              kind: AgendaTaskKind.care, type: EntryType.fertilizer),
          task('Costela', -1),
        ],
        size: const Size(1400, 900));

    final overdue = tester.getTopLeft(find.text('Atrasados (1)'));
    final today = tester.getTopLeft(find.text('Hoje (1)'));
    final upcoming = tester.getTopLeft(find.text('Próximos 7 dias (1)'));
    expect(today.dy, overdue.dy);
    expect(upcoming.dy, overdue.dy);
    expect(today.dx, greaterThan(overdue.dx));
    expect(upcoming.dx, greaterThan(today.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the empty state when nothing is pending', (tester) async {
    await pump(tester, const []);

    expect(find.text('Tudo em dia! 🌿'), findsOneWidget);
    expect(find.byTooltip('Regar todas'), findsNothing);
  });

  testWidgets('without plants it offers to add the first one', (tester) async {
    await pump(tester, const [], plants: const []);

    expect(find.textContaining('Tudo em dia'), findsNothing);
    expect(find.text('Sua agenda começa com uma planta'), findsOneWidget);
    expect(find.text('Adicionar planta'), findsOneWidget);
  });

  testWidgets('says how many plants have no watering reminder',
      (tester) async {
    await pump(tester, const [],
        plants: [plant('a', every: null), plant('b', every: null)]);
    expect(find.textContaining('Tudo em dia'), findsNothing);
    expect(find.text('Nenhum lembrete de rega ainda'), findsOneWidget);
    expect(find.textContaining('2 plantas estão sem lembrete de rega'),
        findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, const [], plants: [plant('a', every: null), plant('b')]);
    expect(find.text('Tudo em dia! 🌿'), findsOneWidget);
    expect(find.textContaining('1 planta está sem lembrete de rega'),
        findsOneWidget);
    expect(find.text('Ver plantas sem lembrete'), findsOneWidget);
  });

  testWidgets('the agenda ends with the plants it does not remind of',
      (tester) async {
    await pump(tester, [task('Samambaia', 1)],
        plants: [plant('Samambaia'), plant('Hera', every: null)]);
    expect(find.text('1 planta está sem lembrete de rega'), findsOneWidget);
  });

  testWidgets('"Reguei" records the irrigation of that plant', (tester) async {
    await pump(tester, [task('Samambaia', 1), task('Costela', -2)]);

    await tester.tap(find.text('Reguei').first);
    await tester.pumpAndSettle();

    expect(mutations.irrigated, [
      ['Samambaia'],
    ]);
    expect(find.text('Rega registrada!'), findsOneWidget);
  });

  testWidgets('"Regar todas" waters only the overdue and today tasks',
      (tester) async {
    await pump(tester, [
      task('Samambaia', 1),
      task('Jiboia', 0),
      task('Costela', -2),
      task('Hera', 0, kind: AgendaTaskKind.care, type: EntryType.pruning),
    ]);

    await tester.tap(find.byTooltip('Regar todas'));
    await tester.pumpAndSettle();

    expect(mutations.irrigated, [
      ['Samambaia', 'Jiboia'],
    ]);
    expect(find.text('Rega registrada em 2 plantas'), findsOneWidget);
  });

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(AgendaScreen)));

  testWidgets('a task is put off, and the move undone', (tester) async {
    await pump(tester, [task('Samambaia', 3)]);
    Future<void> choose(String item) async {
      await tester.tap(find.byTooltip('Opções: Irrigação, Samambaia'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(item));
      await tester.pumpAndSettle();
    }

    DateTime? until() => containerOf(tester)
        .read(agendaPostponementsProvider)
        .byTask['Samambaia-irrigation-irrigation']
        ?.until;

    await choose('Adiar 3 dias');
    expect(find.text('Cuidado adiado'), findsOneWidget);
    expect(until(), DateTime(today.year, today.month, today.day + 3));

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(until(), isNull);

    // Skipping waits for the usual interval.
    await choose('Pular desta vez');
    expect(find.text('Cuidado pulado desta vez'), findsOneWidget);
    expect(until(), DateTime(today.year, today.month, today.day + 10));
  });

  testWidgets('a postponed task says so and can go back', (tester) async {
    await pump(tester, [task('Samambaia', -2, isPostponed: true)]);
    expect(find.text('Adiado'), findsOneWidget);
    await tester.tap(find.byTooltip('Opções: Irrigação, Samambaia'));
    await tester.pumpAndSettle();
    expect(find.text('Voltar à data original'), findsOneWidget);
  });

  testWidgets('groups by location and remembers it', (tester) async {
    final tasks = [
      task('Samambaia', 3, location: 'Varanda'),
      task('Jiboia', 0),
      task('Costela', -1, location: 'Sala'),
    ];
    await pump(tester, tasks);
    await tester.tap(find.byTooltip('Agrupar por local'));
    await tester.pumpAndSettle();

    final tops = [
      for (final title in ['Sala (1)', 'Varanda (1)', 'Sem localização (1)'])
        tester.getTopLeft(find.text(title)).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(find.text('Amanhã'), findsOneWidget);
    expect(find.text('Atrasados (1)'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, tasks);
    expect(find.text('Sala (1)'), findsOneWidget);
  });

  group('selection', () {
    testWidgets('records several at once, leaving pesticides out',
        (tester) async {
      await pump(tester, [
        task('Samambaia', 1),
        task('Jiboia', 0,
            kind: AgendaTaskKind.care, type: EntryType.fertilizer),
        task('Hera', -3,
            kind: AgendaTaskKind.pesticide, type: EntryType.pesticide),
      ]);
      await tester.longPress(find.text('Samambaia'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Selecionar todas'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('3 selecionadas'), findsOneWidget);

      await tester.tap(find.byTooltip('Marcar como feitos'));
      await tester.pumpAndSettle();
      expect(mutations.created.single.map((e) => (e.plantId, e.type)), [
        ('Samambaia', EntryType.irrigation),
        ('Jiboia', EntryType.fertilizer),
      ]);
      expect(find.text('2 cuidados registrados'), findsOneWidget);
      expect(find.bySemanticsLabel('1 selecionada'), findsOneWidget);

      await tester.tap(find.byTooltip('Marcar como feitos'));
      await tester.pumpAndSettle();
      expect(mutations.created, hasLength(1));
    });

    testWidgets('puts several off and leaves with back', (tester) async {
      await pump(tester, [task('Samambaia', 1), task('Jiboia', 0)]);
      await tester.longPress(find.text('Samambaia'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jiboia'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Adiar selecionados'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adiar 1 dia'));
      await tester.pumpAndSettle();
      expect(find.text('2 cuidados adiados'), findsOneWidget);
      expect(find.text('Agenda'), findsOneWidget);

      await tester.longPress(find.text('Samambaia'));
      await tester.pumpAndSettle();
      await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
      await tester.pumpAndSettle();
      expect(find.text('Agenda'), findsOneWidget);
    });

    testWidgets('meets the guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, [task('Samambaia', 1), task('Jiboia', 0)]);
      await tester.longPress(find.text('Samambaia'));
      await tester.pumpAndSettle();
      await expectTapTargetGuidelines(tester);
      semantics.dispose();
    });
  });

  group('accessibility', () {
    List<AgendaTask> tasks() => [
          task('Samambaia', 3),
          task('Jiboia', 0,
              kind: AgendaTaskKind.care, type: EntryType.fertilizer),
          task('Hera', -3,
              kind: AgendaTaskKind.pesticide, type: EntryType.pesticide),
        ];

    testWidgets('meets the tap target and labelling guidelines',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, tasks());

      await expectTapTargetGuidelines(tester);
      // The type is read from the task label, not the emoji next to it.
      expect(find.bySemanticsLabel(emojiLabel), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Fertilização')), findsOneWidget);
      semantics.dispose();
    });

    for (final (name, theme) in appThemes) {
      testWidgets('text is readable in the $name theme', (tester) async {
        final semantics = tester.ensureSemantics();
        await pump(tester, tasks(), theme: theme);
        await paintBackground(tester);
        await expectReadableText(tester);
        semantics.dispose();
      });
    }

    for (final scale in [1.5, 2.0]) {
      testWidgets('lays out without overflow at text scale $scale',
          (tester) async {
        tester.view.physicalSize = const Size(400, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        setTextScale(tester, scale);

        await pump(tester, tasks());
        expect(tester.takeException(), isNull);
        expect(find.text('Samambaia'), findsOneWidget);
      });
    }
  });

  testWidgets('keeps the list while it is read again', (tester) async {
    final reload = NotifierProvider<_Reload, int>(_Reload.new);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        transparencyEnabledNotifierProvider
            .overrideWith(_FakeTransparencyNotifier.new),
        agendaTasksProvider.overrideWith((ref) =>
            ref.watch(reload) == 0
                ? Future.value([task('Samambaia', 1)])
                : Completer<List<AgendaTask>>().future),
        plantsWithSpeciesProvider.overrideWith((ref) async => const []),
      ],
      child: const MaterialApp(
        locale: Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AgendaScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    ProviderScope.containerOf(tester.element(find.byType(AgendaScreen)))
        .read(reload.notifier)
        .again();
    await tester.pump();
    await tester.pump();

    expect(find.text('Samambaia'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
