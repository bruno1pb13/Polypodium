import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../../../core/database/converters.dart';

/// Serializes the active workspace's database (including soft-delete
/// tombstones, so a restored backup can't resurrect deleted rows on a live
/// database) plus the photo files (of entries, soils and defensivos) into a
/// single zip archive.
///
/// Row JSON mirrors the sync wire payloads in DriftSyncStorageAdapter, with
/// `updatedAt`/`deletedAt`/`deviceId` flattened in, so DataImportService can
/// merge a backup with the same LWW rule sync uses.
class DataExportService {
  DataExportService(this._db);

  final AppDatabase _db;

  static const formatName = 'polypodium-backup';
  static const formatVersion = 1;
  static const dataFileName = 'data.json';
  static const photosDirName = 'photos';

  static String suggestedFileName() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'polypodium-backup-${now.year}${two(now.month)}${two(now.day)}-'
        '${two(now.hour)}${two(now.minute)}${two(now.second)}.zip';
  }

  /// Writes the backup to a new file at [path]. Photos are copied into it one
  /// at a time in a separate isolate, so neither their number nor their size
  /// weighs on memory or on the screen.
  Future<void> writeArchive(String path) async {
    final rows = await _db.transaction(() async => _Rows(
          species: await _db.select(_db.speciesTable).get(),
          soils: await _db.select(_db.soilsTable).get(),
          locations: await _db.select(_db.locationsTable).get(),
          pots: await _db.select(_db.potsTable).get(),
          plants: await _db.select(_db.plantsTable).get(),
          entries: await _db.select(_db.entriesTable).get(),
          entryPhotos: await _db.select(_db.entryPhotosTable).get(),
          defensivos: await _db.select(_db.defensivosTable).get(),
          reminders: await _db.select(_db.remindersTable).get(),
        ));
    await _writeInIsolate(rows, path);
  }

  /// [writeArchive] in memory, for small gardens and tests.
  Future<Uint8List> buildArchiveBytes() async {
    final dir = await Directory.systemTemp.createTemp('polypodium-export');
    try {
      final file = File(p.join(dir.path, 'backup.zip'));
      await writeArchive(file.path);
      return await file.readAsBytes();
    } finally {
      await dir.delete(recursive: true);
    }
  }

  // Static, so the closure sent to the isolate can't capture the database.
  static Future<void> _writeInIsolate(_Rows rows, String path) =>
      Isolate.run(() => _write(rows, path));

  static Future<void> _write(_Rows rows, String path) async {
    final _Rows(
      :species,
      :soils,
      :locations,
      :pots,
      :plants,
      :entries,
      :entryPhotos,
      :defensivos,
      :reminders,
    ) = rows;
    final photos = _PhotoNames();

    // Name of each row's photo inside the archive's photos/ folder, null when
    // the file was missing on disk at export time.
    final entryMaps = [
      for (final r in entries)
        {
          'id': r.id,
          'plantId': r.plantId,
          'date': r.date.toIso8601String(),
          'photoPath': r.photoPath,
          'photoFile': r.deletedAt == null ? photos.add(r.photoPath) : null,
          'note': r.note,
          'type': r.type.name,
          'numericValue': r.numericValue,
          'extraData': r.extraData,
          'createdAt': r.createdAt.toIso8601String(),
          'updatedAt': r.updatedAt.toIso8601String(),
          'deletedAt': r.deletedAt?.toIso8601String(),
          'deviceId': r.deviceId,
        },
    ];

    final data = {
      'format': formatName,
      'version': formatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'entities': {
        'species': [
          for (final r in species)
            {
              'id': r.id,
              'scientificName': r.scientificName,
              'popularName': r.popularName,
              'defaultIrrigationFrequencyDays':
                  r.defaultIrrigationFrequencyDays,
              'recommendedSoilIds': r.recommendedSoilTypes,
              'light': r.light?.name,
              'humidity': r.humidity?.name,
              'petToxicity': r.petToxicity.name,
              'floweringMonths': MonthSetConverter.toJson(r.floweringMonths),
              'careNotes': r.careNotes,
              'createdAt': r.createdAt.toIso8601String(),
              'updatedAt': r.updatedAt.toIso8601String(),
              'deletedAt': r.deletedAt?.toIso8601String(),
              'deviceId': r.deviceId,
            }
        ],
        'soils': [
          for (final r in soils)
            {
              'id': r.id,
              'name': r.name,
              'composition': r.composition,
              'imagePath': r.imagePath,
              // Releases that don't know it keep the path alone, as before.
              'imageFile': r.deletedAt == null ? photos.add(r.imagePath) : null,
              'imageSource': r.imageSource,
              'isSeeded': r.isSeeded,
              'createdAt': r.createdAt.toIso8601String(),
              'updatedAt': r.updatedAt.toIso8601String(),
              'deletedAt': r.deletedAt?.toIso8601String(),
              'deviceId': r.deviceId,
            }
        ],
        'locations': [
          for (final r in locations)
            {
              'id': r.id,
              'name': r.name,
              'description': r.description,
              'latitude': r.latitude,
              'longitude': r.longitude,
              'exposedToRain': r.exposedToRain,
              'createdAt': r.createdAt.toIso8601String(),
              'updatedAt': r.updatedAt.toIso8601String(),
              'deletedAt': r.deletedAt?.toIso8601String(),
              'deviceId': r.deviceId,
            }
        ],
        // Releases without pots skip the section, and the plants' potId.
        'pots': [
          for (final r in pots)
            {
              'id': r.id,
              'name': r.name,
              'kind': r.kind.name,
              'diameterCm': r.diameterCm,
              'material': r.material?.name,
              'locationId': r.locationId,
              'notes': r.notes,
              'createdAt': r.createdAt.toIso8601String(),
              'updatedAt': r.updatedAt.toIso8601String(),
              'deletedAt': r.deletedAt?.toIso8601String(),
              'deviceId': r.deviceId,
            }
        ],
        'plants': [
          for (final r in plants)
            {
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
              'updatedAt': r.updatedAt.toIso8601String(),
              'deletedAt': r.deletedAt?.toIso8601String(),
              'deviceId': r.deviceId,
            }
        ],
        'entries': entryMaps,
        // Photos of an entry after its first. Releases without them skip
        // the section and keep only each entry's first photo.
        'entryPhotos': [
          for (final r in entryPhotos)
            {
              'id': r.id,
              'entryId': r.entryId,
              'photoPath': r.photoPath,
              'photoFile': r.deletedAt == null ? photos.add(r.photoPath) : null,
              'position': r.position,
              'createdAt': r.createdAt.toIso8601String(),
              'updatedAt': r.updatedAt.toIso8601String(),
              'deletedAt': r.deletedAt?.toIso8601String(),
              'deviceId': r.deviceId,
            }
        ],
        'defensivos': [
          for (final r in defensivos)
            {
              'id': r.id,
              'name': r.name,
              'category': r.category,
              'customCategoryLabel': r.customCategoryLabel,
              'composition': r.composition,
              'carenciaDays': r.carenciaDays,
              'imagePath': r.imagePath,
              'imageFile': r.deletedAt == null ? photos.add(r.imagePath) : null,
              'imageSource': r.imageSource,
              'createdAt': r.createdAt.toIso8601String(),
              'updatedAt': r.updatedAt.toIso8601String(),
              'deletedAt': r.deletedAt?.toIso8601String(),
              'deviceId': r.deviceId,
            }
        ],
        'reminders': [
          for (final r in reminders)
            {
              'id': r.id,
              'plantId': r.plantId,
              'entryType': r.entryType.name,
              'intervalDays': r.intervalDays,
              'enabled': r.enabled,
              'createdAt': r.createdAt.toIso8601String(),
              'updatedAt': r.updatedAt.toIso8601String(),
              'deletedAt': r.deletedAt?.toIso8601String(),
              'deviceId': r.deviceId,
            }
        ],
      },
    };

    final zip = ZipFileEncoder()..create(path, modified: DateTime.now());
    try {
      final jsonBytes = utf8.encode(jsonEncode(data));
      zip.addArchiveFile(
          ArchiveFile(dataFileName, jsonBytes.length, jsonBytes));
      for (final MapEntry(key: file, value: name) in photos.names.entries) {
        // Already compressed as images: stored as they are, straight from
        // disk.
        await zip.addFile(
            File(file), '$photosDirName/$name', ZipFileEncoder.STORE);
      }
    } finally {
      await zip.close();
    }
  }
}

/// Every row of the database, as sent to the isolate that writes the backup.
class _Rows {
  const _Rows({
    required this.species,
    required this.soils,
    required this.locations,
    required this.pots,
    required this.plants,
    required this.entries,
    required this.entryPhotos,
    required this.defensivos,
    required this.reminders,
  });

  final List<SpeciesTableData> species;
  final List<SoilsTableData> soils;
  final List<LocationsTableData> locations;
  final List<PotsTableData> pots;
  final List<PlantsTableData> plants;
  final List<EntriesTableData> entries;
  final List<EntryPhotosTableData> entryPhotos;
  final List<DefensivosTableData> defensivos;
  final List<RemindersTableData> reminders;
}

/// The photo files going into the archive and their names there.
class _PhotoNames {
  final names = <String, String>{};
  final _taken = <String>{};

  /// The archive name of the photo at [path], or null when there is no such
  /// file. Files of the same name in different folders get names of their own.
  String? add(String? path) {
    // Seeded soils point at images bundled with the app.
    if (path == null || path.isEmpty || path.startsWith('assets/')) return null;
    final known = names[path];
    if (known != null) return known;
    if (!File(path).existsSync()) return null;
    var name = p.basename(path);
    for (var i = 1; !_taken.add(name); i++) {
      name = '${p.basenameWithoutExtension(path)}_$i${p.extension(path)}';
    }
    return names[path] = name;
  }
}
