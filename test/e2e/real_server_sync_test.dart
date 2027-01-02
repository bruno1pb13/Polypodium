// Two devices syncing through a real Polypodium_server. Skipped unless
// E2E_SERVER_URL points at a server with an EMPTY, throwaway database: the
// test creates its first account.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/notifications/notification_service.dart';
import 'package:polypodium/core/storage/photo_storage.dart';
import 'package:polypodium/core/sync/drift_sync_cursor_store.dart';
import 'package:polypodium/core/sync/drift_sync_storage_adapter.dart';
import 'package:polypodium/core/sync/photo_sync_client.dart';
import 'package:polypodium/core/sync/sync_exceptions.dart';
import 'package:polypodium/core/sync/sync_http_client.dart';
import 'package:polypodium/core/sync/sync_orchestrator.dart';
import 'package:polypodium/features/admin/data/admin_client.dart';
import 'package:polypodium/features/entries/data/entries_repository.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';
import 'package:polypodium/features/plants/data/plants_repository.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/reminders/domain/reminder_model.dart';
import 'package:polypodium/features/species/data/species_repository.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
import 'package:polypodium/features/workspaces/data/garden_client.dart';
import 'package:polypodium/features/workspaces/data/workspace_auth_client.dart';

class _NoNotifications implements INotificationService {
  @override
  Future<void> rescheduleAll(List<PlantWithSpecies> plants,
      {List<PlantReminder> reminders = const []}) async {}
}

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
    final file =
        File(p.join(dir.path, 'saved${_next++}${p.extension(fileName)}'));
    await file.writeAsBytes(bytes);
    return file.path;
  }

  @override
  Future<String> restorePhoto(List<int> bytes, String fileName) async => '';
}

class _Device {
  _Device(this.url, this.token, this.id, Directory dir)
      : db = AppDatabase.forTesting(NativeDatabase.memory(), deviceId: id),
        photos = _DirPhotoStorage(dir) {
    species = SpeciesRepository(db);
    plants = PlantsRepository(db, _NoNotifications());
    entries = EntriesRepository(db, photos);
  }

  final String url, token, id;
  final AppDatabase db;
  final _DirPhotoStorage photos;
  late final SpeciesRepository species;
  late final PlantsRepository plants;
  late final EntriesRepository entries;

  Future<SyncResult> sync() => SyncOrchestrator(
        storage: DriftSyncStorageAdapter(db),
        cursors: DriftSyncCursorStore(db),
        httpClient: const SyncHttpClient(),
        photos: PhotoSyncClient(photos),
      ).sync(serverUrl: url, token: token, deviceId: id);
}

void main() {
  final url = Platform.environment['E2E_SERVER_URL'];

  test('two devices converge through a real server', () async {
    final dir = await Directory.systemTemp.createTemp('polypodium_e2e');
    addTearDown(() => dir.delete(recursive: true));

    Future<_Device> connect(String route) async {
      final response = await http.post(Uri.parse('$url/api/v1/auth/$route'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': 'e2e@test.local', 'password': 'e2e-pass-1'}));
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      expect(body['token'], isNotNull, reason: response.body);
      final device = _Device(url!, body['token'] as String,
          body['deviceId'] as String, await dir.createTemp(route));
      addTearDown(device.db.close);
      return device;
    }

    // Rows keep their edit time in whole seconds.
    Future<void> tick() => Future.delayed(const Duration(milliseconds: 1100));

    final a = await connect('register');
    final b = await connect('login');
    final t0 = DateTime(2026, 12, 1, 9);

    await a.species.save(SpeciesModel(
        id: 's1',
        scientificName: 'Epipremnum aureum',
        popularName: 'Jiboia',
        defaultIrrigationFrequencyDays: 7,
        recommendedSoilIds: const [],
        createdAt: t0));
    for (final id in ['p1', 'p2']) {
      await a.plants.save(PlantModel(
          id: id,
          speciesId: 's1',
          nickname: 'Planta $id',
          soilId: 'not_informed',
          acquisitionDate: t0,
          createdAt: t0));
    }
    EntryModel entry(String id, String plantId, EntryType type, int day,
            {String? photoPath}) =>
        EntryModel(
            id: id,
            plantId: plantId,
            date: t0.add(Duration(hours: day)),
            type: type,
            photoPath: photoPath,
            createdAt: t0);
    for (var i = 0; i < 150; i++) {
      await a.entries.create(entry('e$i', 'p2', EntryType.irrigation, i));
    }
    // A bloom with a photo, and one whose photo file is gone.
    final bytes = [0xFF, 0xD8, 0xFF, 0xE0, ...List.generate(5000, (i) => i % 251)];
    final photo = await a.photos.savePhotoBytes(bytes, 'x.jpg');
    await a.entries
        .create(entry('bloom', 'p1', EntryType.bloom, 1, photoPath: photo));
    await a.entries.create(entry('lost', 'p1', EntryType.observation, 2,
        photoPath: p.join(dir.path, 'missing.jpg')));
    await a.entries.create(entry('after', 'p1', EntryType.pruning, 3));

    // More than one page, and a missing photo that must not hold the rest.
    await a.sync();
    await b.sync();
    expect(await b.entries.getByPlant('p2'), hasLength(150));
    expect((await b.entries.getByPlant('p1')).map((e) => e.id).toSet(),
        {'bloom', 'lost', 'after'});
    final bloom = (await b.entries.getById('bloom'))!;
    expect(bloom.type, EntryType.bloom);
    expect(await File(bloom.photoPath!).readAsBytes(), bytes);
    expect((await a.entries.getById('lost'))!.photoPath, isNotNull);

    // Watered, then renamed: both reach B, and B doesn't undo the rename.
    await tick();
    await a.entries.create(EntryModel(
        id: 'w1',
        plantId: 'p1',
        date: DateTime.now(),
        type: EntryType.irrigation,
        createdAt: DateTime.now()));
    await a.plants.refreshPlantStatus('p1');
    await tick();
    final plant = (await a.plants.getById('p1'))!;
    await a.plants.save(plant.copyWith(nickname: 'Novo nome'));
    await a.sync();
    await tick();
    for (final device in [b, b, a, b]) {
      await device.sync();
    }
    for (final device in [a, b]) {
      final row = (await device.plants.getById('p1'))!;
      expect(row.nickname, 'Novo nome');
      expect(row.lastIrrigatedAt, isNotNull);
    }

    // Deleting a plant takes all of its 150 entries away from B too.
    await tick();
    await a.plants.delete('p2');
    await a.sync();
    await b.sync();
    expect(await b.entries.getByPlant('p2'), isEmpty);
    expect((await b.plants.getAll()).map((e) => e.id), ['p1']);

    // Settled: nothing keeps bouncing between the devices.
    await a.sync();
    await b.sync();
    for (final device in [a, b]) {
      final result = await device.sync();
      expect((result.pulled, result.pushed), (0, 0));
    }
  },
      skip: url == null ? 'set E2E_SERVER_URL' : false,
      timeout: const Timeout(Duration(minutes: 2)));

  // Runs after the test above, which creates the admin account.
  test('password, sessions, admin reset and entry authors', () async {
    const auth = WorkspaceAuthClient();
    const admin = AdminClient();
    const gardens = GardenClient();
    const email = 'e2e@test.local';
    final old =
        await auth.login(
            serverUrl: url!, email: email, password: 'e2e-pass-1', deviceId: 'e2e-c');

    await expectLater(
        auth.changePassword(
            serverUrl: url,
            token: old.token,
            currentPassword: 'wrong-pass',
            newPassword: 'e2e-pass-2'),
        throwsA(isA<WrongPasswordException>()));
    final session = await auth.changePassword(
        serverUrl: url,
        token: old.token,
        currentPassword: 'e2e-pass-1',
        newPassword: 'e2e-pass-2');
    await expectLater(gardens.listGardens(serverUrl: url, token: old.token),
        throwsA(isA<SessionExpiredException>()));
    final garden =
        (await gardens.listGardens(serverUrl: url, token: session.token)).first;

    // A second person in the garden, with the password reset by the admin.
    await admin.createUser(
        serverUrl: url,
        token: session.token,
        email: 'other@test.local',
        password: 'other-pass-1');
    final users = await admin.listUsers(serverUrl: url, token: session.token);
    final other = users.firstWhere((u) => u.email == 'other@test.local');
    await admin.resetPassword(
        serverUrl: url,
        token: session.token,
        userId: other.id,
        password: 'other-pass-2');
    await auth.login(
        serverUrl: url,
        email: other.email,
        password: 'other-pass-2',
        deviceId: 'e2e-d');
    await gardens.addMember(
        serverUrl: url,
        token: session.token,
        gardenId: garden.id,
        email: other.email);

    final dir = await Directory.systemTemp.createTemp('polypodium_e2e');
    addTearDown(() => dir.delete(recursive: true));
    final device = _Device(url, session.token, session.deviceId, dir);
    addTearDown(device.db.close);
    await device.sync();
    final authors = await device.db.entryAuthorsDao.watchAll().first;
    final me = users.firstWhere((u) => u.email == email);
    expect(authors['bloom']?.createdBy, me.id);

    await auth.logoutEverywhere(serverUrl: url, token: session.token);
    await expectLater(device.sync(), throwsA(isA<SessionExpiredException>()));
  }, skip: url == null ? 'set E2E_SERVER_URL' : false);
}
