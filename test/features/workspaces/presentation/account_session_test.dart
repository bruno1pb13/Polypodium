import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:polypodium/core/sync/sync_exceptions.dart';
import 'package:polypodium/features/admin/data/admin_client.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/workspaces/domain/account_password.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;

  Workspace ws(String id, {String email = 'ana@x.com', String device = 'd1'}) =>
      Workspace(
        id: id,
        name: id,
        type: WorkspaceType.remote,
        serverUrl: 'https://srv.test',
        userEmail: email,
        token: 'old-$device',
        deviceId: device,
        createdAt: DateTime(2026),
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'active_workspace_id': 'casa',
      'workspaces_v1': jsonEncode([
        Workspace.newLocal(),
        ws('casa'),
        ws('horta'),
        ws('segundo', device: 'd2'),
        ws('outra', email: 'bia@x.com', device: 'd3'),
      ].map((w) => w.toJson()).toList()),
    });
    container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(sharedPreferencesProvider.future);
  });

  WorkspacesNotifier notifier() =>
      container.read(workspacesNotifierProvider.notifier);
  Map<String, String?> tokens() => {
        for (final w in container.read(workspacesNotifierProvider))
          if (w.type == WorkspaceType.remote) w.id: w.token,
      };

  Future<void> change(MockClient server) => http.runWithClient(
      () => notifier().changePassword('casa',
          currentPassword: 'antiga12', newPassword: 'nova-senha'),
      () => server);

  test('a new password renews the session of every garden of the account',
      () async {
    container.listen(activeWorkspaceProvider, (_, __) {});
    final calls = <String>[];
    await change(MockClient((request) async {
      calls.add(request.url.path);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (request.url.path == '/api/v1/auth/password') {
        expect(request.headers['Authorization'], 'Bearer old-d1');
        expect(body, {
          'currentPassword': 'antiga12',
          'newPassword': 'nova-senha',
        });
        return http.Response(
            '{"token":"new-d1","userId":"u","deviceId":"d1","role":"member"}',
            200);
      }
      // The other device id signs in again on its own.
      expect(body['password'], 'nova-senha');
      expect(body['deviceId'], 'd2');
      return http.Response('{"token":"new-d2","deviceId":"d2"}', 200);
    }));

    expect(calls, ['/api/v1/auth/password', '/api/v1/auth/login']);
    expect(tokens(), {
      'casa': 'new-d1',
      'horta': 'new-d1',
      'segundo': 'new-d2',
      'outra': 'old-d3',
    });
    expect(container.read(activeWorkspaceProvider).token, 'new-d1');
    // And on disk, for the next launch.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('workspaces_v1'), contains('new-d1'));
  });

  test('a refused change keeps the session', () async {
    for (final (status, body, error) in [
      (403, '{"error":"x","code":"wrong_password"}',
          isA<WrongPasswordException>()),
      (404, 'Route not found', isA<AccountUnsupportedException>()),
      (401, '{"error":"x"}', isA<SessionExpiredException>()),
      (429, '{"error":"x"}', isA<TooManyAttemptsException>()),
    ]) {
      await expectLater(
          change(MockClient((_) async => http.Response(body, status))),
          throwsA(error));
    }
    expect(tokens()['casa'], 'old-d1');
  });

  test('signing out everywhere disconnects the account, keeping the gardens',
      () async {
    await http.runWithClient(
        () => notifier().logoutEverywhere('casa'),
        () => MockClient((request) async {
              expect(request.url.path, '/api/v1/auth/logout-all');
              return http.Response('{"ok":true}', 200);
            }));
    expect(tokens(),
        {'casa': null, 'horta': null, 'segundo': null, 'outra': 'old-d3'});
  });

  test('the password limits are the server\'s', () {
    expect(passwordProblem('1234567'), PasswordProblem.tooShort);
    expect(passwordProblem('a' * 72), isNull);
    expect(passwordProblem('a' * 73), PasswordProblem.tooLong);
    expect(passwordProblem('ç' * 37), PasswordProblem.tooLong);
  });

  test('an admin reset tells an old server from an unknown account', () async {
    Future<void> reset(int status, String body) => http.runWithClient(
        () => const AdminClient().resetPassword(
            serverUrl: 'https://srv.test',
            token: 't',
            userId: 'u2',
            password: 'nova-senha'),
        () => MockClient((request) async {
              expect(request.url.path, '/api/v1/admin/users/u2/password');
              return http.Response(body, status);
            }));
    await reset(200, '{"id":"u2"}');
    await expectLater(reset(404, 'Route not found'),
        throwsA(isA<AccountUnsupportedException>()));
    await expectLater(reset(404, '{"error":"user not found"}'),
        throwsA(isA<ServerErrorException>()));
  });
}
