import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium_core/polypodium_core.dart';

import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/sync/drift_sync_storage_adapter.dart';

final _t0 = DateTime(2026, 1, 1);
final _older = DateTime(2026, 2, 1, 8);
final _newer = DateTime(2026, 2, 5, 8);

SyncChange _plant(DateTime updatedAt,
        {String nickname = 'Samambaia',
        DateTime? lastIrrigatedAt,
        DateTime? lastPesticideAppliedAt,
        int? reapplicationDays}) =>
    SyncChange(
      entityType: 'plant',
      entityId: 'p1',
      payload: {
        'id': 'p1',
        'speciesId': 's1',
        'nickname': nickname,
        'soilId': 'loamy',
        'acquisitionDate': _t0.toIso8601String(),
        'lastIrrigatedAt': lastIrrigatedAt?.toIso8601String(),
        'lastPesticideAppliedAt': lastPesticideAppliedAt?.toIso8601String(),
        'pesticideReapplicationDays': reapplicationDays,
        'createdAt': _t0.toIso8601String(),
      },
      updatedAt: updatedAt,
      deviceId: 'other',
      rev: 1,
    );

SyncChange _entry(String id, DateTime date,
        {String type = 'irrigation',
        String? extraData,
        DateTime? updatedAt,
        DateTime? deletedAt}) =>
    SyncChange(
      entityType: 'entry',
      entityId: id,
      payload: {
        'id': id,
        'plantId': 'p1',
        'date': date.toIso8601String(),
        'type': type,
        'extraData': extraData,
        'createdAt': date.toIso8601String(),
      },
      updatedAt: deletedAt ?? updatedAt ?? date,
      deletedAt: deletedAt,
      deviceId: 'other',
      rev: 1,
    );

void main() {
  late AppDatabase db;
  late DriftSyncStorageAdapter adapter;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory(), deviceId: 'this');
    adapter = DriftSyncStorageAdapter(db);
  });

  tearDown(() => db.close());

  Future<PlantsTableData> plant() async => (await db.plantsDao.getById('p1'))!;
  Future<void> apply(List<SyncChange> changes) async {
    for (final change in changes) {
      await adapter.applyRemoteChange(change);
    }
  }

  test('a rename made right after a watering survives the same pull',
      () async {
    await apply([_plant(_t0)]);

    await apply([
      _entry('e1', _newer),
      _plant(_newer.add(const Duration(minutes: 1)),
          nickname: 'Renamed', lastIrrigatedAt: _newer),
    ]);

    expect((await plant()).nickname, 'Renamed');
    expect((await plant()).lastIrrigatedAt, _newer);
  });

  test('a pulled entry moves the date without stamping the plant', () async {
    await apply([_plant(_t0)]);
    await apply([_entry('e1', _newer)]);

    final row = await plant();
    expect(row.lastIrrigatedAt, _newer);
    expect(row.updatedAt, _t0);
    expect(row.deviceId, 'other');
    // Nothing to push: the watering device sends the plant itself.
    expect(row.localRev, 0);
  });

  test('a local edit waiting to be pushed stays pending', () async {
    await apply([_plant(_t0)]);
    await db.plantsDao.patch(
        'p1',
        const PlantsTableCompanion(
            localRev: Value(7), deviceId: Value('this')));
    await apply([_entry('e1', _newer)]);

    final row = await plant();
    expect(row.lastIrrigatedAt, _newer);
    expect(row.localRev, 7);
    expect(row.deviceId, 'this');
  });

  test('the newest date stands whichever row comes first', () async {
    await apply([
      _plant(_t0, lastIrrigatedAt: _newer),
      _entry('e1', _older),
    ]);
    expect((await plant()).lastIrrigatedAt, _newer);

    await apply([_entry('e2', _newer)]);
    expect((await plant()).lastIrrigatedAt, _newer);
  });

  test('a plant row from a device that missed the watering keeps the date',
      () async {
    await apply([
      _entry('e1', _older),
      _entry('e2', _newer),
      _plant(_newer.add(const Duration(days: 1)),
          nickname: 'Renamed', lastIrrigatedAt: _older),
    ]);

    expect((await plant()).nickname, 'Renamed');
    expect((await plant()).lastIrrigatedAt, _newer);
  });

  group('a deleted watering', () {
    final deletedAt = DateTime(2026, 2, 6);

    setUp(() => apply([
          _entry('e1', _older),
          _entry('e2', _newer),
          _plant(_t0, lastIrrigatedAt: _newer),
        ]));

    test('takes the date back to the one before', () async {
      await apply([_entry('e2', _newer, deletedAt: deletedAt)]);
      expect((await plant()).lastIrrigatedAt, _older);
    });

    test('takes the date back with the plant row arriving first', () async {
      await apply([
        _plant(deletedAt, lastIrrigatedAt: _older),
        _entry('e2', _newer, deletedAt: deletedAt),
      ]);
      expect((await plant()).lastIrrigatedAt, _older);
    });

    test('does not come back with a plant row that still counts it',
        () async {
      await apply([
        _entry('e2', _newer, deletedAt: deletedAt),
        _plant(deletedAt.add(const Duration(days: 1)),
            nickname: 'Renamed', lastIrrigatedAt: _newer),
      ]);
      expect((await plant()).nickname, 'Renamed');
      expect((await plant()).lastIrrigatedAt, _older);
    });

    test('that was not the latest changes nothing', () async {
      await apply([_entry('e1', _older, deletedAt: deletedAt)]);
      expect((await plant()).lastIrrigatedAt, _newer);
    });

    test('clears the date when it was the only one', () async {
      await apply([
        _entry('e1', _older, deletedAt: deletedAt),
        _entry('e2', _newer, deletedAt: deletedAt),
      ]);
      expect((await plant()).lastIrrigatedAt, isNull);
    });
  });

  test('a tombstone never seen alive leaves the plant row date', () async {
    await apply([
      _plant(_t0, lastIrrigatedAt: _newer),
      _entry('e1', _newer, deletedAt: DateTime(2026, 2, 6)),
    ]);
    expect((await plant()).lastIrrigatedAt, _newer);
  });

  test('pesticide applications follow the same rules', () async {
    await apply([
      _plant(_t0),
      _entry('e1', _older, type: 'pesticide', extraData: '{"recurrenceDays":7}'),
      _entry('e2', _newer,
          type: 'pesticide', extraData: '{"recurrenceDays":14}'),
    ]);
    var row = await plant();
    expect(row.lastPesticideAppliedAt, _newer);
    expect(row.pesticideReapplicationDays, 14);
    expect(row.updatedAt, _t0);

    await apply([
      _entry('e2', _newer, type: 'pesticide', deletedAt: DateTime(2026, 2, 6)),
    ]);
    row = await plant();
    expect(row.lastPesticideAppliedAt, _older);
    expect(row.pesticideReapplicationDays, 7);
  });

  test('the type of a pulled entry other than care dates is ignored',
      () async {
    await apply([
      _plant(_t0),
      _entry('e1', _newer, type: EntryType.observation.name),
    ]);
    expect((await plant()).lastIrrigatedAt, isNull);
  });
}
