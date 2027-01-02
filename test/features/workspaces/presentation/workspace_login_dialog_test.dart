import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/sync/sync_exceptions.dart';
import 'package:polypodium/features/workspaces/presentation/widgets/workspace_login_dialog.dart';
import 'package:polypodium/l10n/app_localizations.dart';

void main() {
  late List<String> calls;
  bool? closedWith;

  Future<void> openDialog(
    WidgetTester tester, {
    required Future<bool> Function() supportsWeather,
    Future<void> Function()? onEnableWeather,
    bool hasLocalData = false,
  }) async {
    calls = [];
    closedWith = null;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            closedWith = await showDialog<bool>(
              context: context,
              builder: (_) => WorkspaceLoginDialog(
                title: 'Entrar',
                checkServer: (_) async {},
                checkHasUsers: (_) async => false,
                onSubmit: (_, __, ___) async => calls.add('login'),
                onRegister: (_, __, ___, ____, {registrationToken}) async =>
                    calls.add('register'),
                supportsWeather: supportsWeather,
                onEnableWeather: onEnableWeather ??
                    () async => calls.add('enableWeather'),
                hasLocalDataToMigrate: () async => hasLocalData,
                onMigrate: () async => calls.add('migrate'),
              ),
            );
          },
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'https://srv.test');
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Jardim');
    await tester.enterText(fields.at(1), 'admin@test.local');
    await tester.enterText(fields.at(2), 'secret12');
    await tester.enterText(fields.at(3), 'secret12');
    await tester.tap(find.text('Criar conta'));
    await tester.pumpAndSettle();
  }

  testWidgets('asks the first admin to turn weather on', (tester) async {
    await openDialog(tester, supportsWeather: () async => true);

    expect(find.text('Previsão do tempo'), findsOneWidget);
    await tester.tap(find.text('Ligar'));
    await tester.pumpAndSettle();

    expect(calls, ['register', 'enableWeather']);
    expect(closedWith, isTrue);
  });

  testWidgets('declining weather moves on to migrating local data',
      (tester) async {
    await openDialog(tester,
        supportsWeather: () async => true, hasLocalData: true);

    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
    expect(calls, ['register']);
    expect(find.text('Previsão do tempo'), findsNothing);
    expect(closedWith, isNull, reason: 'migration step still open');
  });

  testWidgets('a failure turning weather on is shown and can be skipped',
      (tester) async {
    await openDialog(tester,
        supportsWeather: () async => true,
        onEnableWeather: () async => throw Exception('offline'));

    await tester.tap(find.text('Ligar'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
    expect(closedWith, isTrue);
  });

  testWidgets('skips the question on servers without weather',
      (tester) async {
    await openDialog(tester, supportsWeather: () async => false);
    expect(find.text('Previsão do tempo'), findsNothing);
    expect(closedWith, isTrue);
  });

  testWidgets('the server step explains itself and points to the docs',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: WorkspaceLoginDialog(
          title: 'Entrar',
          checkServer: (_) async {},
          onSubmit: (_, __, ___) async {},
        ),
      ),
    ));

    expect(find.textContaining('Informe o endereço do servidor'),
        findsOneWidget);
    expect(find.text('Ainda não tem servidor? Veja como criar o seu'),
        findsOneWidget);
  });

  group('signing in', () {
    late List<String> checked;
    late List<String> submitted;
    late Set<String> online;

    Future<void> open(WidgetTester tester, String address,
        {bool hasLocalData = false,
        bool hasUsers = true,
        Future<void> Function(String? token)? register}) async {
      checked = [];
      submitted = [];
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: WorkspaceLoginDialog(
            title: 'Entrar',
            checkServer: (url) async {
              checked.add(url);
              if (!online.contains(url)) throw const SocketException('down');
            },
            checkHasUsers: (_) async => hasUsers,
            onSubmit: (url, _, __) async => submitted.add(url),
            onRegister: (_, __, ___, ____, {registrationToken}) =>
                register!(registrationToken),
            hasLocalDataToMigrate: () async => hasLocalData,
            onMigrate: () async => submitted.add('copied'),
          ),
        ),
      ));
      await tester.enterText(find.byType(TextFormField), address);
      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();
    }

    Future<void> login(WidgetTester tester) async {
      await tester.enterText(find.byType(TextFormField).at(0), 'a@b.c');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret12');
      await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
      await tester.pumpAndSettle();
    }

    testWidgets('an address without a scheme is https', (tester) async {
      online = {'https://srv.test'};
      await open(tester, ' srv.test/ ');
      await login(tester);
      expect(checked, ['https://srv.test']);
      expect(submitted, ['https://srv.test']);
    });

    testWidgets('a home server without https is found, and needs no warning',
        (tester) async {
      online = {'http://192.168.0.10:8080'};
      await open(tester, '192.168.0.10:8080');
      await login(tester);
      expect(submitted, ['http://192.168.0.10:8080']);
    });

    testWidgets('a public address is never downgraded to http',
        (tester) async {
      online = {'http://srv.test'};
      await open(tester, 'srv.test');
      expect(checked, ['https://srv.test']);
      expect(find.textContaining('Não foi possível falar com o servidor'),
          findsOneWidget);
    });

    testWidgets('a password over public http asks first', (tester) async {
      online = {'http://srv.test'};
      await open(tester, 'http://srv.test');
      await login(tester);
      expect(find.text('Enviar a senha sem criptografia?'), findsOneWidget);
      expect(submitted, isEmpty);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(submitted, isEmpty);

      await login(tester);
      await tester.tap(find.text('Enviar assim mesmo'));
      await tester.pumpAndSettle();
      expect(submitted, ['http://srv.test']);
    });

    testWidgets('offers to copy the local plants, optionally',
        (tester) async {
      online = {'https://srv.test'};
      await open(tester, 'https://srv.test', hasLocalData: true);
      await login(tester);
      expect(find.textContaining('copiá-los para o jardim'), findsOneWidget);
      expect(submitted, ['https://srv.test']);
      await tester.tap(find.text('Copiar'));
      await tester.pumpAndSettle();
      expect(submitted, ['https://srv.test', 'copied']);
    });

    testWidgets('asks for the registration token only when needed',
        (tester) async {
      online = {'https://srv.test'};
      final tokens = <String?>[];
      await open(tester, 'https://srv.test', hasUsers: false,
          register: (token) async {
        tokens.add(token);
        if (token != 'r3g') {
          throw RegistrationTokenRequiredException(tokenSent: token != null);
        }
      });
      for (final (i, text) in ['Casa', 'a@b.c', 'secret12', 'secret12'].indexed) {
        await tester.enterText(find.byType(TextFormField).at(i), text);
      }
      expect(find.text('Token de registro'), findsNothing);
      Future<void> create() async {
        await tester.ensureVisible(find.text('Criar conta'));
        await tester.tap(find.text('Criar conta'));
        await tester.pumpAndSettle();
      }

      await create();
      expect(find.text('Token de registro'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(4), 'errado');
      await create();
      expect(find.text('Token de registro incorreto.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(4), ' r3g ');
      await create();
      expect(tokens, [null, 'errado', 'r3g']);
    });
  });
}
