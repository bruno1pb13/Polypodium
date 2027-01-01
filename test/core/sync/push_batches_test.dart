import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:polypodium_core/polypodium_core.dart';

import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/notifications/notification_service.dart';
import 'package:polypodium/core/storage/photo_storage.dart';
import 'package:polypodium/core/sync/drift_sync_cursor_store.dart';
import 'package:polypodium/core/sync/drift_sync_storage_adapter.dart';
import 'package:polypodium/core/sync/photo_sync_client.dart';
import 'package:polypodium/core/sync/sync_http_client.dart';
import 'package:polypodium/core/sync/sync_orchestrator.dart';
import 'package:polypodium/features/locations/data/locations_repository.dart';
import 'package:polypodium/features/plants/data/plants_repository.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/reminders/domain/reminder_model.dart';

class _NoopNotifications implements INotificationService {
  @override
  Future<void> rescheduleAll(List<PlantWithSpecies> plants,
      {List<PlantReminder> reminders = const []}) async {}
}

void main() {
  late AppDatabase db;
  late SyncOrchestrator orchestrator;
  late List<SyncChange> pushed;
  late List<int> batchSizes;

  final t0 = DateTime(2026, 1, 1);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory(), deviceId: 'this');
    orchestrator = SyncOrchestrator(
      storage: DriftSyncStorageAdapter(db),
      cursors: DriftSyncCursorStore(db),
      httpClient: const SyncHttpClient(),
      photos: PhotoSyncClient(PhotoStorage()),
    );
    pushed = [];
    batchSizes = [];
  });

  tearDown(() => db.close());

  Future<void> sync() => http.runWithClient(
        () => orchestrator.sync(
            serverUrl: 'https://example.test', token: 't', deviceId: 'this'),
        () => MockClient((request) async {
          if (request.url.path.endsWith('/sync/receive')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            final changes = [
              for (final c in body['changes'] as List<dynamic>)
                SyncChange.fromJson(c as Map<String, dynamic>),
            ];
            pushed.addAll(changes);
            batchSizes.add(changes.length);
            return http.Response(jsonEncode({'appliedCount': 0}), 200);
          }
          return http.Response(
              jsonEncode({'changes': <Object>[], 'nextCursor': 0}), 200);
        }),
      );

  Future<void> addPlant(String id, {String? locationId}) =>
      db.plantsDao.upsert(PlantsTableCompanion.insert(
        id: id,
        speciesId: 's1',
        nickname: id,
        soilType: 'loamy',
        acquisitionDate: t0,
        locationId: Value(locationId),
        createdAt: t0,
        updatedAt: t0,
      ));

  Future<void> addEntry(String id, {int rev = 0, DateTime? deletedAt}) =>
      db.entriesDao.upsert(EntriesTableCompanion.insert(
        id: id,
        plantId: 'p1',
        date: t0,
        type: EntryType.observation,
        createdAt: t0,
        updatedAt: deletedAt ?? t0,
        deletedAt: Value(deletedAt),
        localRev: Value(rev),
      ));

  test('deleting a plant with a long diary pushes every tombstone', () async {
    await addPlant('p1');
    for (var i = 0; i < 250; i++) {
      await addEntry('e$i');
    }
    final before = DateTime(2026, 2, 1);
    await addEntry('gone', deletedAt: before);

    await PlantsRepository(db, _NoopNotifications()).delete('p1');
    await sync();

    final entries = pushed.where((c) => c.entityType == 'entry');
    expect(entries, hasLength(250));
    expect(entries.every((c) => c.deletedAt != null), isTrue);
    expect(batchSizes.every((n) => n <= 100), isTrue);
    // An entry deleted earlier isn't deleted again.
    final old = await db.entriesDao.getById('gone');
    expect(old!.deletedAt, before);
    expect(old.localRev, 0);
  });

  test('deleting a location pushes every plant that was in it', () async {
    final locations = LocationsRepository(db);
    await db.locationsDao.upsert(LocationsTableCompanion.insert(
        id: 'l1', name: 'Varanda', createdAt: t0, updatedAt: t0));
    for (var i = 0; i < 150; i++) {
      await addPlant('p$i', locationId: 'l1');
    }

    await locations.delete('l1');
    await sync();

    expect(pushed.where((c) => c.entityType == 'plant'), hasLength(150));
  });

  test('rows an older release stamped with a single rev are all pushed',
      () async {
    await addPlant('p1');
    for (var i = 0; i < 30; i++) {
      await addEntry('a$i', rev: i + 1);
    }
    for (var i = 0; i < 230; i++) {
      await addEntry('b$i', rev: 40);
    }
    await addEntry('c', rev: 41);

    await sync();

    expect(pushed.map((c) => c.entityId).toSet(), hasLength(261));
    expect(pushed, hasLength(261));
    expect(batchSizes.every((n) => n <= 100), isTrue);
  });
}
