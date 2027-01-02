import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart' ;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/database/database_provider.dart';
import 'package:polypodium/core/storage/photo_storage.dart';
import 'package:polypodium/core/sync/sync_service.dart';
import 'package:polypodium/core/sync/workspace_config_store.dart';
import 'package:polypodium/features/entries/domain/entry_author.dart';
import 'package:polypodium/features/entries/presentation/widgets/entry_author_label.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:polypodium/l10n/app_localizations.dart';

class _Store implements WorkspaceConfigStore {
  _Store(this.current);

  @override
  Workspace current;

  @override
  Future<void> save(Workspace updated) async => current = updated;
}

void main() {
  final workspace = Workspace(
    id: 'w1',
    name: 'Horta',
    type: WorkspaceType.remote,
    serverUrl: 'https://srv.test',
    userEmail: 'ana@x.com',
    token: 't',
    deviceId: 'd1',
    gardenId: 'g1',
    createdAt: DateTime(2026),
  );

  late AppDatabase db;
  late List<Map<String, dynamic>> rows;
  late List<String> members;
  late bool knowsAuthors;
  late List<Uri> pulls;
  late int pushes;

  Map<String, dynamic> entryRow(int rev, {String by = 'u1', String? editor}) =>
      {
        'entityType': 'entry',
        'entityId': 'e$rev',
        'payload': {
          'id': 'e$rev',
          'plantId': 'p1',
          'date': '2026-01-01T10:00:00.000Z',
          'type': 'observation',
          'note': 'nota $rev',
          'createdAt': '2026-01-01T10:00:00.000Z',
        },
        'updatedAt': '2026-01-01T10:00:00.000Z',
        'deletedAt': null,
        'deviceId': 'd2',
        'rev': rev,
        'createdBy': by,
        'updatedBy': editor ?? by,
      };

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    rows = [entryRow(1), entryRow(2, by: 'u2', editor: 'u1')];
    members = ['ana@x.com', 'bia@x.com'];
    knowsAuthors = true;
    pulls = [];
    pushes = 0;
  });
  tearDown(() => db.close());

  Future<void> sync() => http.runWithClient(
        () => SyncService(
                db, _Store(workspace), PhotoStorage(baseDirName: 'photos'))
            .sync(),
        () => MockClient((request) async {
          final query = request.url.queryParameters;
          switch (request.url.path) {
            case '/api/v1/sync/changes':
              pulls.add(request.url);
              final since = int.parse(query['since']!);
              return http.Response(
                  jsonEncode({
                    'changes': [
                      for (final row in rows)
                        if ((row['rev'] as int) > since)
                          {...row}..removeWhere((key, _) =>
                              !knowsAuthors && key.endsWith('dBy')),
                    ],
                    'nextCursor': rows.length,
                    'hasMore': false,
                    if (query['entities'] case final entities?)
                      'entities': entities.split(','),
                  }),
                  200);
            case '/api/v1/sync/receive':
              pushes++;
              return http.Response('{"appliedCount":1}', 200);
            case '/api/v1/gardens/g1/members':
              return http.Response(
                  jsonEncode({
                    'members': [
                      for (final (i, email) in members.indexed)
                        {
                          'userId': 'u${i + 1}',
                          'email': email,
                          'role': i == 0 ? 'owner' : 'member',
                        },
                    ],
                  }),
                  200);
          }
          return http.Response('{}', 404);
        }),
      );

  Future<Map<String, EntryAuthor>> authors() =>
      db.entryAuthorsDao.watchAll().first;

  /// What the server was asked for besides the regular pulls.
  Iterable<Uri> backfills() =>
      pulls.where((u) => u.queryParameters['entities'] == 'entry');

  test('the pull keeps the authors, without any row to push', () async {
    await sync();
    expect(await authors(), {
      'e1': const EntryAuthor(createdBy: 'u1', updatedBy: 'u1'),
      'e2': const EntryAuthor(createdBy: 'u2', updatedBy: 'u1'),
    });
    expect(pushes, 0);
    expect(await db.countLocalChangesSince(0), 0);
  });

  test('entries already here get their authors once, left as they are',
      () async {
    knowsAuthors = false;
    await sync();
    expect(await authors(), isEmpty);
    // Edited here since: the older server copy must not win nor undo it.
    await db.customStatement("UPDATE entries SET note = 'minha', "
        "updated_at = 4102444800, local_rev = 9 WHERE id = 'e1'");
    await db.syncCursorsDao.setCursor('server', 'push', 9);

    knowsAuthors = true;
    await sync();
    expect((await authors()).keys, {'e1', 'e2'});
    final entry = (await db.entriesDao.getByPlant('p1'))
        .firstWhere((e) => e.id == 'e1');
    expect((entry.note, entry.localRev), ('minha', 9));
    expect(pushes, 0);

    pulls.clear();
    await sync();
    expect(backfills(), isEmpty);
  });

  test('a garden of one never asks for the past', () async {
    members = ['ana@x.com'];
    await sync();
    expect(backfills(), isEmpty);
  });

  testWidgets('the label names who recorded and who edited', (tester) async {
    Future<void> pump(Map<String, String> emails) async {
      await db.entryAuthorsDao.replaceMembers(emails);
      await db.entryAuthorsDao.saveAll(const {
        'e1': EntryAuthor(createdBy: 'u1', updatedBy: 'u1'),
        'e2': EntryAuthor(createdBy: 'u2', updatedBy: 'u1'),
        'e3': EntryAuthor(createdBy: 'u9'),
      });
      await tester.pumpWidget(ProviderScope(
        key: ValueKey(emails.length),
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          activeWorkspaceProvider.overrideWithValue(workspace),
        ],
        child: const MaterialApp(
          locale: Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(children: [
              EntryAuthorLabel(entryId: 'e1'),
              EntryAuthorLabel(entryId: 'e2'),
              EntryAuthorLabel(entryId: 'e3'),
              EntryAuthorLabel(entryId: 'sem autor'),
            ]),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    await pump({'u1': 'Ana@x.com', 'u2': 'bia@x.com'});
    expect(find.text('Por você'), findsOneWidget);
    expect(find.text('Por bia@x.com · editado por você'), findsOneWidget);
    expect(find.text('Por alguém que saiu do jardim'), findsOneWidget);
    expect(find.textContaining('Por '), findsNWidgets(3));

    await pump({'u1': 'Ana@x.com'});
    expect(find.textContaining('Por '), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
  });
}
