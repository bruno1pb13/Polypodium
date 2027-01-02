import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/notifications/notification_service.dart';
import 'package:polypodium/core/notifications/reminder_payload.dart';
import 'package:polypodium/core/notifications/reminder_scheduler.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/features/agenda/data/agenda_postponements_store.dart';
import 'package:polypodium/features/agenda/domain/agenda_postponements.dart';
import 'package:polypodium/features/plants/data/plants_repository.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/reminders/domain/reminder_model.dart';
import 'package:polypodium/features/species/data/species_repository.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Behaves like the Android plugin: an exact alarm without the permission
/// throws, and cancelling an id also dismisses it from the shade.
class _FakeGateway implements ReminderGateway {
  bool exactAllowed = true;

  /// What canScheduleExact answers, when the permission changed since.
  bool? exactReported;
  final pending = <int, (ScheduledReminder, bool exact)>{};
  final shade = <int, String?>{};
  final cancelled = <int>[];
  int cancelAlls = 0;
  Object? pendingError;
  final failingIds = <int>{};
  Completer<void>? hold;
  int schedules = 0;

  @override
  Future<bool> canScheduleExact() async => exactReported ?? exactAllowed;

  @override
  Future<Set<int>> pendingIds() async {
    await hold?.future;
    if (pendingError case final error?) throw error;
    return pending.keys.toSet();
  }

  @override
  Future<List<ShownReminder>> shown() async =>
      [for (final e in shade.entries) (id: e.key, payload: e.value)];

  @override
  Future<void> schedule(ScheduledReminder reminder,
      {required bool exact}) async {
    schedules++;
    if (exact && !exactAllowed) {
      throw PlatformException(code: 'exact_alarms_not_permitted');
    }
    if (failingIds.contains(reminder.id)) throw StateError('broken');
    pending[reminder.id] = (reminder, exact);
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    pending.remove(id);
    shade.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAlls++;
    pending.clear();
    shade.clear();
  }

  List<String> get names => [
        for (final (reminder, _) in pending.values)
          for (final plant in reminder.plants) plant.nickname,
      ]..sort();
}

/// The service on top of a fake plugin.
class _Service implements INotificationService {
  _Service(this.gateway);
  final ReminderGateway gateway;

  @override
  Future<void> rescheduleAll(List<PlantWithSpecies> plants,
          {List<PlantReminder> reminders = const []}) =>
      NotificationService.applySchedule(gateway, plants, reminders: reminders);
}

void main() {
  final now = DateTime.now();
  final species = SpeciesModel(
    id: 's1',
    popularName: 'Basil',
    scientificName: 'Ocimum basilicum',
    recommendedSoilIds: const [],
    defaultIrrigationFrequencyDays: null,
    createdAt: now,
  );

  PlantWithSpecies plant(String id, {int daysAgo = 0, int every = 5}) =>
      PlantWithSpecies(
        species: species,
        plant: PlantModel(
          id: id,
          speciesId: 's1',
          nickname: id,
          soilId: 'x',
          acquisitionDate: now,
          createdAt: now,
          lastIrrigatedAt: now.subtract(Duration(days: daysAgo)),
          irrigationFrequencyDays: every,
        ),
      );

  late _FakeGateway gateway;

  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC'));
  });
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    gateway = _FakeGateway();
  });

  test('without the exact alarm permission reminders are inexact', () async {
    gateway.exactAllowed = false;
    await NotificationService.applySchedule(gateway, [plant('a')]);
    expect(gateway.names, ['a']);
    expect(gateway.pending.values.single.$2, isFalse);
  });

  test('a permission revoked meanwhile falls back to inexact', () async {
    gateway
      ..exactAllowed = false
      ..exactReported = true;
    await NotificationService.applySchedule(gateway, [plant('a')]);
    expect(gateway.names, ['a']);
  });

  test('one reminder that fails leaves the others scheduled', () async {
    await NotificationService.applySchedule(gateway, [plant('a')]);
    gateway
      ..failingIds.add(gateway.pending.keys.single)
      ..pending.clear();
    await NotificationService.applySchedule(
        gateway, [plant('a'), plant('b', every: 9)]);
    expect(gateway.names, ['b']);
  });

  test('a plugin that always fails does not fail saving a plant', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await SpeciesRepository(db).save(species);
    final repo = PlantsRepository(db, _Service(_BrokenGateway()));
    await repo.save(plant('a').plant);
    expect(await repo.irrigate('a'), isNotNull);
  });

  test('only what is no longer due is cancelled', () async {
    await NotificationService.applySchedule(
        gateway, [plant('a'), plant('b', every: 9)]);
    final gone = gateway.pending.entries
        .firstWhere((e) => e.value.$1.plants.single.nickname == 'b')
        .key;

    await NotificationService.applySchedule(gateway, [plant('a')]);
    expect(gateway.cancelled, [gone]);
    expect(gateway.cancelAlls, 0);
    expect(gateway.names, ['a']);
  });

  test('turning reminders off cancels everything', () async {
    await NotificationService.applySchedule(gateway, [plant('a')]);
    gateway.shade[20200101] = null;
    await NotificationService.applySchedule(gateway, [plant('a')],
        enabled: false);
    expect(gateway.pending, isEmpty);
    expect(gateway.shade, isEmpty);
  });

  test('an unreadable schedule is rebuilt from scratch', () async {
    gateway.pendingError = StateError('corrupt');
    await NotificationService.applySchedule(gateway, [plant('a')]);
    expect(gateway.cancelAlls, 1);
    expect(gateway.names, ['a']);
  });

  group('a notification in the shade', () {
    final payload = const ReminderPayload(ReminderKind.irrigation, ['a', 'b'])
        .encode();

    test('stays while a plant in it still needs water', () async {
      gateway.shade.addAll({20200101: null, 20200102: payload});
      await NotificationService.applySchedule(
          gateway, [plant('a', daysAgo: 6), plant('b')]);
      expect(gateway.shade.keys, [20200101, 20200102]);
      expect(gateway.names, ['a', 'b']);
    });

    test('goes once every plant in it was watered', () async {
      gateway.shade.addAll({20200101: null, 20200102: payload});
      await NotificationService.applySchedule(
          gateway, [plant('a'), plant('b')]);
      expect(gateway.shade, isEmpty);
    });
  });

  test('a snooze keeps its id across reschedules and goes when watered',
      () async {
    await NotificationService.snoozeReminder(
        const ReminderPayload(ReminderKind.irrigation, ['a']));
    await NotificationService.applySchedule(gateway, [plant('a', daysAgo: 6)]);
    expect(gateway.names, ['a', 'a'], reason: 'the daily one and the snooze');
    final ids = gateway.pending.keys.toSet();

    await NotificationService.applySchedule(gateway, [plant('a', daysAgo: 6)]);
    expect(gateway.pending.keys.toSet(), ids);
    expect(gateway.cancelled, isEmpty);

    await NotificationService.applySchedule(gateway, [plant('a')]);
    expect(gateway.names, ['a']);
  });

  group('a task put off in the agenda', () {
    final today = DateTime(now.year, now.month, now.day);
    final inFourDays = DateTime(today.year, today.month, today.day + 4);

    Future<void> putOff(PlantWithSpecies p) async =>
        AgendaPostponementsStore(await SharedPreferences.getInstance())
            .save(AgendaPostponements({
          '${p.plant.id}-irrigation-irrigation': AgendaPostponement(
              until: inFourDays, doneAt: p.plant.lastIrrigatedAt),
        }));

    test('is reminded of on its new day', () async {
      final late = plant('a', daysAgo: 6);
      await putOff(late);
      await NotificationService.applySchedule(gateway, [late]);

      final when = gateway.pending.values.single.$1.when;
      expect((when.year, when.month, when.day),
          (inFourDays.year, inFourDays.month, inFourDays.day));
    });

    test('loses its snooze and its notification in the shade', () async {
      final late = plant('a', daysAgo: 6);
      await NotificationService.snoozeReminder(
          const ReminderPayload(ReminderKind.irrigation, ['a']));
      gateway.shade[20200101] = null;
      await putOff(late);
      await NotificationService.applySchedule(gateway, [late]);

      expect(gateway.names, ['a'], reason: 'only the one in four days');
      expect(gateway.shade, isEmpty);
    });

    test('follows its schedule again once watered', () async {
      await putOff(plant('a', daysAgo: 6));
      await NotificationService.applySchedule(gateway, [plant('a', every: 2)]);
      final when = gateway.pending.values.single.$1.when;
      expect(when.isBefore(inFourDays), isTrue);
    });

    test('moves pesticide and care reminders too', () {
      final treated = now.subtract(const Duration(days: 9));
      final p = PlantWithSpecies(
        species: species,
        plant: plant('a').plant.copyWith(
            lastPesticideAppliedAt: treated, pesticideReapplicationDays: 7),
      );
      final care = PlantReminder(
        plant: p.plant,
        status: ReminderStatus(
          reminder: ReminderModel(
            id: 'r',
            plantId: 'a',
            entryType: EntryType.fertilizer,
            intervalDays: 3,
            createdAt: treated,
          ),
          lastDoneAt: treated,
        ),
      );
      final postponements = AgendaPostponements({
        'a-pesticide-pesticide':
            AgendaPostponement(until: inFourDays, doneAt: treated),
        'a-care-fertilizer':
            AgendaPostponement(until: inFourDays, doneAt: treated),
      });
      expect(
          NotificationService.groupPlantsByPesticideDueDate([p], now,
                  postponements: postponements)
              .keys,
          [inFourDays]);
      expect(
          NotificationService.groupRemindersByDueDate([care], now,
                  postponements: postponements)
              .keys
              .single
              .date,
          inFourDays);
    });
  });

  test('overlapping reschedules run one at a time, ending at the latest',
      () async {
    gateway.hold = Completer<void>();
    final calls = [
      for (final name in ['a', 'b', 'c', 'd'])
        NotificationService.applySchedule(gateway, [plant(name)]),
    ];
    await Future<void>.delayed(const Duration(milliseconds: 20));
    gateway.hold!.complete();
    await Future.wait(calls);
    expect(gateway.names, ['d']);
    expect(gateway.schedules, 2, reason: 'b and c were skipped');
  });
}

class _BrokenGateway implements ReminderGateway {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw PlatformException(code: 'exact_alarms_not_permitted');
}
