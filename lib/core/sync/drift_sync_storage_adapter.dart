import 'package:drift/drift.dart';
import 'package:polypodium_core/polypodium_core.dart';

import '../../features/entries/domain/entry_author.dart';
import '../../features/plants/data/plant_care_dates.dart';
import '../database/app_database.dart';
import '../database/converters.dart';
import '../enums.dart';
import 'drift_photo_record_store.dart';
import 'i_photo_record_store.dart';
import 'i_sync_storage_adapter.dart';

/// Drift-backed implementation of the sync storage contract. Absorbs the
/// per-entity read/apply logic that used to live in SyncService's
/// `_applyXEvent` methods -- now unified into a single "LWW-compare, then
/// upsert the full row" path per type, since every change now carries the
/// complete row plus a `deletedAt` flag rather than a create/update/delete
/// operation tag.
class DriftSyncStorageAdapter implements ISyncStorageAdapter {
  DriftSyncStorageAdapter(this._db)
      : _careDates = PlantCareDates(_db),
        photoRecords = DriftPhotoRecordStore(_db);

  final AppDatabase _db;
  @override
  final IPhotoRecordStore photoRecords;
  final PlantCareDates _careDates;

  /// In FK-dependency order. `bed` is the wire name of pots (PotsTable):
  /// the app calls them pots, but every server has stored `bed` rows since
  /// its first per-entity tables, so the historical name is kept and no
  /// server change or re-push is needed.
  static const _entityTypes = [
    'species',
    'soil',
    'location',
    'bed',
    'plant',
    'entry',
    'entry_photo',
    'defensivo',
    'reminder',
  ];

  @override
  Set<String> get entityTypes => _entityTypes.toSet();

  @override
  Future<void> saveEntryAuthors(Map<String, EntryAuthor> authors) =>
      _db.entryAuthorsDao.saveAll(authors);

  @override
  Future<List<SyncChange>> localChangesSince(
    int since, {
    required int limit,
    required String deviceId,
  }) async {
    final candidates = <SyncChange>[];

    for (final entityType in _entityTypes) {
      final rows = await _changesSinceFor(entityType, since, limit + 1);
      for (final row in rows) {
        candidates.add(_toChange(entityType, row, deviceId));
      }
    }

    candidates.sort((a, b) => a.rev.compareTo(b.rev));
    return _cutAtRev(candidates, limit, _entityTypes, deviceId);
  }

  @override
  Future<List<SyncChange>> localChangesOfTypeSince(
    String entityType,
    int since, {
    required int limit,
    required String deviceId,
  }) async {
    final rows = await _changesSinceFor(entityType, since, limit + 1);
    return _cutAtRev(
        [for (final row in rows) _toChange(entityType, row, deviceId)],
        limit,
        [entityType],
        deviceId);
  }

  /// The first [limit] of [sorted], without splitting rows that share a rev:
  /// the cursor moves past a rev as a whole, so the ones left out would never
  /// be sent. Every write takes its own rev now, but older releases stamped
  /// whole groups with one, and those may still be waiting to be pushed.
  Future<List<SyncChange>> _cutAtRev(List<SyncChange> sorted, int limit,
      List<String> entityTypes, String deviceId) async {
    if (sorted.length <= limit) return sorted;
    final lastRev = sorted[limit - 1].rev;
    if (sorted[limit].rev != lastRev) return sorted.sublist(0, limit);
    final whole = [
      for (final change in sorted)
        if (change.rev < lastRev) change,
    ];
    // What fits goes now; the group starts the next page.
    if (whole.isNotEmpty) return whole;
    return [
      for (final entityType in entityTypes)
        for (final row
            in await _changesSinceFor(entityType, lastRev - 1, _unlimited))
          if (_toChange(entityType, row, deviceId) case final change
              when change.rev == lastRev)
            change,
    ];
  }

  static const _unlimited = 0x7fffffff;

  @override
  Future<void> applyRemoteChange(SyncChange change) =>
      _db.transaction(() => _apply(change));

  @override
  Future<void> applyRemoteChanges(List<SyncChange> changes) async {
    try {
      await _db.transaction(() async {
        for (final change in changes) {
          await _apply(change);
        }
      });
    } catch (_) {
      // Nothing was kept. Apply what comes before the failing change, which
      // throws again here.
      for (final change in changes) {
        await applyRemoteChange(change);
      }
    }
  }

  @override
  Future<({bool applies, String? photoPath})> photoChangeOutcome(
      SyncChange change) async {
    if (change.entityType == 'entry') {
      final existing = await _db.entriesDao.getById(change.entityId);
      final known = EntryType.fromName(change.payload['type'] as String?);
      return (
        applies: known != null &&
            _incomingWins(change, existing?.updatedAt, existing?.deviceId),
        photoPath: existing?.photoPath,
      );
    }
    final existing = await _db.entryPhotosDao.getById(change.entityId);
    return (
      applies: _incomingWins(change, existing?.updatedAt, existing?.deviceId),
      photoPath: existing?.photoPath,
    );
  }

  Future<void> _apply(SyncChange change) async {
    switch (change.entityType) {
      case 'species':
        await _applySpecies(change);
      case 'plant':
        await _applyPlant(change);
      case 'entry':
        await _applyEntry(change);
      case 'entry_photo':
        await _applyEntryPhoto(change);
      case 'location':
        await _applyLocation(change);
      case 'bed':
        await _applyPot(change);
      case 'soil':
        await _applySoil(change);
      case 'defensivo':
        await _applyDefensivo(change);
      case 'reminder':
        await _applyReminder(change);
    }
  }

  // -- read side -------------------------------------------------------------

  Future<List<dynamic>> _changesSinceFor(
      String entityType, int since, int limit) {
    switch (entityType) {
      case 'species':
        return _db.speciesDao.changesSince(since, limit: limit);
      case 'plant':
        return _db.plantsDao.changesSince(since, limit: limit);
      case 'entry':
        return _db.entriesDao.changesSince(since, limit: limit);
      case 'entry_photo':
        return _db.entryPhotosDao.changesSince(since, limit: limit);
      case 'location':
        return _db.locationsDao.changesSince(since, limit: limit);
      case 'bed':
        return _db.potsDao.changesSince(since, limit: limit);
      case 'soil':
        return _db.soilsDao.changesSince(since, limit: limit);
      case 'defensivo':
        return _db.defensivosDao.changesSince(since, limit: limit);
      case 'reminder':
        return _db.remindersDao.changesSince(since, limit: limit);
      default:
        throw ArgumentError('Unknown entityType: $entityType');
    }
  }

  SyncChange _toChange(String entityType, dynamic row, String deviceId) {
    late final Map<String, dynamic> payload;
    late final DateTime updatedAt;
    late final DateTime? deletedAt;
    late final int rev;
    late final String entityId;

    switch (entityType) {
      case 'species':
        final r = row as SpeciesTableData;
        entityId = r.id;
        updatedAt = r.updatedAt;
        deletedAt = r.deletedAt;
        rev = r.localRev;
        payload = {
          'id': r.id,
          'scientificName': r.scientificName,
          'popularName': r.popularName,
          'defaultIrrigationFrequencyDays': r.defaultIrrigationFrequencyDays,
          'recommendedSoilIds': r.recommendedSoilTypes,
          'light': r.light?.name,
          'humidity': r.humidity?.name,
          'petToxicity': r.petToxicity.name,
          'floweringMonths': MonthSetConverter.toJson(r.floweringMonths),
          'careNotes': r.careNotes,
          'createdAt': r.createdAt.toIso8601String(),
        };
      case 'plant':
        final r = row as PlantsTableData;
        entityId = r.id;
        updatedAt = r.updatedAt;
        deletedAt = r.deletedAt;
        rev = r.localRev;
        payload = {
          'id': r.id,
          'speciesId': r.speciesId,
          'nickname': r.nickname,
          'soilId': r.soilType,
          'irrigationFrequencyDays': r.irrigationFrequencyDays,
          'acquisitionDate': r.acquisitionDate.toIso8601String(),
          'locationId': r.locationId,
          'lastIrrigatedAt': r.lastIrrigatedAt?.toIso8601String(),
          'lastPesticideAppliedAt':
              r.lastPesticideAppliedAt?.toIso8601String(),
          'pesticideReapplicationDays': r.pesticideReapplicationDays,
          'status': r.status.name,
          'statusChangedAt': r.statusChangedAt?.toIso8601String(),
          'parentPlantId': r.parentPlantId,
          'coverPhotoId': r.coverPhotoId,
          'potId': r.potId,
          'createdAt': r.createdAt.toIso8601String(),
        };
      case 'entry':
        final r = row as EntriesTableData;
        entityId = r.id;
        updatedAt = r.updatedAt;
        deletedAt = r.deletedAt;
        rev = r.localRev;
        payload = {
          'id': r.id,
          'plantId': r.plantId,
          'date': r.date.toIso8601String(),
          'photoPath': r.photoPath,
          'note': r.note,
          'type': r.type.name,
          'numericValue': r.numericValue,
          'extraData': r.extraData,
          'createdAt': r.createdAt.toIso8601String(),
        };
      case 'entry_photo':
        final r = row as EntryPhotosTableData;
        entityId = r.id;
        updatedAt = r.updatedAt;
        deletedAt = r.deletedAt;
        rev = r.localRev;
        payload = {
          'id': r.id,
          'entryId': r.entryId,
          'photoPath': r.photoPath,
          'position': r.position,
          'createdAt': r.createdAt.toIso8601String(),
        };
      case 'location':
        final r = row as LocationsTableData;
        entityId = r.id;
        updatedAt = r.updatedAt;
        deletedAt = r.deletedAt;
        rev = r.localRev;
        payload = {
          'id': r.id,
          'name': r.name,
          'description': r.description,
          'latitude': r.latitude,
          'longitude': r.longitude,
          'exposedToRain': r.exposedToRain,
          'createdAt': r.createdAt.toIso8601String(),
        };
      case 'bed':
        final r = row as PotsTableData;
        entityId = r.id;
        updatedAt = r.updatedAt;
        deletedAt = r.deletedAt;
        rev = r.localRev;
        payload = {
          'id': r.id,
          'name': r.name,
          'kind': r.kind.name,
          'diameterCm': r.diameterCm,
          'material': r.material?.name,
          'locationId': r.locationId,
          'notes': r.notes,
          'createdAt': r.createdAt.toIso8601String(),
        };
      case 'soil':
        final r = row as SoilsTableData;
        entityId = r.id;
        updatedAt = r.updatedAt;
        deletedAt = r.deletedAt;
        rev = r.localRev;
        payload = {
          'id': r.id,
          'name': r.name,
          'composition': r.composition,
          'imagePath': r.imagePath,
          'imageSource': r.imageSource,
          'createdAt': r.createdAt.toIso8601String(),
        };
      case 'defensivo':
        final r = row as DefensivosTableData;
        entityId = r.id;
        updatedAt = r.updatedAt;
        deletedAt = r.deletedAt;
        rev = r.localRev;
        payload = {
          'id': r.id,
          'name': r.name,
          'category': r.category,
          'customCategoryLabel': r.customCategoryLabel,
          'composition': r.composition,
          'carenciaDays': r.carenciaDays,
          'imagePath': r.imagePath,
          'imageSource': r.imageSource,
          'createdAt': r.createdAt.toIso8601String(),
        };
      case 'reminder':
        final r = row as RemindersTableData;
        entityId = r.id;
        updatedAt = r.updatedAt;
        deletedAt = r.deletedAt;
        rev = r.localRev;
        payload = {
          'id': r.id,
          'plantId': r.plantId,
          'entryType': r.entryType.name,
          'intervalDays': r.intervalDays,
          'enabled': r.enabled,
          'createdAt': r.createdAt.toIso8601String(),
        };
      default:
        throw ArgumentError('Unknown entityType: $entityType');
    }

    return SyncChange(
      entityType: entityType,
      entityId: entityId,
      payload: payload,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      deviceId: deviceId,
      rev: rev,
    );
  }

  // -- apply side ------------------------------------------------------------

  /// The server's LWW rule, against the local row's `updatedAt` and the
  /// device that wrote it; the applied row then records [change]'s sender.
  bool _incomingWins(
          SyncChange change, DateTime? localUpdatedAt, String? localDeviceId) =>
      incomingWins(
        incomingUpdatedAt: change.updatedAt,
        incomingDeviceId: change.deviceId,
        currentUpdatedAt: localUpdatedAt,
        currentDeviceId: localDeviceId,
      );

  Future<void> _applySpecies(SyncChange change) async {
    final existing = await _db.speciesDao.getById(change.entityId);
    if (!_incomingWins(change, existing?.updatedAt, existing?.deviceId)) {
      return;
    }
    final p = change.payload;
    final soilIds = (p['recommendedSoilIds'] as List<dynamic>?)?.cast<String>() ?? [];
    await _db.speciesDao.upsert(SpeciesTableCompanion.insert(
      id: change.entityId,
      scientificName: p['scientificName'] as String,
      popularName: p['popularName'] as String,
      defaultIrrigationFrequencyDays:
          Value(p['defaultIrrigationFrequencyDays'] as int?),
      recommendedSoilTypes: soilIds,
      // Older clients don't send the care sheet: it stays empty.
      light: Value(LightRequirement.fromName(p['light'] as String?)),
      humidity: Value(HumidityLevel.fromName(p['humidity'] as String?)),
      petToxicity: Value(PetToxicity.fromName(p['petToxicity'] as String?)),
      floweringMonths: Value(MonthSetConverter.fromJson(p['floweringMonths'])),
      careNotes: Value(p['careNotes'] as String?),
      createdAt: DateTime.parse(p['createdAt'] as String),
      updatedAt: change.updatedAt,
      deletedAt: Value(change.deletedAt),
      localRev: const Value(0),
      deviceId: Value(change.deviceId),
    ));
  }

  Future<void> _applyPlant(SyncChange change) async {
    final existing = await _db.plantsDao.getById(change.entityId);
    if (!_incomingWins(change, existing?.updatedAt, existing?.deviceId)) {
      return;
    }
    final p = change.payload;
    await _db.transaction(() async {
      // Clients from before schema v14 may still send the legacy free-text
      // location without a locationId. The resolved location is a local
      // write that gets pushed; the plant itself stays as received, and other
      // devices resolve the same text to the same location id.
      final locationId = p['locationId'] as String? ??
          (change.deletedAt == null
              ? await _db.locationsDao
                  .resolveLegacyName(p['location'] as String?)
              : null);
      await _upsertPlant(change, locationId);
      await _careDates.plantWritten(change.entityId, existing);
    });
  }

  Future<void> _upsertPlant(SyncChange change, String? locationId) {
    final p = change.payload;
    return _db.plantsDao.upsert(PlantsTableCompanion.insert(
      id: change.entityId,
      speciesId: p['speciesId'] as String,
      nickname: p['nickname'] as String,
      soilType: (p['soilId'] ?? p['soilType']) as String,
      irrigationFrequencyDays: Value(p['irrigationFrequencyDays'] as int?),
      acquisitionDate: DateTime.parse(p['acquisitionDate'] as String),
      locationId: Value(locationId),
      lastIrrigatedAt: Value(p['lastIrrigatedAt'] != null
          ? DateTime.parse(p['lastIrrigatedAt'] as String)
          : null),
      lastPesticideAppliedAt: Value(p['lastPesticideAppliedAt'] != null
          ? DateTime.parse(p['lastPesticideAppliedAt'] as String)
          : null),
      pesticideReapplicationDays:
          Value(p['pesticideReapplicationDays'] as int?),
      // Older clients don't send a status: treat their plants as active.
      status: Value(PlantStatus.fromName(p['status'] as String?)),
      statusChangedAt: Value(p['statusChangedAt'] != null
          ? DateTime.parse(p['statusChangedAt'] as String)
          : null),
      // Older clients don't send it: no known parent.
      parentPlantId: Value(p['parentPlantId'] as String?),
      // Older clients don't send it: back to the latest photo.
      coverPhotoId: Value(p['coverPhotoId'] as String?),
      // Older clients don't send it: out of any pot.
      potId: Value(p['potId'] as String?),
      createdAt: DateTime.parse(p['createdAt'] as String),
      updatedAt: change.updatedAt,
      deletedAt: Value(change.deletedAt),
      localRev: const Value(0),
      deviceId: Value(change.deviceId),
    ));
  }

  Future<void> _applyEntry(SyncChange change) async {
    final p = change.payload;
    // An entry type this app version doesn't know (created by a newer
    // client) can't be represented locally; skip it, as with reminders.
    final entryType = EntryType.fromName(p['type'] as String?);
    if (entryType == null) return;
    final existing = await _db.entriesDao.getById(change.entityId);
    if (!_incomingWins(change, existing?.updatedAt, existing?.deviceId)) {
      return;
    }
    final photoPath = await _settlePhoto(change, existing?.photoPath);
    await _db.entriesDao.upsert(EntriesTableCompanion.insert(
      id: change.entityId,
      plantId: p['plantId'] as String,
      date: DateTime.parse(p['date'] as String),
      photoPath: Value(photoPath),
      note: Value(p['note'] as String?),
      type: entryType,
      numericValue: Value((p['numericValue'] as num?)?.toDouble()),
      extraData: Value(p['extraData'] as String?),
      createdAt: DateTime.parse(p['createdAt'] as String),
      updatedAt: change.updatedAt,
      deletedAt: Value(change.deletedAt),
      localRev: const Value(0),
      deviceId: Value(change.deviceId),
    ));

    await _careDates.entryWritten(p['plantId'] as String, entryType, existing);
  }

  /// The photo file the row of a winning [change] points at, given the
  /// [current] one, noting where that photo stands.
  Future<String?> _settlePhoto(SyncChange change, String? current) async {
    // A tombstone comes with the sender's path, not a downloaded file.
    if (change.deletedAt != null) {
      await photoRecords.forget(change.entityId);
      return current;
    }
    final photoKey = change.payload['photoKey'] as String?;
    final downloaded = change.payload['photoPath'] as String?;
    if (photoKey != null) {
      await photoRecords.save(PhotoRecord(
        entityType: change.entityType,
        entityId: change.entityId,
        status: downloaded != null
            ? PhotoRecordStatus.stored
            : PhotoRecordStatus.downloadFailed,
        photoKey: photoKey,
        photoPath: downloaded ?? current,
      ));
      return downloaded ?? current;
    }
    await photoRecords.forget(change.entityId);
    // The sender has a photo it couldn't send: this one isn't gone.
    if (change.payload['photoUnavailable'] == true) return current;
    return downloaded;
  }

  Future<void> _applyEntryPhoto(SyncChange change) async {
    final existing = await _db.entryPhotosDao.getById(change.entityId);
    if (!_incomingWins(change, existing?.updatedAt, existing?.deviceId)) {
      return;
    }
    final p = change.payload;
    final photoPath = await _settlePhoto(change, existing?.photoPath);
    await _db.entryPhotosDao.upsert(EntryPhotosTableCompanion.insert(
      id: change.entityId,
      entryId: p['entryId'] as String,
      // Empty until the file can be downloaded.
      photoPath: photoPath ?? '',
      position: Value(p['position'] as int? ?? 0),
      createdAt: DateTime.parse(p['createdAt'] as String),
      updatedAt: change.updatedAt,
      deletedAt: Value(change.deletedAt),
      localRev: const Value(0),
      deviceId: Value(change.deviceId),
    ));
  }

  Future<void> _applyLocation(SyncChange change) async {
    final existing = await _db.locationsDao.getById(change.entityId);
    if (!_incomingWins(change, existing?.updatedAt, existing?.deviceId)) {
      return;
    }
    final p = change.payload;
    await _db.locationsDao.upsert(LocationsTableCompanion.insert(
      id: change.entityId,
      name: p['name'] as String,
      description: Value(p['description'] as String?),
      latitude: Value((p['latitude'] as num?)?.toDouble()),
      longitude: Value((p['longitude'] as num?)?.toDouble()),
      exposedToRain: Value(p['exposedToRain'] == true),
      createdAt: DateTime.parse(p['createdAt'] as String),
      updatedAt: change.updatedAt,
      deletedAt: Value(change.deletedAt),
      localRev: const Value(0),
      deviceId: Value(change.deviceId),
    ));
  }

  /// A pot (wire name `bed`). Its location change arrives with the plant
  /// rows the sending device already moved, so nothing cascades here.
  Future<void> _applyPot(SyncChange change) async {
    final existing = await _db.potsDao.getById(change.entityId);
    if (!_incomingWins(change, existing?.updatedAt, existing?.deviceId)) {
      return;
    }
    final p = change.payload;
    await _db.potsDao.upsert(PotsTableCompanion.insert(
      id: change.entityId,
      name: p['name'] as String? ?? '',
      kind: Value(PotKind.fromName(p['kind'] as String?)),
      diameterCm: Value((p['diameterCm'] as num?)?.toDouble()),
      material: Value(PotMaterial.fromName(p['material'] as String?)),
      locationId: Value(p['locationId'] as String?),
      notes: Value(p['notes'] as String?),
      createdAt: DateTime.parse(p['createdAt'] as String),
      updatedAt: change.updatedAt,
      deletedAt: Value(change.deletedAt),
      localRev: const Value(0),
      deviceId: Value(change.deviceId),
    ));
  }

  Future<void> _applySoil(SyncChange change) async {
    final existing = await _db.soilsDao.getSoilById(change.entityId);
    if (!_incomingWins(change, existing?.updatedAt, existing?.deviceId)) {
      return;
    }
    final p = change.payload;
    await _db.soilsDao.insertSoil(SoilsTableCompanion.insert(
      id: change.entityId,
      name: p['name'] as String,
      composition: Value(p['composition'] as String?),
      imagePath: Value(p['imagePath'] as String?),
      imageSource: Value(p['imageSource'] as String?),
      createdAt: DateTime.parse(p['createdAt'] as String),
      updatedAt: change.updatedAt,
      deletedAt: Value(change.deletedAt),
      localRev: const Value(0),
      deviceId: Value(change.deviceId),
      // A soil arriving via sync is never a fresh local seed.
      isSeeded: const Value(false),
    ));
  }

  Future<void> _applyDefensivo(SyncChange change) async {
    final existing = await _db.defensivosDao.getDefensivoById(change.entityId);
    if (!_incomingWins(change, existing?.updatedAt, existing?.deviceId)) {
      return;
    }
    final p = change.payload;
    await _db.defensivosDao.insertDefensivo(DefensivosTableCompanion.insert(
      id: change.entityId,
      name: p['name'] as String,
      category: Value(p['category'] as String?),
      customCategoryLabel: Value(p['customCategoryLabel'] as String?),
      composition: Value(p['composition'] as String?),
      carenciaDays: Value(p['carenciaDays'] as int?),
      imagePath: Value(p['imagePath'] as String?),
      imageSource: Value(p['imageSource'] as String?),
      createdAt: DateTime.parse(p['createdAt'] as String),
      updatedAt: change.updatedAt,
      deletedAt: Value(change.deletedAt),
      localRev: const Value(0),
      deviceId: Value(change.deviceId),
    ));
  }

  Future<void> _applyReminder(SyncChange change) async {
    final p = change.payload;
    // A reminder for an entry type this app version doesn't know (created by
    // a newer client) can't be represented locally; skip it.
    final entryType = EntryType.values.asNameMap()[p['entryType']];
    if (entryType == null) return;
    final existing = await _db.remindersDao.getById(change.entityId);
    if (!_incomingWins(change, existing?.updatedAt, existing?.deviceId)) {
      return;
    }
    await _db.remindersDao.upsert(RemindersTableCompanion.insert(
      id: change.entityId,
      plantId: p['plantId'] as String,
      entryType: entryType,
      intervalDays: p['intervalDays'] as int,
      enabled: Value(p['enabled'] as bool? ?? true),
      createdAt: DateTime.parse(p['createdAt'] as String),
      updatedAt: change.updatedAt,
      deletedAt: Value(change.deletedAt),
      localRev: const Value(0),
      deviceId: Value(change.deviceId),
    ));
  }
}
