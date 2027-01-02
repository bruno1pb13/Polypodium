import 'dart:async';

import 'package:timezone/timezone.dart' as tz;

import '../../features/plants/domain/plant_model.dart';
import '../diagnostics/app_log.dart';
import '../enums.dart';
import 'reminder_payload.dart';

/// One notification the schedule should hold: [kind] at [when], listing
/// [plants].
class ScheduledReminder {
  const ScheduledReminder({
    required this.kind,
    required this.id,
    required this.when,
    required this.plants,
    this.entryType,
  });

  final ReminderKind kind;
  final int id;
  final tz.TZDateTime when;
  final List<PlantModel> plants;

  /// Set only for [ReminderKind.care].
  final EntryType? entryType;
}

/// A notification already in the shade. [payload] is null on Android, which
/// doesn't report it.
typedef ShownReminder = ({int id, String? payload});

/// What the schedule needs from the notifications plugin.
abstract interface class ReminderGateway {
  /// Whether the OS lets the app set alarms for an exact minute (Android 12+
  /// asks for a permission, denied by default from Android 14 on).
  Future<bool> canScheduleExact();

  Future<Set<int>> pendingIds();

  Future<List<ShownReminder>> shown();

  /// Schedules [reminder], replacing the pending one with the same id.
  Future<void> schedule(ScheduledReminder reminder, {required bool exact});

  /// Drops the pending notification [id] and dismisses it if shown.
  Future<void> cancel(int id);

  Future<void> cancelAll();
}

/// Makes the OS schedule match [wanted]: what is no longer wanted is
/// cancelled, the rest is (re)scheduled over what was there, so there is no
/// moment without a schedule. A notification in the shade stays unless
/// [isStale] says that nothing in it is due anymore.
///
/// A reminder that can't be scheduled never takes the others with it.
Future<void> reconcileReminders(
  ReminderGateway gateway,
  List<ScheduledReminder> wanted, {
  required bool Function(ShownReminder shown) isStale,
}) async {
  // Before scheduling: cancel() also drops a pending one with the same id.
  try {
    for (final reminder in await gateway.shown()) {
      if (isStale(reminder)) await gateway.cancel(reminder.id);
    }
  } catch (e) {
    AppLog.instance
        .write('Notifications', 'shown reminders not checked', error: e);
  }

  try {
    final wantedIds = {for (final reminder in wanted) reminder.id};
    for (final id in (await gateway.pendingIds()).difference(wantedIds)) {
      await gateway.cancel(id);
    }
  } catch (e) {
    // Without knowing what is pending, starting over is the only way to be
    // sure no stale reminder fires.
    AppLog.instance
        .write('Notifications', 'pending reminders not listed', error: e);
    try {
      await gateway.cancelAll();
    } catch (e) {
      AppLog.instance.write('Notifications', 'cancelAll failed', error: e);
    }
  }
  if (wanted.isEmpty) return;

  var exact = false;
  try {
    exact = await gateway.canScheduleExact();
  } catch (e) {
    AppLog.instance.write('Notifications', 'exact alarms unknown', error: e);
  }
  for (final reminder in wanted) {
    try {
      await gateway.schedule(reminder, exact: exact);
    } catch (e) {
      AppLog.instance.write('Notifications',
          '${reminder.kind.name} reminder ${reminder.id} not scheduled',
          error: e);
      if (!exact) continue;
      // The permission can be revoked at any time: a few minutes late beats
      // never.
      try {
        await gateway.schedule(reminder, exact: false);
      } catch (_) {
        // Logged above.
      }
    }
  }
}

/// Runs one job at a time. Jobs arriving meanwhile collapse into the latest
/// one, which runs next: each rebuilds the whole schedule, so the ones in
/// between would only be undone.
class LatestJobRunner {
  bool _running = false;
  Future<void> Function()? _next;
  Completer<void>? _nextDone;

  /// Completes once [job], or a later one that replaced it, has run.
  Future<void> run(Future<void> Function() job) {
    if (_running) {
      _next = job;
      return (_nextDone ??= Completer<void>()).future;
    }
    _running = true;
    return _guarded(job);
  }

  Future<void> _guarded(Future<void> Function() job) async {
    try {
      await job();
    } finally {
      final next = _next;
      final done = _nextDone;
      _next = null;
      _nextDone = null;
      if (next == null) {
        _running = false;
      } else {
        done!.complete(_guarded(next));
      }
    }
  }
}
