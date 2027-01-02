import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/database/database_provider.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/features/entries/data/entries_repository.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';
import 'package:polypodium/features/entries/presentation/providers/entries_providers.dart';
import 'package:polypodium/features/plants/data/plants_repository.dart';
import 'package:polypodium/features/plants/presentation/providers/plants_providers.dart';
import 'package:polypodium/features/reminders/data/reminders_repository.dart';
import 'package:polypodium/features/reminders/presentation/providers/reminders_providers.dart';

class MockPlantsRepository extends Mock implements PlantsRepository {}

class MockEntriesRepository extends Mock implements EntriesRepository {}

class MockRemindersRepository extends Mock implements RemindersRepository {}

void main() {
  late MockPlantsRepository plantsRepo;
  late MockEntriesRepository entriesRepo;
  late MockRemindersRepository remindersRepo;
  late AppDatabase db;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(EntryType.other);
    registerFallbackValue(EntryModel(
      id: '',
      plantId: '',
      date: DateTime(2026),
      type: EntryType.other,
      createdAt: DateTime(2026),
    ));
  });

  setUp(() {
    plantsRepo = MockPlantsRepository();
    entriesRepo = MockEntriesRepository();
    remindersRepo = MockRemindersRepository();
    when(() => remindersRepo.setInterval(any(), any(), any()))
        .thenAnswer((_) async => true);
    when(() => entriesRepo.create(any())).thenAnswer((_) async {});
    when(() => plantsRepo.refreshPlantStatus(any(),
        reschedule: any(named: 'reschedule'))).thenAnswer((_) async {});
    when(() => plantsRepo.refreshPesticideStatus(any(),
        reschedule: any(named: 'reschedule'))).thenAnswer((_) async {});
    when(() => plantsRepo.rescheduleNotifications()).thenAnswer((_) async {});

    when(() => plantsRepo.getById(any())).thenAnswer((_) async => null);

    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      plantsRepositoryProvider.overrideWithValue(plantsRepo),
      entriesRepositoryProvider.overrideWithValue(entriesRepo),
      remindersRepositoryProvider.overrideWithValue(remindersRepo),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('recordIrrigation creates one entry per plant and reschedules once',
      () async {
    await container
        .read(entryMutationsProvider)
        .recordIrrigation(['p1', 'p2', 'p3']);

    final created = verify(() => entriesRepo.create(captureAny()))
        .captured
        .cast<EntryModel>();
    expect(created.map((e) => e.plantId), ['p1', 'p2', 'p3']);
    expect(created.every((e) => e.type == EntryType.irrigation), isTrue);

    for (final id in ['p1', 'p2', 'p3']) {
      verify(() => plantsRepo.refreshPlantStatus(id, reschedule: false))
          .called(1);
    }
    verify(() => plantsRepo.rescheduleNotifications()).called(1);
  });

  test('entries that do not affect reminders skip rescheduling', () async {
    await container.read(entryMutationsProvider).create(EntryModel(
          id: 'e1',
          plantId: 'p1',
          date: DateTime(2026),
          type: EntryType.pest,
          createdAt: DateTime(2026),
        ));

    verify(() => entriesRepo.create(any())).called(1);
    verifyNever(() => plantsRepo.rescheduleNotifications());
  });

  test('entries of a type with recurring reminders reschedule', () async {
    await container.read(entryMutationsProvider).create(EntryModel(
          id: 'e1',
          plantId: 'p1',
          date: DateTime(2026),
          type: EntryType.fertilizer,
          createdAt: DateTime(2026),
        ));

    verify(() => plantsRepo.rescheduleNotifications()).called(1);
    verifyNever(() => plantsRepo.refreshPlantStatus(any(),
        reschedule: any(named: 'reschedule')));
  });

  test('deleting such an entry reschedules too', () async {
    when(() => entriesRepo.getById('e1')).thenAnswer((_) async => EntryModel(
          id: 'e1',
          plantId: 'p1',
          date: DateTime(2026),
          type: EntryType.pruning,
          createdAt: DateTime(2026),
        ));
    when(() => entriesRepo.delete('e1')).thenAnswer((_) async {});

    await container.read(entryMutationsProvider).delete('e1');

    verify(() => plantsRepo.rescheduleNotifications()).called(1);
  });

  test('a reminder interval sets the reminder of each reminder-type entry',
      () async {
    EntryModel entry(String plantId, EntryType type) => EntryModel(
          id: '$plantId-${type.name}',
          plantId: plantId,
          date: DateTime(2026),
          type: type,
          createdAt: DateTime(2026),
        );

    await container.read(entryMutationsProvider).createMany([
      entry('p1', EntryType.fertilizer),
      entry('p2', EntryType.fertilizer),
    ], reminderIntervalDays: 20);

    verify(() => remindersRepo.setInterval('p1', EntryType.fertilizer, 20))
        .called(1);
    verify(() => remindersRepo.setInterval('p2', EntryType.fertilizer, 20))
        .called(1);
    verify(() => plantsRepo.rescheduleNotifications()).called(1);

    // Types without recurring reminders ignore it.
    await container
        .read(entryMutationsProvider)
        .createMany([entry('p1', EntryType.pest)], reminderIntervalDays: 20);
    verifyNever(() => remindersRepo.setInterval(any(), EntryType.pest, any()));
  });

  test('without an interval the reminders are left alone', () async {
    await container.read(entryMutationsProvider).create(EntryModel(
          id: 'e1',
          plantId: 'p1',
          date: DateTime(2026),
          type: EntryType.pruning,
          createdAt: DateTime(2026),
        ));

    verifyNever(() => remindersRepo.setInterval(any(), any(), any()));
  });
}
