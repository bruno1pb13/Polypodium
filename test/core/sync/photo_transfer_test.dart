import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:polypodium_core/polypodium_core.dart';

import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/storage/photo_storage.dart';
import 'package:polypodium/core/sync/drift_sync_cursor_store.dart';
import 'package:polypodium/core/sync/drift_sync_storage_adapter.dart';
import 'package:polypodium/core/sync/photo_sync_client.dart';
import 'package:polypodium/core/sync/sync_http_client.dart';
import 'package:polypodium/core/sync/sync_orchestrator.dart';
import 'package:polypodium/features/entries/data/entries_repository.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';

/// Keeps photos in a real folder, without path_provider.
class _DirPhotoStorage implements PhotoStorage {
  _DirPhotoStorage(this.dir);

  final Directory dir;
  var _next = 0;

  @override
  String get baseDirName => 'photos';

  @override
  Future<void> deletePhoto(String path) async {
    final file = File(path);
    if (file.existsSync()) await file.delete();
  }

  @override
  Future<String> savePhoto(File sourceFile) async =>
      savePhotoBytes(await sourceFile.readAsBytes(), sourceFile.path);

  @override
  Future<String> savePhotoBytes(List<int> bytes, String fileName) async {
    final file = File(p.join(dir.path, 'saved${_next++}${p.extension(fileName)}'));
    await file.writeAsBytes(bytes);
    return file.path;
  }

  @override
  Future<String> restorePhoto(List<int> bytes, String fileName) async => '';
}

/// Polypodium_server's rows (LWW, a new rev per accepted change, every change
/// echoed to its sender) and photo files.
class _Server {
  final rows = <String, SyncChange>{};
  final photos = <String, List<int>>{};
  final requests = <String>[];
  final photoStatus = <String, int>{};
  var _rev = 0;
  var concurrent = 0;
  var maxConcurrent = 0;
  Completer<void>? hold;

  void receive(SyncChange c) {
    final current = rows[c.entityId];
    if (!incomingWins(
        incomingUpdatedAt: c.updatedAt,
        incomingDeviceId: c.deviceId,
        currentUpdatedAt: current?.updatedAt,
        currentDeviceId: current?.deviceId)) {
      return;
    }
    rows[c.entityId] = SyncChange(
      entityType: c.entityType,
      entityId: c.entityId,
      payload: c.payload,
      updatedAt: c.updatedAt,
      deletedAt: c.deletedAt,
      deviceId: c.deviceId,
      rev: ++_rev,
    );
  }

  List<String> photoRequests(String method) => [
        for (final r in requests)
          if (r.startsWith('$method ')) r.split(' ').last,
      ];

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (path == '/api/v1/sync/changes') {
      final since = int.parse(request.url.queryParameters['since']!);
      final page = rows.values.where((c) => c.rev > since).toList()
        ..sort((a, b) => a.rev.compareTo(b.rev));
      return http.Response(
          jsonEncode({
            'changes': page.map((c) => c.toJson()).toList(),
            'nextCursor': page.isEmpty ? since : page.last.rev,
            'hasMore': false,
            'remaining': page.length,
          }),
          200);
    }
    if (path == '/api/v1/sync/receive') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      for (final c in body['changes'] as List<dynamic>) {
        receive(SyncChange.fromJson(c as Map<String, dynamic>));
      }
      return http.Response(jsonEncode({'appliedCount': 0}), 200);
    }
    if (path == '/api/v1/sync/ack') return http.Response('{}', 200);

    final key = path.split('/').last;
    requests.add('${request.method} $key');
    concurrent++;
    if (concurrent > maxConcurrent) maxConcurrent = concurrent;
    await (hold?.future ?? Future<void>.delayed(Duration.zero));
    concurrent--;
    final status = photoStatus[key];
    if (status != null && request.method != 'HEAD') {
      return http.Response('', status);
    }
    switch (request.method) {
      case 'PUT':
        photos[key] = request.bodyBytes;
        return http.Response('{}', 200);
      default:
        final bytes = photos[key];
        return bytes == null
            ? http.Response('', 404)
            : http.Response.bytes(request.method == 'HEAD' ? [] : bytes, 200);
    }
  }
}

class _Device {
  _Device(this.id, Directory root, this.server)
      : dir = Directory(p.join(root.path, id))..createSync(),
        db = AppDatabase.forTesting(NativeDatabase.memory(), deviceId: id) {
    storage = _DirPhotoStorage(dir);
    entries = EntriesRepository(db, storage);
    orchestrator = SyncOrchestrator(
      storage: DriftSyncStorageAdapter(db),
      cursors: DriftSyncCursorStore(db),
      httpClient: const SyncHttpClient(),
      photos: PhotoSyncClient(storage),
    );
  }

  final String id;
  final Directory dir;
  final AppDatabase db;
  final _Server server;
  late final _DirPhotoStorage storage;
  late final EntriesRepository entries;
  late final SyncOrchestrator orchestrator;

  Future<String> photo(String name, String content) async {
    final file = File(p.join(dir.path, name));
    await file.writeAsString(content);
    return file.path;
  }

  Future<void> add(String id, {List<String> photos = const []}) =>
      entries.create(EntryModel(
        id: id,
        plantId: 'p1',
        date: DateTime(2026, 2, 1),
        type: EntryType.observation,
        photoPath: photos.firstOrNull,
        extraPhotos: [
          for (final (i, path) in photos.skip(1).indexed)
            EntryPhoto(id: '$id-ph${i + 2}', path: path),
        ],
        createdAt: DateTime(2026, 2, 1),
      ));

  Future<String?> photoOf(String id) async {
    final path = (await db.entriesDao.getById(id))?.photoPath;
    return path == null ? null : File(path).readAsString();
  }

  /// As if the last attempt at every failed photo was two days ago.
  Future<void> waitTwoDays() => db.update(db.photoRecordsTable).write(
      PhotoRecordsTableCompanion(
          checkedAt: Value(DateTime.now().subtract(const Duration(days: 2)))));

  Future<SyncResult> sync() => http.runWithClient(
        () => orchestrator.sync(
            serverUrl: 'https://example.test', token: 't', deviceId: id),
        () => MockClient(server.handle),
      );
}

SyncChange _remoteEntry(String id, int second,
        {String? photoKey, String? note}) =>
    SyncChange(
      entityType: 'entry',
      entityId: id,
      payload: {
        'id': id,
        'plantId': 'p1',
        'type': 'observation',
        'note': note,
        'date': '2026-01-01T00:00:00.000',
        'createdAt': '2026-01-01T00:00:00.000',
        if (photoKey != null) 'photoKey': photoKey,
      },
      updatedAt: DateTime.utc(2026, 1, 1, 0, 0, second),
      deviceId: 'zz-other',
      rev: 0,
    );

void main() {
  late Directory root;
  late _Server server;
  late _Device a;
  late _Device b;

  setUp(() async {
    root = await Directory.systemTemp.createTemp();
    server = _Server();
    a = _Device('a', root, server);
    b = _Device('b', root, server);
  });

  tearDown(() async {
    await a.db.close();
    await b.db.close();
    await root.delete(recursive: true);
  });

  Future<void> edit(_Device device, String id, String note) async {
    // Rows are stamped to the second.
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    final entry = (await device.entries.getById(id))!;
    await device.entries.edit(id,
        note: note, photoPaths: [for (final ph in entry.photos) ph.path]);
  }

  group('pushing', () {
    test('a photo whose file is gone does not hold back the rest', () async {
      await a.add('e1', photos: ['/gone/1.jpg', '/gone/2.jpg']);
      await a.add('e2', photos: [await a.photo('2.jpg', 'two')]);

      await a.sync();

      expect(server.rows.keys, {'e1', 'e2'});
      final payload = server.rows['e1']!.payload;
      expect(payload['photoUnavailable'], isTrue);
      expect(payload.containsKey('photoPath'), isFalse);
      expect(payload.containsKey('photoKey'), isFalse);
      expect(server.photos.keys, ['e2.jpg']);
      // The path stays, should the file ever come back.
      expect((await a.entries.getById('e1'))!.photos.map((p) => p.path),
          ['/gone/1.jpg', '/gone/2.jpg']);
    });

    test('a photo the server refuses goes out once it accepts it', () async {
      server.photoStatus['e1.jpg'] = 413;
      server.photoStatus['e1-ph2.jpg'] = 413;
      await a.add('e1', photos: [
        await a.photo('1.jpg', 'one'),
        await a.photo('2.jpg', 'two'),
      ]);
      await a.sync();
      expect(server.rows.keys, {'e1'});

      server.photoStatus.clear();
      await a.sync();
      expect(server.photoRequests('PUT'), hasLength(2),
          reason: 'not tried again right away');

      await a.waitTwoDays();
      await a.sync();
      await b.sync();

      expect(await b.photoOf('e1'), 'one');
      expect((await b.entries.getById('e1'))!.photos, hasLength(2));
    });

    test('a refused new photo leaves the other devices with the earlier one',
        () async {
      await a.add('e1', photos: [await a.photo('1.png', 'small')]);
      await a.sync();
      await b.sync();

      server.photoStatus['e1.jpg'] = 413;
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      final big = await a.photo('big.jpg', 'big');
      await a.entries.edit('e1', note: 'new photo', photoPaths: [big]);
      await a.sync();
      await b.sync();

      expect(server.rows['e1']!.payload['photoKey'], 'e1.png');
      expect((await b.entries.getById('e1'))!.note, 'new photo');
      expect(await b.photoOf('e1'), 'small');
      expect((await a.entries.getById('e1'))!.photoPath, big);
    });

    test('a server error stops there and resumes on the next sync', () async {
      server.photoStatus['e2.jpg'] = 503;
      await a.add('e1');
      await a.add('e2', photos: [await a.photo('2.jpg', 'two')]);
      await a.add('e3');

      await a.sync();
      expect(server.rows.keys, {'e1'});

      server.photoStatus.clear();
      await a.sync();
      expect(server.rows.keys, {'e1', 'e2', 'e3'});
      expect(server.rows['e2']!.payload['photoKey'], 'e2.jpg');
    });

    test('editing the note does not send the photo again', () async {
      await a.add('e1', photos: [await a.photo('1.jpg', 'one')]);
      await a.sync();
      await edit(a, 'e1', 'changed');
      await a.sync();

      expect(server.photoRequests('PUT'), ['e1.jpg']);
      expect(server.rows['e1']!.payload['note'], 'changed');
      expect(server.rows['e1']!.payload['photoKey'], 'e1.jpg');
    });

    test('a changed photo is sent even under the same key', () async {
      await a.add('e1', photos: [await a.photo('1.jpg', 'one')]);
      await a.sync();
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await a.entries.edit('e1',
          note: null, photoPaths: [await a.photo('1b.jpg', 'another')]);
      await a.sync();

      expect(utf8.decode(server.photos['e1.jpg']!), 'another');
    });
  });

  group('pulling', () {
    test('a photo missing on the server does not hold back the rest',
        () async {
      server.receive(_remoteEntry('e1', 1, photoKey: 'e1.jpg'));
      server.receive(_remoteEntry('e2', 2, photoKey: 'e2.jpg'));
      server.photos['e2.jpg'] = utf8.encode('two');

      await a.sync();

      expect((await a.entries.getById('e1'))!.photoPath, isNull);
      expect(await a.photoOf('e2'), 'two');

      // An edit made meanwhile keeps the photo for everyone else.
      await edit(a, 'e1', 'seen');
      await a.sync();
      expect(server.rows['e1']!.payload['note'], 'seen');
      expect(server.rows['e1']!.payload['photoKey'], 'e1.jpg');

      // Back on the server: fetched a day later, with nothing to push.
      final rev = (await a.db.entriesDao.getById('e1'))!.localRev;
      server.photos['e1.jpg'] = utf8.encode('one');
      await a.waitTwoDays();
      await a.sync();
      expect(await a.photoOf('e1'), 'one');
      expect((await a.db.entriesDao.getById('e1'))!.localRev, rev);
    });

    test('a missing extra photo is not listed nor lost in an edit', () async {
      server.photos['e1.jpg'] = utf8.encode('one');
      server.receive(_remoteEntry('e1', 1, photoKey: 'e1.jpg'));
      server.receive(SyncChange(
        entityType: 'entry_photo',
        entityId: 'ph2',
        payload: {
          'id': 'ph2',
          'entryId': 'e1',
          'position': 1,
          'createdAt': '2026-01-01T00:00:00.000',
          'photoKey': 'ph2.jpg',
        },
        updatedAt: DateTime.utc(2026, 1, 1),
        deviceId: 'zz-other',
        rev: 0,
      ));

      await a.sync();
      expect((await a.entries.getById('e1'))!.photos, hasLength(1));
      await edit(a, 'e1', 'changed');
      await a.sync();

      expect((await a.db.entryPhotosDao.getById('ph2'))!.deletedAt, isNull);
      expect(server.rows['ph2']!.deletedAt, isNull);
    });

    test('a photo the sender could not send keeps the one here', () async {
      await a.add('e1', photos: [await a.photo('1.jpg', 'one')]);
      await a.sync();
      final change = _remoteEntry('e1', 0, note: 'theirs');
      server.receive(SyncChange(
        entityType: 'entry',
        entityId: 'e1',
        payload: {...change.payload, 'photoUnavailable': true},
        updatedAt: DateTime.now().add(const Duration(hours: 1)),
        deviceId: 'zz-other',
        rev: 0,
      ));
      await a.sync();

      expect((await a.entries.getById('e1'))!.note, 'theirs');
      expect(await a.photoOf('e1'), 'one');
    });

    test('a server error applies what came before and resumes there',
        () async {
      for (final (i, id) in ['e1', 'e2', 'e3'].indexed) {
        server.receive(_remoteEntry(id, i, photoKey: '$id.jpg'));
        server.photos['$id.jpg'] = utf8.encode(id);
      }
      server.photoStatus['e2.jpg'] = 502;

      await a.sync();
      expect(await a.photoOf('e1'), 'e1');
      expect(await a.entries.getById('e2'), isNull);
      expect(await a.entries.getById('e3'), isNull);
      expect(a.dir.listSync(), hasLength(1), reason: 'no stray download');

      server.photoStatus.clear();
      await a.sync();
      expect(await a.photoOf('e2'), 'e2');
      expect(await a.photoOf('e3'), 'e3');
      expect(server.photoRequests('GET').where((k) => k == 'e1.jpg'),
          hasLength(1));
    });

    test('photos sent from here are not downloaded back', () async {
      await a.add('e1', photos: [
        await a.photo('1.jpg', 'one'),
        await a.photo('2.jpg', 'two'),
      ]);
      await a.sync();
      await a.sync();

      expect(server.photoRequests('GET'), isEmpty);
    });

    test('a change that loses to the local row downloads nothing', () async {
      server.photos['e1.jpg'] = utf8.encode('theirs');
      server.receive(_remoteEntry('e1', 1, photoKey: 'e1.jpg'));
      await a.add('e1', photos: [await a.photo('1.jpg', 'mine')]);

      await a.sync();

      expect(server.photoRequests('GET'), isEmpty);
      // The key held their photo, so it isn't taken for this one.
      expect(utf8.decode(server.photos['e1.jpg']!), 'mine');
    });

    test('a note edited elsewhere reuses the file already here', () async {
      await a.add('e1', photos: [await a.photo('1.jpg', 'one')]);
      await a.sync();
      await b.sync();
      await edit(b, 'e1', 'from b');
      await b.sync();
      final before = (await a.entries.getById('e1'))!.photoPath;
      await a.sync();

      expect((await a.entries.getById('e1'))!.note, 'from b');
      expect((await a.entries.getById('e1'))!.photoPath, before);
      expect(a.dir.listSync(), hasLength(1));
    });

    test('downloads run a few at a time', () async {
      for (var i = 0; i < 12; i++) {
        server.receive(_remoteEntry('e$i', i, photoKey: 'e$i.jpg'));
        server.photos['e$i.jpg'] = utf8.encode('$i');
      }
      server.hold = Completer<void>();
      final running = a.sync();
      await pumpEventQueue(times: 200);
      server.hold!.complete();
      await running;

      expect(server.maxConcurrent, 4);
      for (var i = 0; i < 12; i++) {
        expect(await a.photoOf('e$i'), '$i');
      }
    });
  });

  test('a page is applied as one write', () async {
    for (var i = 0; i < 20; i++) {
      server.receive(_remoteEntry('e$i', i));
    }
    final sizes = <int>[];
    final sub = a.db.entriesDao
        .watchByPlant('p1')
        .listen((rows) => sizes.add(rows.length));
    addTearDown(sub.cancel);
    await pumpEventQueue();
    await a.sync();
    await pumpEventQueue();

    expect(sizes, [0, 20]);
  });

  test('a change that cannot be applied keeps the ones before it', () async {
    final adapter = DriftSyncStorageAdapter(a.db);
    final broken = _remoteEntry('e2', 2);
    await expectLater(
        adapter.applyRemoteChanges([
          _remoteEntry('e1', 1),
          SyncChange(
            entityType: 'entry',
            entityId: 'e2',
            payload: {...broken.payload, 'date': 'not a date'},
            updatedAt: broken.updatedAt,
            deviceId: broken.deviceId,
            rev: 2,
          ),
          _remoteEntry('e3', 3),
        ]),
        throwsA(isA<FormatException>()));

    expect(await a.db.entriesDao.getById('e1'), isNotNull);
    expect(await a.db.entriesDao.getById('e3'), isNull);
  });
}
