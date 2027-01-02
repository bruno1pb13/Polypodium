import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/notifications/notification_service.dart';
import 'package:polypodium/features/agenda/presentation/providers/agenda_providers.dart';
import 'package:polypodium/features/dashboard/domain/garden_overview.dart';
import 'package:polypodium/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:polypodium/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:polypodium/features/onboarding/presentation/screens/intro_screen.dart';
import 'package:polypodium/features/plants/presentation/providers/plants_providers.dart';
import 'package:polypodium/features/settings/data/settings_repository.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  Future<void> pump(WidgetTester tester, {bool granted = true}) async {
    // Below the wide breakpoint, so the app shell opened at the end is the
    // dashboard over the bottom bar.
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({'notifications_enabled': false});
    prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(prefs)),
        activeWorkspaceProvider.overrideWithValue(Workspace.newLocal()),
        notificationPermissionRequestProvider
            .overrideWithValue(() async => granted),
        plantsWithSpeciesProvider.overrideWith((ref) async => const []),
        gardenOverviewProvider.overrideWith((ref) async => buildGardenOverview(
            plants: const [], tasks: const [], conditionEntries: const [])),
        // The badge in the bottom bar.
        agendaDueCountProvider.overrideWithValue(0),
      ],
      child: const MaterialApp(
        locale: Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: IntroScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
  }

  testWidgets('missing Linux session does not prevent the welcome screen',
      (tester) async {
    await tester.runAsync(() async {
      final directory =
          await Directory.systemTemp.createTemp('intro-notification-bus-');
      try {
        await NotificationService.initialize(
            linuxSession: DBusClient(
                DBusAddress('unix:path=${directory.path}/missing-bus')));
      } finally {
        await directory.delete();
      }
    });
    await pump(tester);
    expect(find.text('Bem-vindo ao Polypodium'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, skip: !Platform.isLinux);

  testWidgets('walking through the pages marks the intro as seen',
      (tester) async {
    await pump(tester);
    expect(find.text('Bem-vindo ao Polypodium'), findsOneWidget);

    await next(tester);
    expect(find.text('Seus dados ficam com você'), findsOneWidget);
    expect(find.textContaining('servidor Polypodium'), findsOneWidget);

    // Going back returns to the previous page.
    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Bem-vindo ao Polypodium'), findsOneWidget);
    await next(tester);

    await next(tester);
    expect(find.text('Lembretes de rega'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
    await tester.tap(find.text('Ativar lembretes'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('notifications_enabled'), isTrue);
    expect(find.text('Lembretes ativados!'), findsOneWidget);

    expect(find.text('Próximo'), findsNothing);
    expect(prefs.getBool('intro_seen'), isNull);

    await tester.tap(find.text('Começar'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('intro_seen'), isTrue);
    expect(prefs.getBool('local_weather_enabled'), isNull);
    expect(find.byType(IntroScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Boas-vindas ao seu jardim'), findsOneWidget);
  });

  testWidgets('does not say reminders are on when the permission is denied',
      (tester) async {
    await pump(tester, granted: false);
    await next(tester);
    await next(tester);
    await tester.tap(find.text('Ativar lembretes'));
    await tester.pumpAndSettle();

    expect(find.text('Lembretes ativados!'), findsNothing);
    expect(find.textContaining('não foi concedida'), findsOneWidget);
    // Asking again is still possible.
    expect(find.text('Ativar lembretes'), findsOneWidget);
    expect(prefs.getBool('notifications_enabled'), isFalse);
  });

  testWidgets('does not offer reminders on a desktop without them',
      (tester) async {
    await pump(tester);
    await next(tester);
    await next(tester);
    expect(find.text('Ativar lembretes'), findsNothing);
    expect(find.textContaining('enquanto o app está aberto'), findsOneWidget);
  },
      variant: const TargetPlatformVariant(
          {TargetPlatform.linux, TargetPlatform.windows}));

  testWidgets('skipping marks the intro as seen', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Pular'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('intro_seen'), isTrue);
    // Skipping is not an opt-in to reminders nor to the weather.
    expect(prefs.getBool('notifications_enabled'), isFalse);
    expect(prefs.getBool('local_weather_enabled'), isNull);
    expect(find.byType(IntroScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
