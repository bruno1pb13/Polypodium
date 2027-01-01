import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'i_photo_record_store.dart';

class DriftPhotoRecordStore implements IPhotoRecordStore {
  DriftPhotoRecordStore(this._db);

  final AppDatabase _db;

  @override
  Future<PhotoRecord?> get(String entityId) async {
    final row = await (_db.select(_db.photoRecordsTable)
          ..where((t) => t.entityId.equals(entityId)))
        .getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<void> save(PhotoRecord record) =>
      _db.into(_db.photoRecordsTable).insertOnConflictUpdate(
            PhotoRecordsTableCompanion.insert(
              entityId: record.entityId,
              entityType: record.entityType,
              status: record.status.name,
              photoKey: Value(record.photoKey),
              photoPath: Value(record.photoPath),
              checkedAt: DateTime.now(),
            ),
          );

  @override
  Future<void> forget(String entityId) =>
      (_db.delete(_db.photoRecordsTable)
            ..where((t) => t.entityId.equals(entityId)))
          .go();

  @override
  Future<List<PhotoRecord>> due(PhotoRecordStatus status,
      {required DateTime before, required int limit}) async {
    final rows = await (_db.select(_db.photoRecordsTable)
          ..where((t) =>
              t.status.equals(status.name) &
              t.checkedAt.isSmallerThanValue(before))
          ..orderBy([(t) => OrderingTerm.asc(t.checkedAt)])
          ..limit(limit))
        .get();
    final due = <PhotoRecord>[];
    for (final record in rows.map(_fromRow)) {
      if (await _isCurrent(record)) {
        due.add(record);
      } else {
        await forget(record.entityId);
      }
    }
    return due;
  }

  Future<bool> _isCurrent(PhotoRecord record) async {
    final String? path;
    final DateTime? deletedAt;
    if (record.entityType == 'entry') {
      final row = await _db.entriesDao.getById(record.entityId);
      if (row == null) return false;
      (path, deletedAt) = (row.photoPath, row.deletedAt);
    } else {
      final row = await _db.entryPhotosDao.getById(record.entityId);
      if (row == null) return false;
      (path, deletedAt) = (row.photoPath, row.deletedAt);
    }
    return deletedAt == null && (path ?? '') == (record.photoPath ?? '');
  }

  @override
  Future<void> attach(PhotoRecord record, String photoPath) =>
      _db.transaction(() async {
        if (!await _isCurrent(record)) return;
        await _write(record,
            entry: EntriesTableCompanion(photoPath: Value(photoPath)),
            photo: EntryPhotosTableCompanion(photoPath: Value(photoPath)));
        await save(record.copyWith(
            status: PhotoRecordStatus.stored, photoPath: photoPath));
      });

  @override
  Future<void> requeue(PhotoRecord record) => _db.transaction(() async {
        final last = record.entityType == 'entry'
            ? (await _db.entriesDao.getById(record.entityId))?.updatedAt
            : (await _db.entryPhotosDao.getById(record.entityId))?.updatedAt;
        if (last == null) return;
        // Stored to the second: without the extra one, the server would take
        // the row for the version it already has.
        final next = last.add(const Duration(seconds: 1));
        final now = DateTime.now();
        final updatedAt = Value(now.isAfter(next) ? now : next);
        final rev = Value(await _db.syncMetaDao.nextRev());
        await _write(record,
            entry: EntriesTableCompanion(
              updatedAt: updatedAt,
              localRev: rev,
              deviceId: Value(_db.deviceId),
            ),
            photo: EntryPhotosTableCompanion(
              updatedAt: updatedAt,
              localRev: rev,
              deviceId: Value(_db.deviceId),
            ));
      });

  Future<void> _write(PhotoRecord record,
          {required EntriesTableCompanion entry,
          required EntryPhotosTableCompanion photo}) =>
      record.entityType == 'entry'
          ? (_db.update(_db.entriesTable)
                ..where((t) => t.id.equals(record.entityId)))
              .write(entry)
          : (_db.update(_db.entryPhotosTable)
                ..where((t) => t.id.equals(record.entityId)))
              .write(photo);

  static PhotoRecord _fromRow(PhotoRecordRow row) => PhotoRecord(
        entityType: row.entityType,
        entityId: row.entityId,
        status: PhotoRecordStatus.values.byName(row.status),
        photoKey: row.photoKey,
        photoPath: row.photoPath,
      );
}
