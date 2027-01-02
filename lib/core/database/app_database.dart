import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show CommonDatabase, SqliteException;

import '../enums.dart';
import '../l10n/l10n.dart';
import '../../features/defensivos/data/defensivos_dao.dart';
import '../../features/defensivos/data/defensivos_table.dart';
import '../../features/entries/data/entries_dao.dart';
import '../../features/entries/data/entries_table.dart';
import '../../features/entries/data/entry_authors_dao.dart';
import '../../features/entries/data/entry_authors_table.dart';
import '../../features/entries/data/entry_photos_dao.dart';
import '../../features/entries/data/entry_photos_table.dart';
import '../../features/locations/data/locations_dao.dart';
import '../../features/locations/data/locations_table.dart';
import '../../features/plants/data/plants_dao.dart';
import '../../features/plants/data/plants_table.dart';
import '../../features/pots/data/pots_dao.dart';
import '../../features/pots/data/pots_table.dart';
import '../../features/reminders/data/reminders_dao.dart';
import '../../features/reminders/data/reminders_table.dart';
import '../../features/species/data/species_dao.dart';
import '../../features/species/data/species_table.dart';
import '../../features/soils/data/soils_dao.dart';
import '../../features/soils/data/soils_table.dart';
import '../../features/weather/data/local_weather_regions_dao.dart';
import '../../features/weather/data/local_weather_regions_table.dart';
import '../../features/weather/data/watering_adjustments_dao.dart';
import '../../features/weather/data/watering_adjustments_table.dart';
import 'converters.dart';
import 'photo_records_table.dart';
import 'sync_cursors_dao.dart';
import 'sync_cursors_table.dart';
import 'sync_meta_dao.dart';
import 'sync_meta_table.dart';

export '../../features/defensivos/data/defensivos_table.dart';
export '../../features/entries/data/entries_table.dart';
export '../../features/entries/data/entry_authors_table.dart';
export '../../features/entries/data/entry_photos_table.dart';
export '../../features/locations/data/locations_table.dart';
export '../../features/plants/data/plants_table.dart';
export '../../features/pots/data/pots_table.dart';
export '../../features/reminders/data/reminders_table.dart';
export '../../features/soils/data/soils_table.dart';
export '../../features/species/data/species_table.dart';
export '../../features/weather/data/local_weather_regions_table.dart';
export '../../features/weather/data/watering_adjustments_table.dart';
export 'photo_records_table.dart';
export 'sync_cursors_table.dart';
export 'sync_meta_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    SpeciesTable,
    PlantsTable,
    EntriesTable,
    EntryPhotosTable,
    LocationsTable,
    SoilsTable,
    PotsTable,
    DefensivosTable,
    RemindersTable,
    SyncMetaTable,
    SyncCursorsTable,
    SyncEntryTypesTable,
    SyncEntityTypesTable,
    SyncConfirmedEntityTypesTable,
    WateringAdjustmentsTable,
    LocalWeatherRegionsTable,
    PhotoRecordsTable,
    EntryAuthorsTable,
    GardenMembersTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({String fileName = 'polypodium.db', this.deviceId})
      : super(_openConnection(fileName));
  AppDatabase.forTesting(super.executor, {this.deviceId});

  /// This device's id in the workspace owning this database (null for the
  /// local workspace). Every local write stamps it on the row's `deviceId`
  /// next to the new `localRev`, while a pulled row keeps its sender's id,
  /// so each row records who wrote its current version: the LWW tiebreak
  /// (`incomingWins`) needs it to resolve exact `updatedAt` ties the same
  /// way the server does.
  final String? deviceId;

  @override
  int get schemaVersion => 26;

  late final SpeciesDao speciesDao = SpeciesDao(this);
  late final PlantsDao plantsDao = PlantsDao(this);
  late final EntriesDao entriesDao = EntriesDao(this);
  late final EntryPhotosDao entryPhotosDao = EntryPhotosDao(this);
  late final EntryAuthorsDao entryAuthorsDao = EntryAuthorsDao(this);
  late final LocationsDao locationsDao = LocationsDao(this);
  late final SoilsDao soilsDao = SoilsDao(this);
  late final PotsDao potsDao = PotsDao(this);
  late final DefensivosDao defensivosDao = DefensivosDao(this);
  late final RemindersDao remindersDao = RemindersDao(this);
  late final SyncMetaDao syncMetaDao = SyncMetaDao(this);
  late final SyncCursorsDao syncCursorsDao = SyncCursorsDao(this);
  late final WateringAdjustmentsDao wateringAdjustmentsDao =
      WateringAdjustmentsDao(this);
  late final LocalWeatherRegionsDao localWeatherRegionsDao =
      LocalWeatherRegionsDao(this);

  Future<void> _seedFresh() async {
    await into(syncMetaTable).insertOnConflictUpdate(
      SyncMetaTableCompanion.insert(
          id: const Value(0), nextLocalRev: const Value(1)),
    );
    final now = DateTime.now();
    // Seeded soils are persisted (and synced) as regular data, so they are
    // created once in the device language at database-creation time.
    final l10n = systemL10n();
    for (final type in SoilType.values) {
      await into(soilsTable).insertOnConflictUpdate(
        SoilsTableCompanion.insert(
          id: type.name,
          name: type.label(l10n),
          composition: Value(type.description(l10n)),
          imagePath: Value(type.imagePath),
          imageSource: Value(type.imageSource),
          createdAt: now,
          updatedAt: now,
          isSeeded: const Value(true),
        ),
      );
    }
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
          await _seedFresh();
        },
        onUpgrade: (m, from, to) async {
          if (from < 10) {
            // Pull/ack + row-versioning rewrite of sync (event-log ->
            // per-row rev/updatedAt/deletedAt). No production data exists
            // yet to preserve across this shape change, so upgrading from
            // any prior schema just resets to a fresh, empty database
            // rather than carrying forward a chain of dead syncStatus-era
            // migration steps. Drop children before parents and rebuild at
            // the current schema; the later steps assume a v10+ shape, so
            // they must not run here.
            await m.deleteTable('reminders');
            await m.deleteTable('entries');
            await m.deleteTable('plants');
            await m.deleteTable('species');
            await m.deleteTable('soils');
            await m.deleteTable('locations');
            await m.deleteTable('defensivos');
            await m.deleteTable('sync_queue');
            await m.deleteTable('sync_meta');
            await m.deleteTable('sync_cursors');

            await m.createAll();
            await _createIndexes();
            await _seedFresh();
            return;
          }
          if (from < 11) {
            await m.createTable(defensivosTable);
            await m.addColumn(plantsTable, plantsTable.lastPesticideAppliedAt);
            await m.addColumn(
                plantsTable, plantsTable.pesticideReapplicationDays);
          }
          if (from < 12) {
            await m.addColumn(plantsTable, plantsTable.status);
            await m.addColumn(plantsTable, plantsTable.statusChangedAt);
          }
          if (from < 13) {
            await m.createTable(remindersTable);
          }
          if (from < 15) {
            // Ahead of the v14 step, whose data fix writes device-stamped
            // rows. Tables created by the steps above already have the
            // column; an empty column list means a missing table.
            for (final table in <TableInfo>[
              speciesTable,
              plantsTable,
              entriesTable,
              locationsTable,
              soilsTable,
              defensivosTable,
              remindersTable,
            ]) {
              final columns = await _columnNames(table);
              if (columns.isNotEmpty && !columns.contains('device_id')) {
                await m.addColumn(table, table.columnsByName['device_id']!);
              }
            }
            // The v14 step also creates locations with the current shape.
            await _addExposedToRain(m);
          }
          if (from < 14) {
            // Link any leftover free-text location to a locations row, then
            // drop the legacy column. Stamped as local writes so the links
            // reach the server on the next sync.
            final legacy = await customSelect(
              'SELECT id, location FROM plants WHERE location IS NOT NULL '
              'AND location_id IS NULL AND deleted_at IS NULL',
            ).get();
            for (final row in legacy) {
              final locationId = await locationsDao
                  .resolveLegacyName(row.read<String>('location'));
              if (locationId == null) continue;
              final rev = await syncMetaDao.nextRev();
              await (update(plantsTable)
                    ..where((t) => t.id.equals(row.read<String>('id'))))
                  .write(PlantsTableCompanion(
                locationId: Value(locationId),
                updatedAt: Value(DateTime.now()),
                localRev: Value(rev),
                deviceId: Value(deviceId),
              ));
            }
            // The rebuilt table has the current shape; columns added by
            // later steps don't exist yet in the old one.
            await m.alterTable(TableMigration(plantsTable,
                newColumns: [
              plantsTable.parentPlantId,
              plantsTable.coverPhotoId,
              plantsTable.potId,
            ]));
          }
          if (from < 16) {
            // Species care sheet. Same missing-table guard as the v15 step.
            final columns = await _columnNames(speciesTable);
            if (columns.isNotEmpty) {
              for (final column in <GeneratedColumn>[
                speciesTable.light,
                speciesTable.humidity,
                speciesTable.petToxicity,
                speciesTable.floweringMonths,
                speciesTable.careNotes,
              ]) {
                if (!columns.contains(column.name)) {
                  await m.addColumn(speciesTable, column);
                }
              }
            }
          }
          if (from < 17) {
            // Cutting lineage. The v14 rebuild above already creates it.
            final columns = await _columnNames(plantsTable);
            if (columns.isNotEmpty &&
                !columns.contains(plantsTable.parentPlantId.name)) {
              await m.addColumn(plantsTable, plantsTable.parentPlantId);
            }
          }
          if (from < 18) {
            await m.createTable(syncEntryTypesTable);
          }
          if (from < 19) {
            // Cover photo. The v14 rebuild above already creates it.
            final columns = await _columnNames(plantsTable);
            if (columns.isNotEmpty &&
                !columns.contains(plantsTable.coverPhotoId.name)) {
              await m.addColumn(plantsTable, plantsTable.coverPhotoId);
            }
          }
          if (from < 20) {
            // Several photos per entry; the entity type they sync as is new.
            await m.createTable(entryPhotosTable);
            await m.createTable(syncEntityTypesTable);
          }
          if (from < 21) {
            await m.createTable(syncConfirmedEntityTypesTable);
          }
          if (from < 22) {
            // Pots, several plants per pot. The v14 rebuild above already
            // creates the plant column.
            await m.createTable(potsTable);
            final columns = await _columnNames(plantsTable);
            if (columns.isNotEmpty &&
                !columns.contains(plantsTable.potId.name)) {
              await m.addColumn(plantsTable, plantsTable.potId);
            }
          }
          if (from < 23) {
            // Weather-adjusted watering: the rain exposure of a location
            // (synced) and the server's adjustments (local only).
            await _addExposedToRain(m);
            await m.createTable(wateringAdjustmentsTable);
          }
          if (from < 24) {
            // Forecasts the device fetches itself for the local workspace.
            await m.createTable(localWeatherRegionsTable);
          }
          if (from < 25) {
            await m.createTable(photoRecordsTable);
            await _createIndexes();
          }
          if (from < 26) {
            // Who recorded each entry of a shared garden (local only).
            await m.createTable(entryAuthorsTable);
            await m.createTable(gardenMembersTable);
          }
        },
      );

  /// Columns the app looks rows up by, per table: a plant's diary, the latest
  /// entry of a type, what is still to be pushed and the plants of a pot or
  /// location.
  static const _indexes = {
    'entries': [
      ['plant_id', 'deleted_at', 'date'],
      ['plant_id', 'type', 'date'],
      ['local_rev'],
    ],
    'entry_photos': [
      ['entry_id'],
      ['local_rev'],
    ],
    'plants': [
      ['pot_id'],
      ['location_id'],
      ['local_rev'],
    ],
    'reminders': [
      ['plant_id'],
    ],
  };

  Future<void> _createIndexes() async {
    for (final MapEntry(key: table, value: indexes) in _indexes.entries) {
      final columns = await _columnNames(allTables
          .firstWhere((t) => t.actualTableName == table));
      if (columns.isEmpty) continue;
      for (final index in indexes) {
        await customStatement('CREATE INDEX IF NOT EXISTS '
            'idx_${table}_${index.join('_')} ON $table (${index.join(', ')})');
      }
    }
  }

  /// Adds locations.exposed_to_rain unless the table is missing or already
  /// has it.
  Future<void> _addExposedToRain(Migrator m) async {
    final columns = await _columnNames(locationsTable);
    if (columns.isNotEmpty &&
        !columns.contains(locationsTable.exposedToRain.name)) {
      await m.addColumn(locationsTable, locationsTable.exposedToRain);
    }
  }

  /// How many synced rows (tombstones included) were written here past the
  /// local rev [cursor].
  Future<int> countLocalChangesSince(int cursor) async {
    final tables = <TableInfo>[
      speciesTable,
      soilsTable,
      locationsTable,
      potsTable,
      defensivosTable,
      plantsTable,
      entriesTable,
      entryPhotosTable,
      remindersTable,
    ];
    final counts = [
      for (final table in tables)
        '(SELECT COUNT(*) FROM ${table.actualTableName} WHERE local_rev > ?1)',
    ];
    final row = await customSelect('SELECT ${counts.join(' + ')} AS pending',
        variables: [Variable.withInt(cursor)]).getSingle();
    return row.read<int>('pending');
  }

  Future<List<String>> _columnNames(TableInfo table) =>
      customSelect('SELECT name FROM pragma_table_info(?)',
              variables: [Variable(table.actualTableName)])
          .map((row) => row.read<String>('name'))
          .get();

  static LazyDatabase _openConnection(String fileName) {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      return openFile(File(p.join(dir.path, fileName)));
    });
  }

  /// Opens [file] in a background isolate. Write-ahead logging keeps the
  /// screens reading while a sync writes; the WorkManager and notification
  /// isolates open the same file, so writes wait for their locks instead of
  /// failing with SQLITE_BUSY.
  @visibleForTesting
  static QueryExecutor openFile(File file) =>
      NativeDatabase.createInBackground(file, setup: _configure);

  /// Sent to the background isolate, so it must not capture anything.
  static void _configure(CommonDatabase raw) {
    raw.execute('PRAGMA busy_timeout = 5000;');
    try {
      raw.execute('PRAGMA journal_mode = WAL;');
    } on SqliteException {
      // The switch needs the file to itself the first time. Another isolate
      // holding it is no reason not to open: the next launch switches.
    }
  }
}
