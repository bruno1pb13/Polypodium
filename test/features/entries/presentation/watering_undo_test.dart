import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/database/database_provider.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/notifications/notification_provider.dart';
import 'package:polypodium/core/notifications/notification_service.dart';
import 'package:polypodium/core/storage/photo_storage.dart';
import 'package:polypodium/core/storage/photo_storage_provider.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';
import 'package:polypodium/features/entries/presentation/providers/entries_providers.dart';
import 'package:polypodium/features/entries/presentation/watering_actions.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/plants/presentation/providers/plants_providers.dart';
import 'package:polypodium/features/reminders/domain/reminder_model.dart';
import 'package:polypodium/l10n/app_localizations.dart';

class _CountingNotificationService implements INotificationService {
  int reschedules = 0;

  @override
  Future<void> rescheduleAll(List<PlantWithSpecies> plants,
          {List<PlantReminder> reminders = const []}) async =>
      reschedules++;
}

class _FakeMutations implements EntryMutations {
  final watered = <List<String>>[];
  final undone = <CreatedEntries>[];
  bool fails = false;

  @override
  Future<CreatedEntries> recordIrrigation(Iterable<String> plantIds) async {
    if (fails) throw StateError('disk full');
    watered.add(plantIds.toList());
    return CreatedEntries(entries: [
      for (final id in plantIds)
        EntryModel(
          id: 'e-$id',
          plantId: id,
          date: DateTime.now(),
          type: EntryType.irrigation,
          createdAt: DateTime.now(),
        ),
    ]);
  }

  @override
  Future<void> undoCreate(CreatedEntries created) async => undone.add(created);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('EntryMutations.undoCreate', () {
    late AppDatabase db;
    late ProviderContainer container;
    late _CountingNotificationService notifications;
    final t0 = DateTime(2024, 1, 1);

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      notifications = _CountingNotificationService();
      container = ProviderContainer(overrides: [
        appDatabaseProvider.overrideWithValue(db),
        notificationServiceProvider.overrideWithValue(notifications),
        photoStorageProvider
            .overrideWithValue(PhotoStorage(baseDirName: 'test_photos')),
      ]);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<void> savePlant(String id, {DateTime? lastIrrigatedAt}) =>
        container.read(plantsRepositoryProvider).save(PlantModel(
              id: id,
              speciesId: 's1',
              nickname: id,
              soilId: 'loamy',
              acquisitionDate: t0,
              lastIrrigatedAt: lastIrrigatedAt,
              createdAt: t0,
            ));

    Future<DateTime?> lastWatering(String id) async =>
        (await container.read(plantsRepositoryProvider).getById(id))!
            .lastIrrigatedAt;

    EntryModel watering(String id, String plantId, DateTime date) => EntryModel(
          id: id,
          plantId: plantId,
          date: date,
          type: EntryType.irrigation,
          createdAt: date,
        );

    Future<List<String>> wateringsOf(String plantId) async => [
          for (final e in await container
              .read(entriesRepositoryProvider)
              .getByPlant(plantId))
            if (e.type == EntryType.irrigation) e.id,
        ];

    test('removes only the entries just created', () async {
      await savePlant('p1');
      await savePlant('p2');
      final mutations = container.read(entryMutationsProvider);
      await mutations.create(watering('old', 'p1', DateTime(2026, 5, 1)));

      final created = await mutations.recordIrrigation(['p1', 'p2']);
      expect(created.entries, hasLength(2));
      expect(await lastWatering('p2'), isNotNull);

      final reschedules = notifications.reschedules;
      await mutations.undoCreate(created);

      expect(await wateringsOf('p1'), ['old']);
      expect(await wateringsOf('p2'), isEmpty);
      expect(await lastWatering('p1'), DateTime(2026, 5, 1));
      expect(await lastWatering('p2'), isNull);
      expect(notifications.reschedules, reschedules + 1);
    });

    test('gives back a last watering that has no entry of its own', () async {
      final before = DateTime(2026, 4, 2, 9);
      await savePlant('p1', lastIrrigatedAt: before);
      final mutations = container.read(entryMutationsProvider);

      final created = await mutations.recordIrrigation(['p1']);
      expect(await lastWatering('p1'), isNot(before));
      await mutations.undoCreate(created);

      expect(await lastWatering('p1'), before);
    });

    test('keeps a watering recorded after the one undone', () async {
      await savePlant('p1');
      final mutations = container.read(entryMutationsProvider);
      final created = await mutations.recordIrrigation(['p1']);
      final later = DateTime(2030, 1, 1);
      await mutations.create(watering('later', 'p1', later));

      await mutations.undoCreate(created);

      expect(await wateringsOf('p1'), ['later']);
      expect(await lastWatering('p1'), later);
    });
  });

  group('waterPlants', () {
    late _FakeMutations mutations;

    Future<void> pump(WidgetTester tester, List<String> ids) async {
      mutations = _FakeMutations();
      await tester.pumpWidget(ProviderScope(
        overrides: [entryMutationsProvider.overrideWithValue(mutations)],
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => waterPlants(context, ref, ids),
                child: const Text('Regar'),
              ),
            ),
          ),
        ),
      ));
    }

    testWidgets('a double tap waters once', (tester) async {
      await pump(tester, ['p1']);
      await tester.tap(find.text('Regar'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Regar'));
      await tester.pumpAndSettle();

      expect(mutations.watered, [
        ['p1'],
      ]);
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('"Desfazer" takes back what was created', (tester) async {
      await pump(tester, ['p1', 'p2']);
      await tester.tap(find.text('Regar'));
      await tester.pumpAndSettle();
      expect(find.text('Rega registrada em 2 plantas'), findsOneWidget);

      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();

      expect(mutations.undone.single.entries.map((e) => e.id),
          ['e-p1', 'e-p2']);
      expect(find.text('Rega desfeita'), findsOneWidget);

      // Undoing was on purpose: watering again right away is allowed.
      await tester.tap(find.text('Regar'));
      await tester.pumpAndSettle();
      expect(mutations.watered, hasLength(2));
    });

    testWidgets('the snack bar leaves on its own', (tester) async {
      await pump(tester, ['p1']);
      await tester.tap(find.text('Regar'));
      await tester.pumpAndSettle();
      expect(find.text('Desfazer'), findsOneWidget);
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(find.text('Desfazer'), findsNothing);
    });

    testWidgets('a failure is told without the raw error', (tester) async {
      await pump(tester, ['p1']);
      mutations.fails = true;
      await tester.tap(find.text('Regar'));
      await tester.pumpAndSettle();

      expect(find.text('Não foi possível registrar a rega. Tente de novo.'),
          findsOneWidget);
      mutations.fails = false;
      await tester.tap(find.text('Regar'));
      await tester.pumpAndSettle();
      expect(mutations.watered, hasLength(1));
    });
  });
}
