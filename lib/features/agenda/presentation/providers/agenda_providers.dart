import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/diagnostics/app_log.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../plants/presentation/providers/plants_providers.dart';
import '../../../reminders/presentation/providers/reminders_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/agenda_postponements_store.dart';
import '../../domain/agenda_postponements.dart';
import '../../domain/agenda_task.dart';

part 'agenda_providers.g.dart';

/// Makes the scheduled notifications follow the postponements.
final agendaRescheduleProvider = Provider<Future<void> Function()>((ref) =>
    () async {
      if (!NotificationService.supportsScheduling) return;
      await ref.read(plantsRepositoryProvider).rescheduleNotifications();
    });

/// Tasks the user put off on this device.
class AgendaPostponementsNotifier extends Notifier<AgendaPostponements> {
  @override
  AgendaPostponements build() {
    final prefs = ref.watch(sharedPreferencesProvider).value;
    return prefs == null
        ? const AgendaPostponements()
        : AgendaPostponementsStore(prefs).load();
  }

  /// Puts [tasks] off by [days], counted from today for the late ones.
  void postpone(Iterable<AgendaTask> tasks, int days) =>
      _move(tasks, (_) => days);

  /// Leaves this round of [tasks] undone: each comes back after its usual
  /// interval.
  void skip(Iterable<AgendaTask> tasks) =>
      _move(tasks, (t) => t.intervalDays ?? 7);

  /// Puts [tasks] back on their schedule.
  void restore(Iterable<AgendaTask> tasks) => replace(AgendaPostponements(
      {...state.byTask}..removeWhere((k, _) => tasks.any((t) => t.key == k))));

  /// Also how a change is undone, with the state from before it.
  void replace(AgendaPostponements postponements) {
    state = postponements;
    unawaited(_saveAndReschedule(postponements));
  }

  Future<void> _saveAndReschedule(AgendaPostponements postponements) async {
    final reschedule = ref.read(agendaRescheduleProvider);
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      // The schedule reads them back from the preferences.
      await AgendaPostponementsStore(prefs).save(postponements);
      await reschedule();
    } catch (e, st) {
      AppLog.instance
          .write('Agenda', 'postponement not saved', error: e, stack: st);
    }
  }

  void _move(Iterable<AgendaTask> tasks, int Function(AgendaTask) days) =>
      replace(AgendaPostponements({
        ...state.byTask,
        for (final t in tasks)
          t.key: AgendaPostponement(
              until: t.dayAfter(days(t)), doneAt: t.doneAt),
      }));
}

final agendaPostponementsProvider =
    NotifierProvider<AgendaPostponementsNotifier, AgendaPostponements>(
        AgendaPostponementsNotifier.new);

/// Whether the agenda is laid out by location instead of by day.
class AgendaByLocationNotifier extends Notifier<bool> {
  static const _key = 'agenda_by_location';

  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).value?.getBool(_key) ?? false;

  void toggle() {
    state = !state;
    ref.read(sharedPreferencesProvider).value?.setBool(_key, state);
  }
}

final agendaByLocationProvider =
    NotifierProvider<AgendaByLocationNotifier, bool>(
        AgendaByLocationNotifier.new);

/// Pending tasks of all active plants. Rebuilds when plants (last watering,
/// last pesticide) or reminders/entries change, so actions taken from the
/// agenda drop their row right away.
@riverpod
Future<List<AgendaTask>> agendaTasks(Ref ref) async {
  final plants = ref.watch(plantsWithSpeciesProvider.future);
  final reminders = ref.watch(allRemindersProvider.future);
  final postponements = ref.watch(agendaPostponementsProvider);
  return buildAgendaTasks(
      plants: await plants,
      reminders: await reminders,
      postponements: postponements);
}

/// Number of overdue and due-today tasks, for the navigation badge.
@riverpod
int agendaDueCount(Ref ref) =>
    ref.watch(agendaTasksProvider).value?.where((t) => t.isDue).length ?? 0;
