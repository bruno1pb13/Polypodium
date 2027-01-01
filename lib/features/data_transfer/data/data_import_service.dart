import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:polypodium_core/polypodium_core.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/converters.dart';
import '../../../core/enums.dart';
import '../../../core/storage/photo_storage.dart';
import '../../plants/data/plant_care_dates.dart';
import 'backup_archive.dart';

export 'backup_archive.dart' show InvalidBackupException, InvalidBackupKind;

class ImportSummary {
  const ImportSummary({required this.applied, required this.skipped});

  /// Rows written to the database.
  final int applied;

  /// Rows ignored because the local copy was newer (same LWW rule as sync).
  final int skipped;
}

/// Merges a backup produced by DataExportService into the active workspace.
///
/// Rows are merged with the same last-write-wins rule sync uses (a strictly
/// older backup row never overwrites newer local data) and every applied row
/// is stamped with a fresh localRev, so on a remote workspace the imported
/// data is pushed to the server on the next sync.
class DataImportService {
  DataImportService(this._db, this._photos, {Future<void> Function()? onImported})
      : _careDates = PlantCareDates(_db, stampWrites: true),
        _onImported = onImported;

  final AppDatabase _db;
  final PhotoStorage _photos;
  final PlantCareDates _careDates;

  /// Runs after rows were written, for what follows from them elsewhere
  /// (reminders, sync).
  final Future<void> Function()? _onImported;

  /// [importFromFile] for a backup already in memory.
  Future<ImportSummary> importFromBytes(Uint8List bytes) async {
    final dir = await Directory.systemTemp.createTemp('polypodium-import');
    try {
      final file = File(p.join(dir.path, 'backup'));
      await file.writeAsBytes(bytes);
      return await importFromFile(file.path);
    } finally {
      await dir.delete(recursive: true);
    }
  }

  /// Imports the backup at [path], a zip or its bare data.json. It is read in
  /// a separate isolate that unpacks the photos one by one to a temporary
  /// folder.
  Future<ImportSummary> importFromFile(String path) async {
    final staging = await Directory.systemTemp.createTemp('polypodium-photos');
    try {
      final summary =
          await _import(await readBackupArchive(path, staging.path));
      if (summary.applied > 0) await _onImported?.call();
      return summary;
    } finally {
      await staging.delete(recursive: true);
    }
  }

  Future<ImportSummary> _import(BackupArchive parsed) async {
    final entities = parsed.data['entities'];
    if (entities is! Map<String, dynamic>) {
      throw const InvalidBackupException(
          InvalidBackupKind.corrupt, 'missing entities section');
    }

    List<Map<String, dynamic>> rowsOf(String key) {
      final list = entities[key];
      if (list == null) return const [];
      return (list as List<dynamic>).cast<Map<String, dynamic>>();
    }

    // Photos are written before the transaction because the rewritten
    // photoPath must be known at upsert time. If the transaction fails, the
    // files stay and the next attempt reuses them.
    final entryRows = rowsOf('entries');
    // Backups made before schema v20 have no such section.
    final entryPhotoRows = rowsOf('entryPhotos');
    final photoPaths = <String, String>{};
    for (final photoFile in {
      for (final row in [...entryRows, ...entryPhotoRows]) row['photoFile'],
      // Backups made before they carried these images have no such field.
      for (final row in [...rowsOf('soils'), ...rowsOf('defensivos')])
        row['imageFile'],
    }.whereType<String>()) {
      final unpacked = parsed.photos[photoFile];
      if (unpacked == null) continue;
      photoPaths[photoFile] = await _photos.restorePhoto(
          await File(unpacked).readAsBytes(), photoFile);
    }

    var applied = 0;
    var skipped = 0;
    // Plants whose care dates may need another look, with the row each had
    // before the import when it was replaced.
    final plantsBefore = <String, PlantsTableData?>{};

    try {
      await _db.transaction(() async {
        // FK-dependency order, same as sync replay.
        for (final row in rowsOf('species')) {
          if (await _applySpecies(row)) {
            applied++;
          } else {
            skipped++;
          }
        }
        for (final row in rowsOf('soils')) {
          if (await _applySoil(row, photoPaths)) {
            applied++;
          } else {
            skipped++;
          }
        }
        for (final row in rowsOf('locations')) {
          if (await _applyLocation(row)) {
            applied++;
          } else {
            skipped++;
          }
        }
        // Backups made before schema v22 have no such section.
        for (final row in rowsOf('pots')) {
          if (await _applyPot(row)) {
            applied++;
          } else {
            skipped++;
          }
        }
        for (final row in rowsOf('defensivos')) {
          if (await _applyDefensivo(row, photoPaths)) {
            applied++;
          } else {
            skipped++;
          }
        }
        for (final row in rowsOf('plants')) {
          final before = await _db.plantsDao.getById(row['id'] as String);
          if (await _applyPlant(row)) {
            applied++;
            plantsBefore[row['id'] as String] = before;
          } else {
            skipped++;
          }
        }
        for (final row in entryRows) {
          final before = await _db.entriesDao.getById(row['id'] as String);
          if (await _applyEntry(row, photoPaths)) {
            applied++;
            final plantId = row['plantId'] as String;
            plantsBefore.putIfAbsent(plantId, () => null);
            if (before != null) {
              await _careDates.entryWritten(
                  plantId, EntryType.fromName(row['type'] as String)!, before);
            }
          } else {
            skipped++;
          }
        }
        for (final row in entryPhotoRows) {
          if (await _applyEntryPhoto(row, photoPaths)) {
            applied++;
          } else {
            skipped++;
          }
        }
        // Backups made before reminders existed have no such section.
        for (final row in rowsOf('reminders')) {
          if (await _applyReminder(row)) {
            applied++;
          } else {
            skipped++;
          }
        }

        // Imported entries may be newer than what the plants say. A change
        // here is a local write like the rest of the import.
        for (final MapEntry(key: plantId, value: before)
            in plantsBefore.entries) {
          await _careDates.plantWritten(plantId, before);
        }
      });
    } on InvalidBackupException {
      rethrow;
    } catch (e) {
      throw InvalidBackupException(InvalidBackupKind.corrupt, '$e');
    }

    return ImportSummary(applied: applied, skipped: skipped);
  }

  /// Where the photo of a row ends up: the file restored from the archive,
  /// else the exported path, which still resolves when restoring on the same
  /// device, else the photo the local row already has.
  String? _photoPath(Object? file, String? exported, String? current,
      Map<String, String> photoPaths) {
    final restored = photoPaths[file];
    if (restored != null) return restored;
    if (exported != null &&
        current != null &&
        !File(exported).existsSync() &&
        File(current).existsSync()) {
      return current;
    }
    return exported;
  }

  // -- per-entity appliers ---------------------------------------------------

  DateTime _updatedAt(Map<String, dynamic> row) =>
      DateTime.parse(row['updatedAt'] as String);

  /// The sync LWW rule, with the backup row as the incoming change. Backups
  /// made before rows carried a deviceId compare as an unknown writer. An
  /// applied row is a fresh local write (new localRev, pushed as this
  /// device), so it is stamped with this device's id, not the backup's.
  bool _incomingWins(Map<String, dynamic> row, DateTime updatedAt,
          DateTime? localUpdatedAt, String? localDeviceId) =>
      incomingWins(
        incomingUpdatedAt: updatedAt,
        incomingDeviceId: row['deviceId'] as String?,
        currentUpdatedAt: localUpdatedAt,
        currentDeviceId: localDeviceId,
      );

  DateTime? _deletedAt(Map<String, dynamic> row) => row['deletedAt'] != null
      ? DateTime.parse(row['deletedAt'] as String)
      : null;

  Future<bool> _applySpecies(Map<String, dynamic> row) async {
    final existing = await _db.speciesDao.getById(row['id'] as String);
    final updatedAt = _updatedAt(row);
    if (!_incomingWins(
        row, updatedAt, existing?.updatedAt, existing?.deviceId)) {
      return false;
    }
    final rev = await _db.syncMetaDao.nextRev();
    await _db.speciesDao.upsert(SpeciesTableCompanion.insert(
      id: row['id'] as String,
      scientificName: row['scientificName'] as String,
      popularName: row['popularName'] as String,
      defaultIrrigationFrequencyDays:
          Value(row['defaultIrrigationFrequencyDays'] as int?),
      recommendedSoilTypes:
          (row['recommendedSoilIds'] as List<dynamic>?)?.cast<String>() ?? [],
      // Backups from before schema v16 have no care sheet.
      light: Value(LightRequirement.fromName(row['light'] as String?)),
      humidity: Value(HumidityLevel.fromName(row['humidity'] as String?)),
      petToxicity: Value(PetToxicity.fromName(row['petToxicity'] as String?)),
      floweringMonths:
          Value(MonthSetConverter.fromJson(row['floweringMonths'])),
      careNotes: Value(row['careNotes'] as String?),
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: updatedAt,
      deletedAt: Value(_deletedAt(row)),
      localRev: Value(rev),
      deviceId: Value(_db.deviceId),
    ));
    return true;
  }

  Future<bool> _applySoil(
      Map<String, dynamic> row, Map<String, String> photoPaths) async {
    final existing = await _db.soilsDao.getSoilById(row['id'] as String);
    final updatedAt = _updatedAt(row);
    if (!_incomingWins(
        row, updatedAt, existing?.updatedAt, existing?.deviceId)) {
      return false;
    }
    final rev = await _db.syncMetaDao.nextRev();
    await _db.soilsDao.insertSoil(SoilsTableCompanion.insert(
      id: row['id'] as String,
      name: row['name'] as String,
      composition: Value(row['composition'] as String?),
      imagePath: Value(_photoPath(row['imageFile'],
          row['imagePath'] as String?, existing?.imagePath, photoPaths)),
      imageSource: Value(row['imageSource'] as String?),
      isSeeded: Value(row['isSeeded'] as bool? ?? false),
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: updatedAt,
      deletedAt: Value(_deletedAt(row)),
      localRev: Value(rev),
      deviceId: Value(_db.deviceId),
    ));
    return true;
  }

  Future<bool> _applyLocation(Map<String, dynamic> row) async {
    final existing = await _db.locationsDao.getById(row['id'] as String);
    final updatedAt = _updatedAt(row);
    if (!_incomingWins(
        row, updatedAt, existing?.updatedAt, existing?.deviceId)) {
      return false;
    }
    final rev = await _db.syncMetaDao.nextRev();
    await _db.locationsDao.upsert(LocationsTableCompanion.insert(
      id: row['id'] as String,
      name: row['name'] as String,
      description: Value(row['description'] as String?),
      latitude: Value((row['latitude'] as num?)?.toDouble()),
      longitude: Value((row['longitude'] as num?)?.toDouble()),
      exposedToRain: Value(row['exposedToRain'] == true),
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: updatedAt,
      deletedAt: Value(_deletedAt(row)),
      localRev: Value(rev),
      deviceId: Value(_db.deviceId),
    ));
    return true;
  }

  Future<bool> _applyPot(Map<String, dynamic> row) async {
    final existing = await _db.potsDao.getById(row['id'] as String);
    final updatedAt = _updatedAt(row);
    if (!_incomingWins(
        row, updatedAt, existing?.updatedAt, existing?.deviceId)) {
      return false;
    }
    final rev = await _db.syncMetaDao.nextRev();
    await _db.potsDao.upsert(PotsTableCompanion.insert(
      id: row['id'] as String,
      name: row['name'] as String? ?? '',
      kind: Value(PotKind.fromName(row['kind'] as String?)),
      diameterCm: Value((row['diameterCm'] as num?)?.toDouble()),
      material: Value(PotMaterial.fromName(row['material'] as String?)),
      locationId: Value(row['locationId'] as String?),
      notes: Value(row['notes'] as String?),
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: updatedAt,
      deletedAt: Value(_deletedAt(row)),
      localRev: Value(rev),
      deviceId: Value(_db.deviceId),
    ));
    return true;
  }

  Future<bool> _applyPlant(Map<String, dynamic> row) async {
    final existing = await _db.plantsDao.getById(row['id'] as String);
    final updatedAt = _updatedAt(row);
    if (!_incomingWins(
        row, updatedAt, existing?.updatedAt, existing?.deviceId)) {
      return false;
    }
    // Backups made before schema v14 may hold a legacy free-text location.
    final locationId = row['locationId'] as String? ??
        (row['deletedAt'] == null
            ? await _db.locationsDao
                .resolveLegacyName(row['location'] as String?)
            : null);
    final rev = await _db.syncMetaDao.nextRev();
    await _db.plantsDao.upsert(PlantsTableCompanion.insert(
      id: row['id'] as String,
      speciesId: row['speciesId'] as String,
      nickname: row['nickname'] as String,
      soilType: row['soilId'] as String,
      irrigationFrequencyDays: Value(row['irrigationFrequencyDays'] as int?),
      acquisitionDate: DateTime.parse(row['acquisitionDate'] as String),
      locationId: Value(locationId),
      lastIrrigatedAt: Value(row['lastIrrigatedAt'] != null
          ? DateTime.parse(row['lastIrrigatedAt'] as String)
          : null),
      lastPesticideAppliedAt: Value(row['lastPesticideAppliedAt'] != null
          ? DateTime.parse(row['lastPesticideAppliedAt'] as String)
          : null),
      pesticideReapplicationDays:
          Value(row['pesticideReapplicationDays'] as int?),
      // Backups made before plant status existed have no such field.
      status: Value(PlantStatus.fromName(row['status'] as String?)),
      statusChangedAt: Value(row['statusChangedAt'] != null
          ? DateTime.parse(row['statusChangedAt'] as String)
          : null),
      // Backups from before schema v17 have no lineage.
      parentPlantId: Value(row['parentPlantId'] as String?),
      // Backups from before schema v19 have no cover photo.
      coverPhotoId: Value(row['coverPhotoId'] as String?),
      // Backups from before schema v22 have no pots.
      potId: Value(row['potId'] as String?),
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: updatedAt,
      deletedAt: Value(_deletedAt(row)),
      localRev: Value(rev),
      deviceId: Value(_db.deviceId),
    ));
    return true;
  }

  Future<bool> _applyEntry(
      Map<String, dynamic> row, Map<String, String> photoPaths) async {
    // Entry types unknown to this version (newer backup) are skipped.
    final type = EntryType.fromName(row['type'] as String?);
    if (type == null) return false;
    final existing = await _db.entriesDao.getById(row['id'] as String);
    final updatedAt = _updatedAt(row);
    if (!_incomingWins(
        row, updatedAt, existing?.updatedAt, existing?.deviceId)) {
      return false;
    }
    final photoPath = _photoPath(row['photoFile'], row['photoPath'] as String?,
        existing?.photoPath, photoPaths);
    final rev = await _db.syncMetaDao.nextRev();
    await _db.entriesDao.upsert(EntriesTableCompanion.insert(
      id: row['id'] as String,
      plantId: row['plantId'] as String,
      date: DateTime.parse(row['date'] as String),
      photoPath: Value(photoPath),
      note: Value(row['note'] as String?),
      type: type,
      numericValue: Value((row['numericValue'] as num?)?.toDouble()),
      extraData: Value(row['extraData'] as String?),
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: updatedAt,
      deletedAt: Value(_deletedAt(row)),
      localRev: Value(rev),
      deviceId: Value(_db.deviceId),
    ));
    return true;
  }

  Future<bool> _applyEntryPhoto(
      Map<String, dynamic> row, Map<String, String> photoPaths) async {
    final existing = await _db.entryPhotosDao.getById(row['id'] as String);
    final updatedAt = _updatedAt(row);
    if (!_incomingWins(
        row, updatedAt, existing?.updatedAt, existing?.deviceId)) {
      return false;
    }
    final photoPath = _photoPath(row['photoFile'], row['photoPath'] as String,
        existing?.photoPath, photoPaths)!;
    final rev = await _db.syncMetaDao.nextRev();
    await _db.entryPhotosDao.upsert(EntryPhotosTableCompanion.insert(
      id: row['id'] as String,
      entryId: row['entryId'] as String,
      photoPath: photoPath,
      position: Value(row['position'] as int? ?? 0),
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: updatedAt,
      deletedAt: Value(_deletedAt(row)),
      localRev: Value(rev),
      deviceId: Value(_db.deviceId),
    ));
    return true;
  }

  Future<bool> _applyDefensivo(
      Map<String, dynamic> row, Map<String, String> photoPaths) async {
    final existing = await _db.defensivosDao.getDefensivoById(row['id'] as String);
    final updatedAt = _updatedAt(row);
    if (!_incomingWins(
        row, updatedAt, existing?.updatedAt, existing?.deviceId)) {
      return false;
    }
    final rev = await _db.syncMetaDao.nextRev();
    await _db.defensivosDao.insertDefensivo(DefensivosTableCompanion.insert(
      id: row['id'] as String,
      name: row['name'] as String,
      category: Value(row['category'] as String?),
      customCategoryLabel: Value(row['customCategoryLabel'] as String?),
      composition: Value(row['composition'] as String?),
      carenciaDays: Value(row['carenciaDays'] as int?),
      imagePath: Value(_photoPath(row['imageFile'],
          row['imagePath'] as String?, existing?.imagePath, photoPaths)),
      imageSource: Value(row['imageSource'] as String?),
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: updatedAt,
      deletedAt: Value(_deletedAt(row)),
      localRev: Value(rev),
      deviceId: Value(_db.deviceId),
    ));
    return true;
  }

  Future<bool> _applyReminder(Map<String, dynamic> row) async {
    // Entry types unknown to this version (newer backup) are skipped.
    final entryType = EntryType.values.asNameMap()[row['entryType']];
    if (entryType == null) return false;
    final existing = await _db.remindersDao.getById(row['id'] as String);
    final updatedAt = _updatedAt(row);
    if (!_incomingWins(
        row, updatedAt, existing?.updatedAt, existing?.deviceId)) {
      return false;
    }
    final rev = await _db.syncMetaDao.nextRev();
    await _db.remindersDao.upsert(RemindersTableCompanion.insert(
      id: row['id'] as String,
      plantId: row['plantId'] as String,
      entryType: entryType,
      intervalDays: row['intervalDays'] as int,
      enabled: Value(row['enabled'] as bool? ?? true),
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: updatedAt,
      deletedAt: Value(_deletedAt(row)),
      localRev: Value(rev),
      deviceId: Value(_db.deviceId),
    ));
    return true;
  }
}
