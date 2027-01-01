import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/agenda/domain/agenda_task.dart';
import '../../features/agenda/presentation/providers/agenda_providers.dart';
import '../../features/settings/presentation/providers/settings_providers.dart';
import '../../features/workspaces/presentation/providers/workspace_providers.dart';
import '../l10n/l10n.dart';
import 'notification_service.dart';
import 'reminder_availability.dart';

part 'desktop_reminder_controller.g.dart';

/// Shows a system notification right away. Returns false where there is no
/// way to (Windows, a Linux session without a notification server).
typedef ShowDesktopNotification = Future<bool> Function(
    String title, String body);

@Riverpod(keepAlive: true)
ShowDesktopNotification showDesktopNotification(Ref ref) =>
    NotificationService.showDueCare;

/// Names up to three plants; beyond that, just how many.
String dueCareMessage(List<AgendaTask> due, AppLocalizations l10n) {
  final names = {
    for (final task in due) task.plant.plant.id: task.plant.plant.nickname,
  };
  return names.length <= 3
      ? l10n.dueCareNames(names.values.join(', '))
      : l10n.dueCareCount(names.length);
}

/// Reminders on Linux and Windows, where the OS can't be handed a schedule:
/// while the app is open, at the chosen time — or when it is opened or
/// resumed after it — the day's due care is shown once, as a system
/// notification or, without one, as the strip at the top of the app.
///
/// The state is the due care in that strip, or null. Listen to it to keep
/// it running.
@Riverpod(keepAlive: true)
class DesktopReminderController extends _$DesktopReminderController {
  /// Lets a burst of changes, and the sync that runs at startup, settle.
  static const _settle = Duration(seconds: 3);
  static const _tickInterval = Duration(minutes: 1);
  static const _shownKeyPrefix = 'desktop_reminder_shown.';

  bool _active = false;
  Timer? _pending;
  List<AgendaTask> _tasks = const [];

  @override
  List<AgendaTask>? build() {
    _active = false;
    _pending = null;
    _tasks = const [];
    if (ref.watch(reminderPermissionsProvider).delivery !=
            ReminderDelivery.whileOpen ||
        !ref.watch(notificationsEnabledNotifierProvider)) {
      return null;
    }
    _active = true;
    ref.watch(activeWorkspaceIdNotifierProvider);
    ref.watch(notificationTimeNotifierProvider);

    final agenda = ref.listen(agendaTasksProvider, (_, next) {
      // Loading states keep the previous workspace's tasks: skip them.
      if (next case AsyncData(:final value)) {
        _tasks = value;
        _refreshStrip();
        checkSoon();
      }
    });
    if (agenda.read() case AsyncData(:final value)) {
      _tasks = value;
      checkSoon();
    }
    // A one-shot timer to the chosen time would fire late after the
    // computer sleeps.
    final ticker = Timer.periodic(_tickInterval, (_) => _check());
    ref.onDispose(() {
      ticker.cancel();
      _pending?.cancel();
    });
    return null;
  }

  /// Checks in a moment, e.g. when the app is resumed.
  void checkSoon() {
    if (!_active) return;
    _pending?.cancel();
    _pending = Timer(_settle, _check);
  }

  void dismiss() => state = null;

  List<AgendaTask> get _due => [for (final t in _tasks) if (t.isDue) t];

  /// Care done meanwhile leaves the strip.
  void _refreshStrip() {
    if (state == null) return;
    final due = _due;
    state = due.isEmpty ? null : due;
  }

  Future<void> _check() async {
    final now = DateTime.now();
    final time = ref.read(notificationTimeNotifierProvider);
    if (now.hour * 60 + now.minute < time.hour * 60 + time.minute) return;
    final due = _due;
    if (due.isEmpty) return;

    final prefs = ref.read(sharedPreferencesProvider).requireValue;
    final key = '$_shownKeyPrefix${ref.read(activeWorkspaceIdNotifierProvider)}';
    final today = '${now.year}-${now.month}-${now.day}';
    if (prefs.getString(key) == today) return;
    // Cached at once: a second check can't show it again meanwhile.
    final saved = prefs.setString(key, today);

    final l10n = systemL10n();
    final shown = await ref.read(showDesktopNotificationProvider)(
        l10n.dueCareTitle, dueCareMessage(due, l10n));
    await saved;
    if (!shown && ref.mounted) state = due;
  }
}
