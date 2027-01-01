import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/enums.dart';

void main() {
  test('counts every synced kind of row past the cursor', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final t0 = DateTime(2026, 1, 1);
    expect(await db.countLocalChangesSince(0), 0);

    await db.speciesDao.upsert(SpeciesTableCompanion.insert(
        id: 'x',
        scientificName: 'S',
        popularName: 'P',
        recommendedSoilTypes: const [],
        createdAt: t0,
        updatedAt: t0,
        localRev: const Value(1)));
    await db.soilsDao.insertSoil(SoilsTableCompanion.insert(
        id: 'x',
        name: 'Solo',
        createdAt: t0,
        updatedAt: t0,
        localRev: const Value(2)));
    await db.locationsDao.upsert(LocationsTableCompanion.insert(
        id: 'x',
        name: 'Sala',
        createdAt: t0,
        updatedAt: t0,
        localRev: const Value(3)));
    await db.potsDao.upsert(PotsTableCompanion.insert(
        id: 'x',
        name: 'Vaso',
        createdAt: t0,
        updatedAt: t0,
        localRev: const Value(4)));
    await db.defensivosDao.insertDefensivo(DefensivosTableCompanion.insert(
        id: 'x',
        name: 'Neem',
        createdAt: t0,
        updatedAt: t0,
        localRev: const Value(5)));
    await db.plantsDao.upsert(PlantsTableCompanion.insert(
        id: 'x',
        speciesId: 'x',
        nickname: 'Planta',
        soilType: 'x',
        acquisitionDate: t0,
        createdAt: t0,
        updatedAt: t0,
        localRev: const Value(6)));
    await db.entriesDao.upsert(EntriesTableCompanion.insert(
        id: 'x',
        plantId: 'x',
        date: t0,
        type: EntryType.irrigation,
        createdAt: t0,
        updatedAt: t0,
        localRev: const Value(7)));
    await db.entryPhotosDao.upsert(EntryPhotosTableCompanion.insert(
        id: 'x',
        entryId: 'x',
        photoPath: '/x.jpg',
        createdAt: t0,
        updatedAt: t0,
        localRev: const Value(8)));
    await db.remindersDao.upsert(RemindersTableCompanion.insert(
        id: 'x',
        plantId: 'x',
        entryType: EntryType.pruning,
        intervalDays: 30,
        createdAt: t0,
        updatedAt: t0,
        deletedAt: Value(t0),
        localRev: const Value(9)));

    for (var cursor = 0; cursor <= 9; cursor++) {
      expect(await db.countLocalChangesSince(cursor), 9 - cursor);
    }
  });
}
