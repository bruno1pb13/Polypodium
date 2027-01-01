import 'dart:io';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/storage/photo_storage.dart';
import '../domain/workspace_model.dart';
import '../domain/workspace_paths.dart';

/// Copies data created in the local (device-only) workspace into a
/// newly-created remote workspace, so it can be pushed to a server the user
/// just registered on. A local workspace can never call sync() (isLoggedIn
/// requires `type == remote`), so every *active* row in it is fair game to
/// migrate; only default-seeded soils (never touched by the user) are
/// skipped, via [SoilsTable.isSeeded].
class WorkspaceMigrationService {
  const WorkspaceMigrationService();

  /// Whether the local workspace has any data worth offering to migrate.
  /// [local] must be the actual persisted local workspace (see note on
  /// [migrateLocalInto]).
  Future<bool> hasPendingLocalData(Workspace local) async {
    final db = AppDatabase(fileName: dbFileNameFor(local));
    try {
      return await hasPendingData(db);
    } finally {
      await db.close();
    }
  }

  /// Core of [hasPendingLocalData], split out so it can be exercised in
  /// tests against an in-memory database instead of a real file.
  Future<bool> hasPendingData(AppDatabase db) async {
    if ((await db.speciesDao.getAll()).isNotEmpty) return true;
    if ((await db.soilsDao.getAllSoils()).any((s) => !s.isSeeded)) return true;
    if ((await db.locationsDao.getAll()).isNotEmpty) return true;
    if ((await db.potsDao.getAll()).isNotEmpty) return true;
    if ((await db.defensivosDao.getAllDefensivos()).isNotEmpty) return true;
    if ((await db.plantsDao.getAll()).isNotEmpty) return true;
    if ((await db.entriesDao.getAll()).isNotEmpty) return true;
    if ((await db.remindersDao.getAll()).isNotEmpty) return true;
    return false;
  }

  /// [local] must be the actual persisted local workspace (not a fresh
  /// `Workspace.newLocal()`), since a pre-existing install may have a
  /// `dbFileNameOverride` pointing at legacy storage.
  Future<void> migrateLocalInto({
    required Workspace local,
    required AppDatabase targetDb,
    required PhotoStorage targetPhotos,
  }) async {
    final sourceDb = AppDatabase(fileName: dbFileNameFor(local));
    try {
      await migrateData(
        sourceDb: sourceDb,
        targetDb: targetDb,
        targetPhotos: targetPhotos,
      );
    } finally {
      await sourceDb.close();
    }
  }

  /// Core of [migrateLocalInto], split out so it can be exercised in tests
  /// against in-memory databases instead of real files. Can be run again
  /// after stopping halfway: rows already copied are left as they are.
  Future<void> migrateData({
    required AppDatabase sourceDb,
    required AppDatabase targetDb,
    required PhotoStorage targetPhotos,
  }) async {
    await _migrateSpecies(sourceDb, targetDb);
    await _migrateSoils(sourceDb, targetDb);
    await _migrateLocations(sourceDb, targetDb);
    await _migratePots(sourceDb, targetDb);
    await _migrateDefensivos(sourceDb, targetDb);
    await _migratePlants(sourceDb, targetDb);
    await _migrateEntries(sourceDb, targetDb, targetPhotos);
    await _migrateEntryPhotos(sourceDb, targetDb, targetPhotos);
    await _migrateReminders(sourceDb, targetDb);
  }

  /// Whether a row last changed at [sourceUpdatedAt] still has to be copied,
  /// given the target's row of the same id, if any. One deleted there stays
  /// deleted; one copied by an earlier attempt goes again only if the local
  /// row was edited since.
  bool _pending(
          DateTime sourceUpdatedAt, DateTime? updatedAt, DateTime? deletedAt) =>
      deletedAt == null &&
      (updatedAt == null || updatedAt.isBefore(sourceUpdatedAt));

  Future<void> _migrateSpecies(AppDatabase source, AppDatabase target) async {
    for (final row in await source.speciesDao.getAll()) {
      final copy = await target.speciesDao.getById(row.id);
      if (!_pending(row.updatedAt, copy?.updatedAt, copy?.deletedAt)) continue;
      await target.transaction(() async {
        final rev = await target.syncMetaDao.nextRev();
        await target.speciesDao.upsert(SpeciesTableCompanion.insert(
          id: row.id,
          scientificName: row.scientificName,
          popularName: row.popularName,
          defaultIrrigationFrequencyDays:
              Value(row.defaultIrrigationFrequencyDays),
          recommendedSoilTypes: row.recommendedSoilTypes,
          light: Value(row.light),
          humidity: Value(row.humidity),
          petToxicity: Value(row.petToxicity),
          floweringMonths: Value(row.floweringMonths),
          careNotes: Value(row.careNotes),
          createdAt: row.createdAt,
          updatedAt: DateTime.now(),
          localRev: Value(rev),
          deviceId: Value(target.deviceId),
        ));
      });
    }
  }

  Future<void> _migrateSoils(AppDatabase source, AppDatabase target) async {
    for (final row in await source.soilsDao.getAllSoils()) {
      if (row.isSeeded) continue;
      final copy = await target.soilsDao.getSoilById(row.id);
      // A default soil the user edited replaces the target's pristine one.
      if (copy?.isSeeded != true &&
          !_pending(row.updatedAt, copy?.updatedAt, copy?.deletedAt)) {
        continue;
      }
      await target.transaction(() async {
        final rev = await target.syncMetaDao.nextRev();
        await target.soilsDao.insertSoil(SoilsTableCompanion.insert(
          id: row.id,
          name: row.name,
          composition: Value(row.composition),
          imagePath: Value(row.imagePath),
          imageSource: Value(row.imageSource),
          createdAt: row.createdAt,
          updatedAt: DateTime.now(),
          localRev: Value(rev),
          deviceId: Value(target.deviceId),
          isSeeded: const Value(false),
        ));
      });
    }
  }

  Future<void> _migrateLocations(
      AppDatabase source, AppDatabase target) async {
    for (final row in await source.locationsDao.getAll()) {
      final copy = await target.locationsDao.getById(row.id);
      if (!_pending(row.updatedAt, copy?.updatedAt, copy?.deletedAt)) continue;
      await target.transaction(() async {
        final rev = await target.syncMetaDao.nextRev();
        await target.locationsDao.upsert(LocationsTableCompanion.insert(
          id: row.id,
          name: row.name,
          description: Value(row.description),
          latitude: Value(row.latitude),
          longitude: Value(row.longitude),
          exposedToRain: Value(row.exposedToRain),
          createdAt: row.createdAt,
          updatedAt: DateTime.now(),
          localRev: Value(rev),
          deviceId: Value(target.deviceId),
        ));
      });
    }
  }

  Future<void> _migratePots(AppDatabase source, AppDatabase target) async {
    for (final row in await source.potsDao.getAll()) {
      final copy = await target.potsDao.getById(row.id);
      if (!_pending(row.updatedAt, copy?.updatedAt, copy?.deletedAt)) continue;
      await target.transaction(() async {
        final rev = await target.syncMetaDao.nextRev();
        await target.potsDao.upsert(PotsTableCompanion.insert(
          id: row.id,
          name: row.name,
          kind: Value(row.kind),
          diameterCm: Value(row.diameterCm),
          material: Value(row.material),
          locationId: Value(row.locationId),
          notes: Value(row.notes),
          createdAt: row.createdAt,
          updatedAt: DateTime.now(),
          localRev: Value(rev),
          deviceId: Value(target.deviceId),
        ));
      });
    }
  }

  Future<void> _migrateDefensivos(AppDatabase source, AppDatabase target) async {
    for (final row in await source.defensivosDao.getAllDefensivos()) {
      final copy = await target.defensivosDao.getDefensivoById(row.id);
      if (!_pending(row.updatedAt, copy?.updatedAt, copy?.deletedAt)) continue;
      await target.transaction(() async {
        final rev = await target.syncMetaDao.nextRev();
        await target.defensivosDao
            .insertDefensivo(DefensivosTableCompanion.insert(
          id: row.id,
          name: row.name,
          category: Value(row.category),
          customCategoryLabel: Value(row.customCategoryLabel),
          composition: Value(row.composition),
          carenciaDays: Value(row.carenciaDays),
          imagePath: Value(row.imagePath),
          imageSource: Value(row.imageSource),
          createdAt: row.createdAt,
          updatedAt: DateTime.now(),
          localRev: Value(rev),
          deviceId: Value(target.deviceId),
        ));
      });
    }
  }

  Future<void> _migratePlants(AppDatabase source, AppDatabase target) async {
    for (final row in await source.plantsDao.getAll()) {
      final copy = await target.plantsDao.getById(row.id);
      if (!_pending(row.updatedAt, copy?.updatedAt, copy?.deletedAt)) continue;
      await target.transaction(() async {
        final rev = await target.syncMetaDao.nextRev();
        await target.plantsDao.upsert(PlantsTableCompanion.insert(
          id: row.id,
          speciesId: row.speciesId,
          nickname: row.nickname,
          soilType: row.soilType,
          irrigationFrequencyDays: Value(row.irrigationFrequencyDays),
          acquisitionDate: row.acquisitionDate,
          locationId: Value(row.locationId),
          lastIrrigatedAt: Value(row.lastIrrigatedAt),
          lastPesticideAppliedAt: Value(row.lastPesticideAppliedAt),
          pesticideReapplicationDays: Value(row.pesticideReapplicationDays),
          status: Value(row.status),
          statusChangedAt: Value(row.statusChangedAt),
          parentPlantId: Value(row.parentPlantId),
          coverPhotoId: Value(row.coverPhotoId),
          potId: Value(row.potId),
          createdAt: row.createdAt,
          updatedAt: DateTime.now(),
          localRev: Value(rev),
          deviceId: Value(target.deviceId),
        ));
      });
    }
  }

  /// Copies each entry's photo file into [targetPhotos] before inserting, so
  /// the migrated row points at a file that actually exists in the new
  /// workspace's photo directory rather than the old one.
  Future<void> _migrateEntries(
    AppDatabase source,
    AppDatabase target,
    PhotoStorage targetPhotos,
  ) async {
    for (final row in await source.entriesDao.getAll()) {
      final copy = await target.entriesDao.getById(row.id);
      if (!_pending(row.updatedAt, copy?.updatedAt, copy?.deletedAt)) continue;
      String? photoPath;
      if (row.photoPath != null) {
        final file = File(row.photoPath!);
        if (await file.exists()) {
          photoPath = await targetPhotos.savePhoto(file);
        }
      }

      await target.transaction(() async {
        final rev = await target.syncMetaDao.nextRev();
        await target.entriesDao.upsert(EntriesTableCompanion.insert(
          id: row.id,
          plantId: row.plantId,
          date: row.date,
          photoPath: Value(photoPath),
          note: Value(row.note),
          type: row.type,
          numericValue: Value(row.numericValue),
          extraData: Value(row.extraData),
          createdAt: row.createdAt,
          updatedAt: DateTime.now(),
          localRev: Value(rev),
          deviceId: Value(target.deviceId),
        ));
      });
    }
  }

  /// Same file copy as [_migrateEntries]; a photo whose file is gone is
  /// left behind.
  Future<void> _migrateEntryPhotos(
    AppDatabase source,
    AppDatabase target,
    PhotoStorage targetPhotos,
  ) async {
    for (final row in await source.entryPhotosDao.getAll()) {
      final copy = await target.entryPhotosDao.getById(row.id);
      if (!_pending(row.updatedAt, copy?.updatedAt, copy?.deletedAt)) continue;
      final file = File(row.photoPath);
      if (!await file.exists()) continue;
      final photoPath = await targetPhotos.savePhoto(file);

      await target.transaction(() async {
        final rev = await target.syncMetaDao.nextRev();
        await target.entryPhotosDao.upsert(EntryPhotosTableCompanion.insert(
          id: row.id,
          entryId: row.entryId,
          photoPath: photoPath,
          position: Value(row.position),
          createdAt: row.createdAt,
          updatedAt: DateTime.now(),
          localRev: Value(rev),
          deviceId: Value(target.deviceId),
        ));
      });
    }
  }

  Future<void> _migrateReminders(AppDatabase source, AppDatabase target) async {
    for (final row in await source.remindersDao.getAll()) {
      final copy = await target.remindersDao.getById(row.id);
      if (!_pending(row.updatedAt, copy?.updatedAt, copy?.deletedAt)) continue;
      await target.transaction(() async {
        final rev = await target.syncMetaDao.nextRev();
        await target.remindersDao.upsert(RemindersTableCompanion.insert(
          id: row.id,
          plantId: row.plantId,
          entryType: row.entryType,
          intervalDays: row.intervalDays,
          enabled: Value(row.enabled),
          createdAt: row.createdAt,
          updatedAt: DateTime.now(),
          localRev: Value(rev),
          deviceId: Value(target.deviceId),
        ));
      });
    }
  }
}
