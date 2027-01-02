import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/database/database_provider.dart';
import 'package:polypodium/core/sync/auto_sync_controller.dart';
import 'package:polypodium/core/sync/sync_banner_controller.dart';
import 'package:polypodium/core/sync/sync_exceptions.dart';
import 'package:polypodium/core/sync/sync_providers.dart';
import 'package:polypodium/core/sync/sync_service.dart';
import 'package:polypodium/core/widgets/app_frame.dart';
import 'package:polypodium/core/widgets/root_navigator.dart';
import 'package:polypodium/core/widgets/session_problem_banner.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:polypodium/features/workspaces/presentation/screens/workspaces_screen.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSync implements SyncService {
  Object? error;

  @override
  Future<SyncResult> sync() async {
    if (error case final e?) throw e;
    return const SyncResult(pulled: 0, pushed: 0);
  }

  @override
  bool get isLoggedIn => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final workspace = Workspace(
    id: 'w1',
    name: 'Casa',
    type: WorkspaceType.remote,
    serverUrl: 'https://srv.test',
    userEmail: 'ana@example.com',
    token: 't1',
    deviceId: 'd1',
    createdAt: DateTime(2026),
  );
  late _FakeSync sync;

  Future<ProviderContainer> pump(WidgetTester tester) async {
    sync = _FakeSync();
    SharedPreferences.setMockInitialValues({
      'auto_sync_enabled': false,
      'active_workspace_id': 'w1',
      'workspaces_v1': jsonEncode(
          [Workspace.newLocal().toJson(), workspace.toJson()]),
    });
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      syncServiceProvider.overrideWithValue(sync),
    ]);
    addTearDown(container.dispose);
    await container.read(sharedPreferencesProvider.future);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('pt'),
        navigatorKey: container.read(rootNavigatorKeyProvider),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) =>
            AppFrame(strips: const [SessionProblemBanner()], child: child!),
        home: const Scaffold(),
      ),
    ));
    return container;
  }

  Future<void> syncNow(WidgetTester tester, ProviderContainer container) async {
    await container.read(autoSyncControllerProvider.notifier).syncNow();
    await tester.pumpAndSettle();
  }

  testWidgets('an expired session stays on screen and leads to the login',
      (tester) async {
    final container = await pump(tester);
    sync.error = const SessionExpiredException();
    await syncNow(tester, container);
    expect(find.textContaining('Sua sessão em "Casa" expirou'), findsOneWidget);
    expect(container.read(syncBannerControllerProvider), isNull,
        reason: 'not reported as offline');
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('Entrar de novo'), findsOneWidget);

    await tester.tap(find.text('Entrar de novo'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);

    // Signing in stores a new token.
    await container
        .read(workspacesNotifierProvider.notifier)
        .upsert(workspace.copyWith(token: 't2'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar de novo'), findsNothing);
  });

  testWidgets('a lost garden leads to the workspaces', (tester) async {
    final container = await pump(tester);
    sync.error = const GardenAccessDeniedException();
    await syncNow(tester, container);
    expect(find.textContaining('não tem mais acesso ao jardim "Casa"'),
        findsOneWidget);
    await tester.tap(find.text('Ver workspaces'));
    await tester.pumpAndSettle();
    expect(find.byType(WorkspacesScreen), findsOneWidget);

    sync.error = null;
    await syncNow(tester, container);
    expect(find.text('Ver workspaces'), findsNothing);
  });

  testWidgets('being offline is still just that', (tester) async {
    final container = await pump(tester);
    sync.error = const SocketException('no route');
    await syncNow(tester, container);
    expect(container.read(syncBannerControllerProvider)?.kind,
        SyncBannerKind.offline);
    expect(find.text('Entrar de novo'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });
}
