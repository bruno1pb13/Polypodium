import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/database/database_provider.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/storage/photo_storage.dart';
import 'package:polypodium/core/storage/photo_storage_provider.dart';
import 'package:polypodium/features/entries/presentation/providers/entries_providers.dart';

/// Counts the queries over the entries.
class _CountingInterceptor extends QueryInterceptor {
  var entryQueries = 0;

  @override
  Future<List<Map<String, Object?>>> runSelect(
      QueryExecutor executor, String statement, List<Object?> args) {
    if (statement.contains('entries')) entryQueries++;
    return super.runSelect(executor, statement, args);
  }
}

void main() {
  late AppDatabase db;
  late _CountingInterceptor queries;
  late ProviderContainer container;

  final t0 = DateTime(2026, 1, 1);
  const plantCount = 30;

  Future<void> addEntry(String id, String plantId, int day, EntryType type,
          {double? value, String? photoPath, int rev = 0}) =>
      db.entriesDao.upsert(EntriesTableCompanion.insert(
        id: id,
        plantId: plantId,
        date: DateTime(2026, 1, day),
        type: type,
        numericValue: Value(value),
        photoPath: Value(photoPath),
        createdAt: t0,
        updatedAt: t0,
        localRev: Value(rev),
      ));

  setUp(() async {
    queries = _CountingInterceptor();
    db = AppDatabase.forTesting(
        NativeDatabase.memory().interceptWith(queries));
    container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      photoStorageProvider.overrideWithValue(PhotoStorage()),
    ]);
    for (var i = 0; i < plantCount; i++) {
      await db.plantsDao.upsert(PlantsTableCompanion.insert(
        id: 'p$i',
        speciesId: 's1',
        nickname: 'Plant $i',
        soilType: 'loamy',
        acquisitionDate: t0,
        createdAt: t0,
        updatedAt: t0,
      ));
    }
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('a list of cards shares its queries, and only the changed card is told',
      () async {
    await addEntry('pest', 'p1', 1, EntryType.pest, value: 2);
    final covers = <String, List<String?>>{};
    final alerts = <String, PlantAlertStatus?>{};
    for (var i = 0; i < plantCount; i++) {
      container.listen(plantCoverPhotoProvider('p$i'), (_, next) {
        if (next case AsyncData(:final value)) {
          (covers['p$i'] ??= []).add(value);
        }
      });
      container.listen(plantAlertStatusProvider('p$i'),
          (_, next) => alerts['p$i'] = next.value,
          fireImmediately: true);
    }
    await pumpEventQueue();
    expect(alerts['p1']!.pestSeverity, 2);
    expect(alerts['p2'], noPlantAlerts);
    expect(covers.keys, hasLength(plantCount));

    queries.entryQueries = 0;
    covers.clear();
    await addEntry('photo', 'p3', 2, EntryType.observation, photoPath: '/a');
    await pumpEventQueue();

    expect(covers, {
      'p3': ['/a']
    });
    expect(queries.entryQueries, lessThanOrEqualTo(2));
  });

  test('alerts follow the latest entry of each condition', () async {
    await addEntry('a', 'p1', 1, EntryType.chlorosis, value: 3);
    await addEntry('b', 'p1', 2, EntryType.pest);
    await addEntry('c', 'p2', 1, EntryType.pest, value: 2);
    await addEntry('d', 'p2', 5, EntryType.pest, value: 0);
    container.listen(plantAlertStatusProvider('p1'), (_, __) {});
    container.listen(plantAlertStatusProvider('p2'), (_, __) {});

    expect(await container.read(plantAlertStatusProvider('p1').future), (
      hasActiveChlorosis: true,
      chlorosisSeverity: 3,
      hasActivePest: true,
      pestSeverity: null,
    ));
    expect(await container.read(plantAlertStatusProvider('p2').future),
        noPlantAlerts);
  });

  test('plantsChangedSince lists the plants with entries to push', () async {
    await addEntry('a', 'p1', 1, EntryType.irrigation, rev: 3);
    await addEntry('b', 'p2', 1, EntryType.irrigation, rev: 8);
    await addEntry('c', 'p2', 2, EntryType.irrigation, rev: 9);

    expect(await db.entriesDao.plantsChangedSince(3), {'p2'});
    expect(await db.entriesDao.plantsChangedSince(9), isEmpty);
  });
}
