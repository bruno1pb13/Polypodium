import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/database/database_provider.dart';
import 'package:polypodium/core/theme/app_theme.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/workspaces/data/workspace_disk_usage.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:polypodium/features/workspaces/presentation/screens/workspace_detail_screen.dart';
import 'package:polypodium/features/workspaces/presentation/screens/workspaces_screen.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/accessibility.dart';

void main() {
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester, Widget home,
      {String role = 'member', String active = 'w1'}) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'auto_sync_enabled': false,
      'active_workspace_id': active,
      'workspaces_v1': jsonEncode([
        Workspace.newLocal().toJson(),
        Workspace(
          id: 'w1',
          name: 'Casa',
          type: WorkspaceType.remote,
          serverUrl: 'https://srv.test',
          userEmail: 'ana@x.com',
          token: 't1',
          deviceId: 'd1',
          role: role,
          lastSyncAt: DateTime(2026, 5, 3, 14, 30),
          createdAt: DateTime(2026),
        ).toJson(),
      ]),
    });
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      workspaceDiskUsageProvider.overrideWith((ref, id) async =>
          const WorkspaceDiskUsage(database: 1000, photos: 2000)),
    ]);
    addTearDown(container.dispose);
    await container.read(sharedPreferencesProvider.future);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ));
    await tester.pumpAndSettle();
  }

  const detail = WorkspaceDetailScreen(workspaceId: 'w1');

  testWidgets('the list opens the detail, with the state and the actions',
      (tester) async {
    await pump(tester, const WorkspacesScreen());
    await tester.tap(find.text('Casa'));
    await tester.pumpAndSettle();
    expect(find.byType(WorkspaceDetailScreen), findsOneWidget);
    expect(find.text('Conectado ao servidor'), findsOneWidget);
    expect(find.textContaining('3 de mai. de 2026 14:30'), findsOneWidget);
    expect(find.text('Sincronizar agora'), findsOneWidget);
    expect(find.text('Membros do jardim'), findsOneWidget);
    expect(find.text('Trocar senha'), findsOneWidget);
    // Only for the server's admins.
    expect(find.text('Administração do servidor'), findsNothing);
  });

  testWidgets('a garden that is not open offers to open it', (tester) async {
    await pump(tester, detail, active: 'local', role: 'admin');
    expect(find.text('Abrir este jardim'), findsOneWidget);
    expect(find.text('Sincronizar agora'), findsNothing);
    expect(find.text('Administração do servidor'), findsOneWidget);
  });

  testWidgets('changes the password', (tester) async {
    await pump(tester, detail);
    await tester.tap(find.text('Trocar senha'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'antiga12');
    await tester.enterText(fields.at(1), 'curta');
    await tester.enterText(fields.at(2), 'outra');
    final confirm = find.widgetWithText(FilledButton, 'Trocar senha');
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('Mínimo de 8 caracteres'), findsOneWidget);
    expect(find.text('As senhas não coincidem'), findsOneWidget);

    await tester.enterText(fields.at(1), 'nova-senha');
    await tester.enterText(fields.at(2), 'nova-senha');
    var status = 403;
    await http.runWithClient(() async {
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(find.text('A senha atual não confere.'), findsOneWidget);
      status = 200;
      await tester.tap(confirm);
      await tester.pumpAndSettle();
    },
        () => MockClient((_) async =>
            http.Response('{"token":"t2","deviceId":"d1"}', status)));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.textContaining('Senha trocada.'), findsOneWidget);
    expect(
        container
            .read(workspacesNotifierProvider.notifier)
            .getById('w1')
            .token,
        't2');
  });

  testWidgets('is accessible, also with large text', (tester) async {
    setTextScale(tester, 2);
    await pump(tester, detail, role: 'admin');
    await expectTapTargetGuidelines(tester);
    await expectReadableText(tester);
  });
}
