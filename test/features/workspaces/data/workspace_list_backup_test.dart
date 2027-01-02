import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:polypodium/features/workspaces/data/workspace_list_backup.dart';
import 'package:polypodium/features/workspaces/data/workspace_repository.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/domain/workspace_paths.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('ws-'));
  tearDown(() => dir.delete(recursive: true));

  Future<WorkspaceRepository> repository(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    return WorkspaceRepository(await SharedPreferences.getInstance());
  }

  final workspaces = [
    Workspace.newLocal(),
    Workspace(
      id: 'w1',
      name: 'Casa',
      type: WorkspaceType.remote,
      serverUrl: 'https://srv.test',
      userEmail: 'ana@example.com',
      token: 'secret-token',
      deviceId: 'device-1',
      createdAt: DateTime(2026),
      dbFileNameOverride: legacyDbFileName,
    ),
  ];

  test('a restored phone finds its databases, signed out', () async {
    await WorkspaceListBackup(dir).save(workspaces, 'w1');
    final text =
        await File(p.join(dir.path, WorkspaceListBackup.fileName))
            .readAsString();
    expect(text, isNot(contains('secret-token')));
    expect(text, isNot(contains('device-1')));

    final repo = await repository({});
    await WorkspaceListBackup(dir).restoreInto(repo);
    await repo.ensureBootstrapped();
    final active = repo.loadActiveWorkspace()!;
    expect(active.id, 'w1');
    expect(active.isLoggedIn, isFalse);
    expect(active.userEmail, 'ana@example.com');
    expect(repo.activeDbFileName(), legacyDbFileName);
  });

  test('never replaces a list, nor a session from before workspaces',
      () async {
    await WorkspaceListBackup(dir).save(workspaces, 'w1');

    var repo = await repository({});
    await repo.ensureBootstrapped();
    await WorkspaceListBackup(dir).restoreInto(repo);
    expect(repo.loadAll(), hasLength(1));

    repo = await repository(
        {'sync_token': 't', 'sync_server_url': 'https://old.test'});
    await WorkspaceListBackup(dir).restoreInto(repo);
    expect(repo.needsBootstrap(), isTrue);
  });
}
