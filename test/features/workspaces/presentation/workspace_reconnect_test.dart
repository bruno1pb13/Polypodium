import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;
  late List<String> emails;

  setUp(() async {
    emails = [];
    SharedPreferences.setMockInitialValues({
      'workspaces_v1': jsonEncode([
        Workspace.newLocal().toJson(),
        Workspace(
          id: 'w1',
          name: 'Casa',
          type: WorkspaceType.remote,
          serverUrl: 'https://srv.test',
          userEmail: 'ana@example.com',
          token: 't1',
          deviceId: 'd1',
          createdAt: DateTime(2026),
        ).toJson(),
      ]),
    });
    container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(sharedPreferencesProvider.future);
  });

  Future<Workspace> reconnect(String email) async {
    final notifier = container.read(workspacesNotifierProvider.notifier);
    await http.runWithClient(
      () => notifier.reconnectRemote('w1', 'secret12', email: email),
      () => MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        emails.add(body['email'] as String);
        expect(body['deviceId'], 'd1');
        return http.Response('{"token": "t2", "deviceId": "d1"}', 200);
      }),
    );
    return notifier.getById('w1');
  }

  test('a disconnected workspace signs in again with the typed account',
      () async {
    await container.read(workspacesNotifierProvider.notifier).logoutRemote('w1');
    final ws = await reconnect('ana@example.com');
    expect(ws.isLoggedIn, isTrue);
    expect(ws.userEmail, 'ana@example.com');
  });

  test('an expired session always keeps its account', () async {
    final ws = await reconnect('outra@example.com');
    expect(emails, ['ana@example.com']);
    expect(ws.token, 't2');
  });
}
