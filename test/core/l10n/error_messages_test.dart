import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:polypodium/core/l10n/error_messages.dart';
import 'package:polypodium/core/sync/sync_exceptions.dart';
import 'package:polypodium/features/workspaces/data/workspace_auth_client.dart';
import 'package:polypodium/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('pt'));

  test('network failures say what happened', () {
    expect(localizedErrorMessage(const SocketException('x'), l10n),
        l10n.errorNoConnection);
    expect(localizedErrorMessage(TimeoutException('x'), l10n),
        l10n.errorTimeout);
    expect(localizedErrorMessage(const HandshakeException('x'), l10n),
        l10n.errorInsecureConnection);
    expect(localizedErrorMessage(http.ClientException('x'), l10n),
        l10n.errorConnectionInterrupted);
  });

  const client = WorkspaceAuthClient();
  Future<Object> failureOf(http.Response response,
      {bool register = false, String? token}) async {
    try {
      await http.runWithClient(
        () => register
            ? client.register(
                serverUrl: 'https://srv.test',
                email: 'a@b.c',
                password: 'secret12',
                registrationToken: token)
            : client.login(
                serverUrl: 'https://srv.test',
                email: 'a@b.c',
                password: 'secret12',
                deviceId: 'd'),
        () => MockClient((_) async => response),
      );
    } catch (e) {
      return e;
    }
    return fail('should have thrown');
  }

  test('a page from a proxy is not taken for a server', () async {
    expect(
        localizedErrorMessage(
            await failureOf(http.Response('<html>', 200)), l10n),
        l10n.errorUnexpectedResponse);
    expect(await failureOf(http.Response('<html>', 502)),
        isA<ServerUnavailableException>());
    expect(await failureOf(http.Response('{"error": "nope"}', 401)),
        isA<AuthFailedException>());
  });

  test('a server asking for the registration token is recognized', () async {
    final refusal = http.Response(
        '{"error": "invalid or missing registration token"}', 403);
    expect(
        await failureOf(refusal, register: true),
        isA<RegistrationTokenRequiredException>()
            .having((e) => e.tokenSent, 'tokenSent', isFalse));
    expect(
        await failureOf(refusal, register: true, token: 'x'),
        isA<RegistrationTokenRequiredException>()
            .having((e) => e.tokenSent, 'tokenSent', isTrue));
    expect(
        await failureOf(
            http.Response('{"error": "registration is closed"}', 403),
            register: true),
        isA<AuthFailedException>());
  });
}
