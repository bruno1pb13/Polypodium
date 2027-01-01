import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/enums.dart';

part 'entries_dao.g.dart';

/// An entry with its photos after the first, in order.
typedef EntryWithPhotos = (EntriesTableData, List<EntryPhotosTableData>);

@DriftAccessor(tables: [EntriesTable, EntryPhotosTable])
class EntriesDao extends DatabaseAccessor<AppDatabase> with _$EntriesDaoMixin {
  EntriesDao(super.db);

  Future<List<EntriesTableData>> getAll() =>
      (select(entriesTable)..where((t) => t.deletedAt.isNull())).get();

  Future<List<EntriesTableData>> getByPlant(String plantId) =>
      (select(entriesTable)
            ..where((t) => t.plantId.equals(plantId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  Stream<List<EntriesTableData>> watchByPlant(String plantId) =>
      (select(entriesTable)
            ..where((t) => t.plantId.equals(plantId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  /// Active entries of every plant dated on or after [since], newest first.
  Stream<List<EntriesTableData>> watchSince(DateTime since) =>
      (select(entriesTable)
            ..where((t) =>
                t.date.isBiggerOrEqualValue(since) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  /// Plant and date of every active entry dated on or after [since]: just
  /// what a per-day count needs, without loading whole rows.
  Stream<List<(String, DateTime)>> watchDatesSince(DateTime since) {
    final query = selectOnly(entriesTable)
      ..addColumns([entriesTable.plantId, entriesTable.date])
      ..where(entriesTable.date.isBiggerOrEqualValue(since) &
          entriesTable.deletedAt.isNull());
    return query.watch().map((rows) => [
          for (final row in rows)
            (
              row.read(entriesTable.plantId)!,
              row.read(entriesTable.date)!,
            ),
        ]);
  }

  /// Active entries of every plant whose type is one of [types], newest
  /// first.
  Stream<List<EntriesTableData>> watchOfTypes(Iterable<EntryType> types) =>
      (select(entriesTable)
            ..where((t) =>
                t.type.isInValues(types) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  /// Active entries of [plantId], newest first, with their active photos.
  Future<List<EntryWithPhotos>> getByPlantWithPhotos(String plantId) =>
      _byPlantWithPhotos(plantId).get().then(_groupPhotos);

  Stream<List<EntryWithPhotos>> watchByPlantWithPhotos(String plantId) =>
      _byPlantWithPhotos(plantId).watch().map(_groupPhotos);

  JoinedSelectStatement<HasResultSet, dynamic> _byPlantWithPhotos(
          String plantId) =>
      select(entriesTable).join([
        leftOuterJoin(
            entryPhotosTable,
            entryPhotosTable.entryId.equalsExp(entriesTable.id) &
                entryPhotosTable.deletedAt.isNull()),
      ])
        ..where(entriesTable.plantId.equals(plantId) &
            entriesTable.deletedAt.isNull())
        ..orderBy([
          OrderingTerm.desc(entriesTable.date),
          OrderingTerm.asc(entriesTable.id),
          OrderingTerm.asc(entryPhotosTable.position),
        ]);

  List<EntryWithPhotos> _groupPhotos(List<TypedResult> rows) {
    final grouped = <String, EntryWithPhotos>{};
    for (final row in rows) {
      final entry = row.readTable(entriesTable);
      final photos =
          (grouped[entry.id] ??= (entry, <EntryPhotosTableData>[])).$2;
      final photo = row.readTableOrNull(entryPhotosTable);
      if (photo != null) photos.add(photo);
    }
    return grouped.values.toList();
  }

  /// Unfiltered by [deletedAt] -- used by sync apply logic and by
  /// [EntriesRepository.delete] to inspect an entry (including an
  /// already-tombstoned one) regardless of its visibility to the UI.
  Future<EntriesTableData?> getById(String id) =>
      (select(entriesTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<DateTime?> getLastIrrigationDate(String plantId) async {
    final query = select(entriesTable)
      ..where((t) =>
          t.plantId.equals(plantId) &
          t.type.equalsValue(EntryType.irrigation) &
          t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.date)])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row?.date;
  }

  /// Most recent (non-deleted) entry of [type] for [plantId], or null.
  Future<EntriesTableData?> getLastEntryOfType(
      String plantId, EntryType type) async {
    final query = select(entriesTable)
      ..where((t) =>
          t.plantId.equals(plantId) &
          t.type.equalsValue(type) &
          t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.date)])
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// Whether an entry of [type] for [plantId] dated [date] was deleted.
  Future<bool> hasDeletedAt(
      String plantId, EntryType type, DateTime date) async {
    final row = await (select(entriesTable)
          ..where((t) =>
              t.plantId.equals(plantId) &
              t.type.equalsValue(type) &
              t.date.equals(date) &
              t.deletedAt.isNotNull())
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> insert(EntriesTableCompanion companion) =>
      into(entriesTable).insert(companion);

  Future<void> upsert(EntriesTableCompanion companion) =>
      into(entriesTable).insertOnConflictUpdate(companion);

  Future<void> softDelete(String id,
          {required DateTime deletedAt, required int rev}) =>
      (update(entriesTable)..where((t) => t.id.equals(id))).write(
        EntriesTableCompanion(
          deletedAt: Value(deletedAt),
          updatedAt: Value(deletedAt),
          localRev: Value(rev),
          deviceId: Value(attachedDatabase.deviceId),
        ),
      );

  /// Soft-deletes every active entry for [plantId] (replicating the
  /// `KeyAction.cascade` FK behavior that only fires on a real SQLite
  /// DELETE), each as its own local write. Returns the deleted rows so the
  /// caller can clean up their photo files.
  Future<List<EntriesTableData>> softDeleteByPlant(String plantId,
      {required DateTime deletedAt}) async {
    final rows = await (select(entriesTable)
          ..where((t) => t.plantId.equals(plantId) & t.deletedAt.isNull()))
        .get();
    for (final row in rows) {
      await softDelete(row.id,
          deletedAt: deletedAt,
          rev: await attachedDatabase.syncMetaDao.nextRev());
    }
    return rows;
  }

  Future<List<EntriesTableData>> changesSince(int since,
          {required int limit}) =>
      (select(entriesTable)
            ..where((t) => t.localRev.isBiggerThanValue(since))
            ..orderBy([(t) => OrderingTerm.asc(t.localRev)])
            ..limit(limit))
          .get();

  Future<List<String>> getPhotoPathsForPlant(String plantId) async {
    final rows = await (select(entriesTable)
          ..where((t) =>
              t.plantId.equals(plantId) &
              t.photoPath.isNotNull() &
              t.deletedAt.isNull()))
        .get();
    return rows.map((r) => r.photoPath!).toList();
  }

  Future<String?> getLatestPhotoPath(String plantId) async {
    final row = await (select(entriesTable)
          ..where((t) =>
              t.plantId.equals(plantId) &
              t.photoPath.isNotNull() &
              t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(1))
        .getSingleOrNull();
    return row?.photoPath;
  }

  /// Path of each live plant's cover photo: the one picked in
  /// `plants.cover_photo_id` (an entry photo or an entry's own photo) while
  /// it still exists among the plant's live entries, else the latest photo.
  /// One query for the whole garden: a list of cards watching their plant
  /// each would rerun as many on every entry written.
  Stream<Map<String, String?>> watchCoverPhotoPaths() => customSelect(
        'SELECT p.id, COALESCE('
        '(SELECT ep.photo_path FROM entry_photos ep '
        'JOIN entries e ON e.id = ep.entry_id '
        'WHERE ep.id = p.cover_photo_id '
        "AND e.plant_id = p.id AND ep.photo_path <> '' "
        'AND ep.deleted_at IS NULL AND e.deleted_at IS NULL), '
        '(SELECT e.photo_path FROM entries e '
        'WHERE e.id = p.cover_photo_id '
        'AND e.plant_id = p.id AND e.photo_path IS NOT NULL '
        'AND e.deleted_at IS NULL), '
        '(SELECT e.photo_path FROM entries e '
        'WHERE e.plant_id = p.id AND e.photo_path IS NOT NULL '
        'AND e.deleted_at IS NULL ORDER BY e.date DESC LIMIT 1)'
        ') AS path FROM plants p WHERE p.deleted_at IS NULL',
        readsFrom: {
          entriesTable,
          entryPhotosTable,
          attachedDatabase.plantsTable,
        },
      ).watch().map((rows) => {
            for (final row in rows)
              row.read<String>('id'): row.read<String?>('path'),
          });

  /// [watchCoverPhotoPaths] for one plant.
  Stream<String?> watchCoverPhotoPath(String plantId) =>
      watchCoverPhotoPaths().map((covers) => covers[plantId]);

  /// Measured value of each plant's latest active entry of each of [types].
  Stream<List<({String plantId, EntryType type, double? value})>>
      watchLatestValues(List<EntryType> types) => customSelect(
            // SQLite takes the bare columns from the row holding the MAX.
            'SELECT plant_id, type, numeric_value, MAX(date) FROM entries '
            'WHERE deleted_at IS NULL '
            "AND type IN (${types.map((_) => '?').join(', ')}) "
            'GROUP BY plant_id, type',
            variables: [for (final t in types) Variable.withString(t.name)],
            readsFrom: {entriesTable},
          ).watch().map((rows) => [
                for (final row in rows)
                  (
                    plantId: row.read<String>('plant_id'),
                    type: EntryType.values.byName(row.read<String>('type')),
                    value: row.read<double?>('numeric_value'),
                  ),
              ]);

  /// Ids of the plants with entries (tombstones included) past [cursor].
  Future<Set<String>> plantsChangedSince(int cursor) async {
    final query = selectOnly(entriesTable, distinct: true)
      ..addColumns([entriesTable.plantId])
      ..where(entriesTable.localRev.isBiggerThanValue(cursor));
    return (await query.map((row) => row.read(entriesTable.plantId)!).get())
        .toSet();
  }
}
