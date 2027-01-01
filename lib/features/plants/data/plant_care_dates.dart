import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/enums.dart';
import '../../entries/domain/entry_details.dart';

/// Keeps a plant's derived care dates (`lastIrrigatedAt` and the pesticide
/// pair) in line with its entries when rows come from elsewhere (sync,
/// backup) in any order.
///
/// The plant row and the entries each tell part of the story: the row may
/// arrive before the entry it was derived from, or carry an older date than
/// an entry already here. So the newest of both stands, and a date only goes
/// back when the entry behind it is deleted.
///
/// A pulled row must keep its sender's stamp, or the next edit from that
/// sender would lose the last-write-wins comparison to a date nobody typed:
/// unless [stampWrites], corrections leave `updatedAt`, `localRev` and
/// `deviceId` alone.
class PlantCareDates {
  PlantCareDates(this._db, {this.stampWrites = false});

  final AppDatabase _db;

  /// Records corrections as local writes, to be pushed.
  final bool stampWrites;

  static const _types = {EntryType.irrigation, EntryType.pesticide};

  /// Call after writing a plant row that replaced [previous].
  Future<void> plantWritten(String plantId, PlantsTableData? previous) async {
    final row = await _db.plantsDao.getById(plantId);
    if (row == null || row.deletedAt != null) return;
    for (final type in _types) {
      final last = await _db.entriesDao.getLastEntryOfType(plantId, type);
      final current = _dateOf(row, type);
      if (current != null &&
          previous != null &&
          _dateOf(previous, type) != current &&
          (last == null || current.isAfter(last.date)) &&
          await _db.entriesDao.hasDeletedAt(plantId, type, current)) {
        // The sender didn't know yet that this entry had been deleted.
        final kept = _dateOf(previous, type);
        if (kept != null && (last == null || kept.isAfter(last.date))) {
          await _write(row, type, kept, previous.pesticideReapplicationDays);
        } else {
          await _writeFrom(row, type, last);
        }
        continue;
      }
      await _raise(row, type, last);
    }
  }

  /// Call after writing an entry of [plantId] that replaced [previous].
  Future<void> entryWritten(
      String plantId, EntryType type, EntriesTableData? previous) async {
    await _settle(plantId, type, previous);
    if (previous != null &&
        (previous.plantId != plantId || previous.type != type)) {
      await _settle(previous.plantId, previous.type, previous);
    }
  }

  Future<void> _settle(
      String plantId, EntryType type, EntriesTableData? previous) async {
    if (!_types.contains(type)) return;
    final row = await _db.plantsDao.getById(plantId);
    if (row == null) return;
    final last = await _db.entriesDao.getLastEntryOfType(plantId, type);
    final current = _dateOf(row, type);
    final derivedFromPrevious = previous != null &&
        previous.plantId == plantId &&
        previous.type == type &&
        previous.deletedAt == null &&
        current != null &&
        current.isAtSameMomentAs(previous.date);
    if (derivedFromPrevious) {
      await _writeFrom(row, type, last);
    } else {
      await _raise(row, type, last);
    }
  }

  /// Moves the date up to [last]'s, never back.
  Future<void> _raise(
      PlantsTableData row, EntryType type, EntriesTableData? last) async {
    if (last == null) return;
    final current = _dateOf(row, type);
    if (current != null && current.isAfter(last.date)) return;
    await _writeFrom(row, type, last);
  }

  Future<void> _writeFrom(
          PlantsTableData row, EntryType type, EntriesTableData? entry) =>
      _write(
          row,
          type,
          entry?.date,
          entry == null || type != EntryType.pesticide
              ? null
              : PesticideDetails.recurrenceDaysOf(entry.extraData));

  Future<void> _write(PlantsTableData row, EntryType type, DateTime? date,
      int? recurrenceDays) async {
    final PlantsTableCompanion change;
    if (type == EntryType.irrigation) {
      if (row.lastIrrigatedAt == date) return;
      change = PlantsTableCompanion(lastIrrigatedAt: Value(date));
    } else {
      if (row.lastPesticideAppliedAt == date &&
          row.pesticideReapplicationDays == recurrenceDays) {
        return;
      }
      change = PlantsTableCompanion(
        lastPesticideAppliedAt: Value(date),
        pesticideReapplicationDays: Value(recurrenceDays),
      );
    }
    await _db.plantsDao.patch(
        row.id,
        stampWrites
            ? change.copyWith(
                updatedAt: Value(DateTime.now()),
                localRev: Value(await _db.syncMetaDao.nextRev()),
                deviceId: Value(_db.deviceId),
              )
            : change);
  }

  static DateTime? _dateOf(PlantsTableData row, EntryType type) =>
      type == EntryType.irrigation
          ? row.lastIrrigatedAt
          : row.lastPesticideAppliedAt;
}
