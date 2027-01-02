import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/enums.dart';
import '../../../core/storage/photo_storage.dart';
import '../domain/entry_model.dart';
import 'entries_dao.dart';

/// The type-specific columns of an entry.
typedef EntryData = ({double? numericValue, String? extraData});

class EntriesRepository {
  EntriesRepository(AppDatabase db, this._photoStorage)
      : _db = db,
        _dao = db.entriesDao;

  final AppDatabase _db;
  final EntriesDao _dao;
  final PhotoStorage _photoStorage;

  Future<EntryModel?> getById(String id) async {
    final row = await _dao.getById(id);
    if (row == null) return null;
    return _fromRow(row, await _db.entryPhotosDao.getByEntries([id]));
  }

  Future<List<EntryModel>> getByPlant(String plantId) async {
    final rows = await _dao.getByPlantWithPhotos(plantId);
    return [for (final (row, photos) in rows) _fromRow(row, photos)];
  }

  Stream<List<EntryModel>> watchByPlant(String plantId) => _dao
      .watchByPlantWithPhotos(plantId)
      .map((rows) => [for (final (row, photos) in rows) _fromRow(row, photos)]);

  /// Entries of every plant dated on or after [since], newest first,
  /// without their extra photos.
  Stream<List<EntryModel>> watchSince(DateTime since) => _dao
      .watchSince(since)
      .map((rows) => [for (final row in rows) _fromRow(row, const [])]);

  /// Plant and date of every entry dated on or after [since].
  Stream<List<EntryDate>> watchDatesSince(DateTime since) =>
      _dao.watchDatesSince(since).map((rows) => [
            for (final (plantId, date) in rows) (plantId: plantId, date: date),
          ]);

  /// Entries of every plant of one of [types], newest first, without their
  /// extra photos.
  Stream<List<EntryModel>> watchOfTypes(Iterable<EntryType> types) => _dao
      .watchOfTypes(types)
      .map((rows) => [for (final row in rows) _fromRow(row, const [])]);

  /// Measured value of each plant's latest entry of each of [types].
  Stream<List<({String plantId, EntryType type, double? value})>>
      watchLatestValues(List<EntryType> types) =>
          _dao.watchLatestValues(types);

  /// Saves [entry] with its extra photos, each its own synced row written
  /// after the entry so a peer applies them in that order.
  Future<void> create(EntryModel entry) async {
    assert(entry.extraPhotos.isEmpty || entry.photoPath != null);
    await _db.transaction(() async {
      final now = DateTime.now();
      final rev = await _db.syncMetaDao.nextRev();
      await _dao.insert(_toCompanion(entry, updatedAt: now, rev: rev));
      for (final (i, photo) in entry.extraPhotos.indexed) {
        final photoRev = await _db.syncMetaDao.nextRev();
        await _db.entryPhotosDao.upsert(EntryPhotosTableCompanion.insert(
          id: photo.id,
          entryId: entry.id,
          photoPath: photo.path,
          position: Value(i + 1),
          createdAt: entry.createdAt,
          updatedAt: now,
          localRev: Value(photoRev),
          deviceId: Value(_db.deviceId),
        ));
      }
    });
  }

  /// Saves the edited [note] and photos of the existing entry [entryId].
  /// [photoPaths] is the entry's whole photo list, in order: kept photos by
  /// their current path, new ones by their saved copy. The first is the
  /// entry's own photo; dropped photos are deleted, rows and files. [date]
  /// and [data] replace the entry's when given. Returns false, changing
  /// nothing, when the entry is gone.
  Future<bool> edit(String entryId,
      {required String? note,
      required List<String> photoPaths,
      DateTime? date,
      EntryData? data}) async {
    final removed = <String>[];
    final edited = await _db.transaction(() async {
      final row = await _dao.getById(entryId);
      if (row == null || row.deletedAt != null) return false;
      final now = DateTime.now();
      final own = photoPaths.firstOrNull;
      final edited = row.copyWith(
        note: Value(note),
        photoPath: Value(own),
        date: date ?? row.date,
        numericValue:
            Value(data == null ? row.numericValue : data.numericValue),
        extraData: Value(data == null ? row.extraData : data.extraData),
      );
      if (edited != row) {
        final rev = await _db.syncMetaDao.nextRev();
        await _dao.upsert(edited.toCompanion(false).copyWith(
              updatedAt: Value(now),
              localRev: Value(rev),
              deviceId: Value(_db.deviceId),
            ));
      }

      // Each change to a photo row is its own synced write, like on create.
      final extra = photoPaths.skip(1).toList();
      // Photos [_fromRow] leaves out couldn't be dropped by the user: one
      // whose file hasn't come down yet, or all of them while the entry's own
      // hasn't.
      final rows = [
        if (row.photoPath != null)
          for (final r in await _db.entryPhotosDao.getByEntries([entryId]))
            if (r.photoPath.isNotEmpty) r,
      ];
      final byPath = {for (final r in rows) r.photoPath: r};
      Future<void> write(EntryPhotosTableCompanion companion) async {
        final rev = await _db.syncMetaDao.nextRev();
        await _db.entryPhotosDao.upsert(companion.copyWith(
          updatedAt: Value(now),
          localRev: Value(rev),
          deviceId: Value(_db.deviceId),
        ));
      }

      for (final r in rows) {
        if (!extra.contains(r.photoPath)) {
          await write(r.toCompanion(false).copyWith(deletedAt: Value(now)));
        }
      }
      for (final (i, path) in extra.indexed) {
        final existing = byPath[path];
        if (existing == null) {
          await write(EntryPhotosTableCompanion.insert(
            id: const Uuid().v4(),
            entryId: entryId,
            photoPath: path,
            position: Value(i + 1),
            createdAt: now,
            updatedAt: now,
          ));
        } else if (existing.position != i + 1) {
          await write(
              existing.toCompanion(false).copyWith(position: Value(i + 1)));
        }
      }

      removed.addAll([
        if (row.photoPath != null) row.photoPath!,
        for (final r in rows) r.photoPath,
      ].where((path) => !photoPaths.contains(path)));
      return true;
    });
    for (final path in removed) {
      await _photoStorage.deletePhoto(path);
    }
    return edited;
  }

  Future<void> delete(String id) async {
    final entry = await getById(id);
    // Guard against programming errors -- the UI never offers deletion for
    // history entries, so this is not a user-facing message.
    if (entry?.type == EntryType.history) {
      throw StateError('History entries cannot be deleted.');
    }
    await _db.transaction(() async {
      final now = DateTime.now();
      final rev = await _db.syncMetaDao.nextRev();
      await _dao.softDelete(id, deletedAt: now, rev: rev);
      await _db.entryPhotosDao.softDeleteByEntry(id, deletedAt: now);
    });
    for (final photo in entry?.photos ?? const <EntryPhoto>[]) {
      await _photoStorage.deletePhoto(photo.path);
    }
  }

  // ---------------------------------------------------------------------------

  static EntryModel _fromRow(
          EntriesTableData row, List<EntryPhotosTableData> photos) =>
      EntryModel(
        id: row.id,
        plantId: row.plantId,
        date: row.date,
        photoPath: row.photoPath,
        note: row.note,
        type: row.type,
        numericValue: row.numericValue,
        extraData: row.extraData,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
        deletedAt: row.deletedAt,
        localRev: row.localRev,
        // Rows of an entry without its own photo can't be shown in order.
        extraPhotos: row.photoPath == null
            ? const []
            : [
                for (final p in photos)
                  if (p.photoPath.isNotEmpty)
                    EntryPhoto(id: p.id, path: p.photoPath),
              ],
      );

  EntriesTableCompanion _toCompanion(EntryModel m,
          {required DateTime updatedAt, required int rev}) =>
      EntriesTableCompanion.insert(
        id: m.id,
        plantId: m.plantId,
        date: m.date,
        photoPath: Value(m.photoPath),
        note: Value(m.note),
        type: m.type,
        numericValue: Value(m.numericValue),
        extraData: Value(m.extraData),
        createdAt: m.createdAt,
        updatedAt: updatedAt,
        localRev: Value(rev),
        deviceId: Value(_db.deviceId),
      );
}
