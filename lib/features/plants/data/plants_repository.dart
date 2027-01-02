import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/enums.dart';
import '../../../core/notifications/notification_service.dart';
import '../../entries/domain/entry_details.dart';
import '../../reminders/data/reminders_repository.dart';
import '../../reminders/domain/reminder_model.dart';
import '../../species/data/species_repository.dart';
import '../domain/plant_model.dart';
import 'plants_dao.dart';

class PlantsRepository {
  PlantsRepository(
    AppDatabase db,
    INotificationService notifications, {
    SpeciesRepository? speciesRepo,
  })  : _db = db,
        _dao = db.plantsDao,
        _speciesRepo = speciesRepo ?? SpeciesRepository(db),
        _notifications = notifications;

  final AppDatabase _db;
  final PlantsDao _dao;
  final SpeciesRepository _speciesRepo;
  final INotificationService _notifications;

  Future<List<PlantModel>> getAll() async {
    final rows = await _dao.getAll();
    return rows.map(_fromRow).toList();
  }

  Stream<List<PlantModel>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(_fromRow).toList());

  Future<PlantModel?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : _fromRow(row);
  }

  /// Saves [plant]. Over an existing one, the care dates derived from its
  /// entries never go back: [plant] may have been loaded into a form before
  /// the latest watering was recorded, here or on another device.
  Future<void> save(PlantModel plant) async {
    await _db.transaction(() async {
      final current = await _dao.getById(plant.id);
      if (current != null && current.deletedAt == null) {
        plant = _withLatestCare(plant, current);
      }
      final rev = await _db.syncMetaDao.nextRev();
      await _dao
          .upsert(_toCompanion(plant, updatedAt: DateTime.now(), rev: rev));
    });
    await rescheduleNotifications();
  }

  static PlantModel _withLatestCare(PlantModel plant, PlantsTableData current) {
    final watered = current.lastIrrigatedAt;
    final treated = current.lastPesticideAppliedAt;
    bool behind(DateTime? saved, DateTime? now) =>
        now != null && (saved == null || saved.isBefore(now));
    return plant.copyWith(
      lastIrrigatedAt: behind(plant.lastIrrigatedAt, watered)
          ? watered
          : plant.lastIrrigatedAt,
      lastPesticideAppliedAt: behind(plant.lastPesticideAppliedAt, treated)
          ? treated
          : plant.lastPesticideAppliedAt,
      // Belongs to the application the date above is from.
      pesticideReapplicationDays:
          behind(plant.lastPesticideAppliedAt, treated)
              ? current.pesticideReapplicationDays
              : plant.pesticideReapplicationDays,
    );
  }

  /// Records an irrigation event and updates lastIrrigatedAt.
  Future<PlantModel?> irrigate(String plantId) async {
    final now = DateTime.now();
    await _db.transaction(() async {
      final rev = await _db.syncMetaDao.nextRev();
      await _dao.updateLastIrrigated(plantId, now, updatedAt: now, rev: rev);
    });
    final updated = await getById(plantId);
    if (updated != null) {
      await rescheduleNotifications();
    }
    return updated;
  }

  /// Recalculates lastIrrigatedAt based on the most recent irrigation entry.
  /// Pass `reschedule: false` when refreshing several plants in a row and
  /// call [rescheduleNotifications] once at the end. [notBefore] is a
  /// watering known to have happened even if its entry no longer exists.
  Future<void> refreshPlantStatus(String plantId,
      {bool reschedule = true, DateTime? notBefore}) async {
    var lastDate = await _db.entriesDao.getLastIrrigationDate(plantId);
    if (notBefore != null &&
        (lastDate == null || notBefore.isAfter(lastDate))) {
      lastDate = notBefore;
    }
    await _db.transaction(() async {
      final rev = await _db.syncMetaDao.nextRev();
      await _dao.updateLastIrrigated(plantId, lastDate,
          updatedAt: DateTime.now(), rev: rev);
    });
    if (reschedule) await rescheduleNotifications();
  }

  /// Recalculates lastPesticideAppliedAt/pesticideReapplicationDays from the
  /// most recent 'pesticide' entry — the reminder always tracks that single
  /// latest application, so a newer entry without a recurrence value clears
  /// any pending reminder.
  Future<void> refreshPesticideStatus(String plantId,
      {bool reschedule = true}) async {
    final last = await _db.entriesDao.getLastEntryOfType(
        plantId, EntryType.pesticide);
    final recurrenceDays = last == null
        ? null
        : PesticideDetails.recurrenceDaysOf(last.extraData);
    await _db.transaction(() async {
      final rev = await _db.syncMetaDao.nextRev();
      await _dao.updateLastPesticideApplication(
          plantId, last?.date, recurrenceDays,
          updatedAt: DateTime.now(), rev: rev);
    });
    if (reschedule) await rescheduleNotifications();
  }

  /// Picks [photoId] (an entry or entry photo id; null to go back to the
  /// latest photo) as the cover of [plantId].
  Future<void> setCoverPhoto(String plantId, String? photoId) =>
      _db.transaction(() async {
        final rev = await _db.syncMetaDao.nextRev();
        await _dao.updateCoverPhoto(plantId, photoId,
            updatedAt: DateTime.now(), rev: rev);
      });

  /// Soft-deletes the plant with its entries, their photos and reminders.
  /// Returns the photo files the deleted entries owned.
  Future<List<String>> delete(String id) async {
    final now = DateTime.now();
    final photoPaths = <String>[];
    await _db.transaction(() async {
      // Replicates the `KeyAction.cascade` FK behavior that only fires on a
      // real SQLite DELETE, which a soft-delete never triggers.
      final entries =
          await _db.entriesDao.softDeleteByPlant(id, deletedAt: now);
      for (final entry in entries) {
        if (entry.photoPath != null) photoPaths.add(entry.photoPath!);
        final extra = await _db.entryPhotosDao
            .softDeleteByEntry(entry.id, deletedAt: now);
        photoPaths.addAll(extra.map((p) => p.photoPath));
      }
      await _db.remindersDao.softDeleteByPlant(id, deletedAt: now);
      final plantRev = await _db.syncMetaDao.nextRev();
      await _dao.softDelete(id, deletedAt: now, rev: plantRev);
    });
    await rescheduleNotifications();
    return photoPaths;
  }

  // ---------------------------------------------------------------------------

  /// Rebuilds the whole reminder schedule (irrigation, pesticide and the
  /// recurring care reminders) from the active plants. Called after every
  /// local mutation and after a sync pull — the pull writes plants/entries
  /// straight into the database, so a plant watered, archived or deleted on
  /// another device must have its stale local reminder replaced here rather
  /// than left pending.
  Future<void> rescheduleNotifications() async {
    final plants = (await getAll()).where((p) => p.isActive).toList();
    final species = await _speciesRepo.getAll();
    final speciesById = {for (final s in species) s.id: s};
    final adjustments = await _db.wateringAdjustmentsDao.getAll();

    final items = <PlantWithSpecies>[];
    for (final plant in plants) {
      final plantSpecies = speciesById[plant.speciesId];
      if (plantSpecies == null) {
        // ignore: avoid_print
        print(
            '[PlantsRepository] Species ${plant.speciesId} not found for plant '
            '${plant.id}; irrigation notification skipped');
        continue;
      }
      items.add(PlantWithSpecies(
        plant: plant,
        species: plantSpecies,
        wateringAdjustment: adjustments[plant.id],
      ));
    }

    final plantsById = {for (final plant in plants) plant.id: plant};
    final reminders = [
      for (final status in await RemindersRepository(_db).getAllStatuses())
        if (status.reminder.enabled)
          if (plantsById[status.reminder.plantId] case final plant?)
            PlantReminder(plant: plant, status: status),
    ];
    await _notifications.rescheduleAll(items, reminders: reminders);
  }

  static PlantModel _fromRow(PlantsTableData row) => PlantModel(
        id: row.id,
        speciesId: row.speciesId,
        nickname: row.nickname,
        soilId: row.soilType,
        irrigationFrequencyDays: row.irrigationFrequencyDays,
        acquisitionDate: row.acquisitionDate,
        locationId: row.locationId,
        lastIrrigatedAt: row.lastIrrigatedAt,
        lastPesticideAppliedAt: row.lastPesticideAppliedAt,
        pesticideReapplicationDays: row.pesticideReapplicationDays,
        status: row.status,
        statusChangedAt: row.statusChangedAt,
        parentPlantId: row.parentPlantId,
        coverPhotoId: row.coverPhotoId,
        potId: row.potId,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
        deletedAt: row.deletedAt,
        localRev: row.localRev,
      );

  PlantsTableCompanion _toCompanion(PlantModel m,
          {required DateTime updatedAt, required int rev}) =>
      PlantsTableCompanion.insert(
        id: m.id,
        speciesId: m.speciesId,
        nickname: m.nickname,
        soilType: m.soilId,
        irrigationFrequencyDays: Value(m.irrigationFrequencyDays),
        acquisitionDate: m.acquisitionDate,
        locationId: Value(m.locationId),
        lastIrrigatedAt: Value(m.lastIrrigatedAt),
        lastPesticideAppliedAt: Value(m.lastPesticideAppliedAt),
        pesticideReapplicationDays: Value(m.pesticideReapplicationDays),
        status: Value(m.status),
        statusChangedAt: Value(m.statusChangedAt),
        parentPlantId: Value(m.parentPlantId),
        coverPhotoId: Value(m.coverPhotoId),
        potId: Value(m.potId),
        createdAt: m.createdAt,
        updatedAt: updatedAt,
        localRev: Value(rev),
        deviceId: Value(_db.deviceId),
      );
}
