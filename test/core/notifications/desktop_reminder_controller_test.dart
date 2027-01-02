import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/notifications/desktop_reminder_controller.dart';
import 'package:polypodium/core/notifications/reminder_availability.dart';
import 'package:polypodium/core/widgets/app_frame.dart';
import 'package:polypodium/core/widgets/due_care_banner.dart';
import 'package:polypodium/features/agenda/domain/agenda_task.dart';
import 'package:polypodium/features/agenda/presentation/providers/agenda_providers.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Permissions implements ReminderPermissions {
  const _Permissions(this.delivery);

  @override
  final ReminderDelivery delivery;

  @override
  Future<bool> isGranted() async => true;

  @override
  Future<bool> canBeExact() async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AgendaTask _task(String name, {int daysRelative = 0}) {
  final now = DateTime.now();
  return AgendaTask(
    plant: PlantWithSpecies(
      species: SpeciesModel(
        id: 's1',
        popularName: 'Basil',
        scientificName: 'Ocimum basilicum',
        recommendedSoilIds: const [],
        defaultIrrigationFrequencyDays: 5,
        createdAt: now,
      ),
      plant: PlantModel(
        id: name,
        speciesId: 's1',
        nickname: name,
        soilId: 'x',
        acquisitionDate: now,
        createdAt: now,
      ),
    ),
    kind: AgendaTaskKind.irrigation,
    entryType: EntryType.irrigation,
    dueDate: now,
    daysRelative: daysRelative,
  );
}

void main() {
  late List<String> notifications;
  late List<AgendaTask> agenda;
  late ProviderContainer current;

  final now = DateTime.now();
  final minuteNow = now.hour * 60 + now.minute;

  /// [shows]: whether the system can show notifications.
  Future<ProviderContainer> pump(
    WidgetTester tester, {
    bool shows = true,
    ReminderDelivery delivery = ReminderDelivery.whileOpen,
    Map<String, Object> prefs = const {},
  }) async {
    notifications = [];
    agenda = [];
    SharedPreferences.setMockInitialValues({
      'notification_time_minutes': 0,
      ...prefs,
    });
    final container = ProviderContainer(overrides: [
      reminderPermissionsProvider.overrideWithValue(_Permissions(delivery)),
      showDesktopNotificationProvider.overrideWithValue((title, body) async {
        if (shows) notifications.add(body);
        return shows;
      }),
      agendaTasksProvider.overrideWith((ref) async => agenda),
    ]);
    addTearDown(container.dispose);
    current = container;
    await container.read(sharedPreferencesProvider.future);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Above the Navigator, like in the app.
        builder: (_, child) =>
            AppFrame(strips: const [DueCareBanner()], child: child!),
        home: const Scaffold(),
      ),
    ));
    return container;
  }

  Future<void> send(WidgetTester tester, List<AgendaTask> tasks) async {
    agenda = tasks;
    current.invalidate(agendaTasksProvider);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }

  /// Stops the one-minute ticker, which the test framework would report.
  Future<void> end(WidgetTester tester, ProviderContainer container) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
  }

  testWidgets('due care is notified once a day', (tester) async {
    final container = await pump(tester);
    await send(tester, [_task('Jade'), _task('Lírio', daysRelative: -3)]);
    expect(notifications, hasLength(1));
    expect(notifications.single, contains('Jade'));
    expect(notifications.single, isNot(contains('Lírio')));

    await send(tester, [_task('Jade'), _task('Rosa')]);
    await tester.pump(const Duration(minutes: 5));
    expect(notifications, hasLength(1));
    expect(find.byIcon(Icons.close), findsNothing);
    await end(tester, container);
  });

  testWidgets('waits for the chosen time', (tester) async {
    final container = await pump(tester,
        prefs: {'notification_time_minutes': minuteNow + 2});
    await send(tester, [_task('Jade')]);
    expect(notifications, isEmpty);
    await end(tester, container);
  }, skip: minuteNow > 24 * 60 - 5);

  testWidgets('nothing due says nothing', (tester) async {
    final container = await pump(tester);
    await send(tester, [_task('Jade', daysRelative: -1)]);
    expect(notifications, isEmpty);
    await end(tester, container);
  });

  testWidgets('respects the setting, and phones have their own schedule',
      (tester) async {
    var container =
        await pump(tester, prefs: {'notifications_enabled': false});
    await send(tester, [_task('Jade')]);
    expect(notifications, isEmpty);
    await end(tester, container);

    container = await pump(tester, delivery: ReminderDelivery.scheduled);
    await send(tester, [_task('Jade')]);
    expect(notifications, isEmpty);
    await end(tester, container);
  });

  testWidgets('without system notifications it shows a strip in the app',
      (tester) async {
    final container = await pump(tester, shows: false);
    await send(tester, [_task('Jade')]);
    expect(find.text('Precisando de cuidado: Jade.'), findsOneWidget);

    // Its tooltip works even above the Navigator.
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byIcon(Icons.close)));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await mouse.removePointer();
    await tester.pumpAndSettle();

    // Done meanwhile.
    await send(tester, [_task('Jade', daysRelative: -5)]);
    expect(find.text('Precisando de cuidado: Jade.'), findsNothing);
    await end(tester, container);
  });

  testWidgets('the strip can be dismissed', (tester) async {
    final container = await pump(tester, shows: false);
    await send(tester, [for (var i = 0; i < 4; i++) _task('p$i')]);
    expect(find.text('4 plantas precisam de cuidado hoje.'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close), findsNothing);
    await end(tester, container);
  });
}
