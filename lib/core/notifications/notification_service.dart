import 'dart:io';
import 'dart:ui' show DartPluginRegistrant;

import 'package:dbus/dbus.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../diagnostics/app_log.dart';
import '../enums.dart';
import '../storage/photo_storage.dart';
import '../../features/agenda/data/agenda_postponements_store.dart';
import '../../features/agenda/data/home_widget_service.dart';
import '../../features/agenda/domain/agenda_postponements.dart';
import '../../features/agenda/domain/agenda_task.dart';
import '../../features/entries/data/entries_repository.dart';
import '../../features/entries/domain/entry_model.dart';
import '../../features/plants/data/plants_repository.dart';
import '../../features/plants/domain/plant_model.dart';
import '../../features/reminders/domain/reminder_model.dart';
import '../../features/workspaces/data/workspace_repository.dart';
import '../../features/workspaces/domain/workspace_model.dart';
import '../../features/workspaces/domain/workspace_paths.dart';
import '../l10n/l10n.dart';
import 'linux_notification_init.dart';
import 'reminder_payload.dart';
import 'reminder_scheduler.dart';

/// Runs in a background isolate when a notification action button that
/// doesn't open the app ("Watered", "Remind in 3 h") is tapped — the plugin
/// starts a headless engine for it, even if the app is in the foreground.
@pragma('vm:entry-point')
void onBackgroundNotificationResponse(NotificationResponse response) {
  NotificationService._handleBackgroundResponse(response);
}

abstract interface class INotificationService {
  /// Rebuilds the whole reminder schedule from [plants] — the full set of
  /// active plants — and [reminders], their enabled recurring care
  /// reminders. Anything previously scheduled that is no longer due
  /// (watered meanwhile, deleted, archived, disabled) is cancelled.
  Future<void> rescheduleAll(List<PlantWithSpecies> plants,
      {List<PlantReminder> reminders = const []});
}

class NotificationService implements INotificationService {
  const NotificationService();

  static const irrigationCheckTask = 'irrigation-check';
  static const _channelId = 'polypodium_irrigation';
  static const _pesticideChannelId = 'polypodium_defensivo';
  static const _careChannelId = 'polypodium_care';

  /// Groups every irrigation reminder in the notification shade (Android
  /// bundles by groupKey; iOS threads by threadIdentifier).
  static const _groupKey = 'polypodium_irrigation_group';
  static const _pesticideGroupKey = 'polypodium_defensivo_group';
  static const _careGroupKey = 'polypodium_care_group';

  /// Notification ids are namespaced by "kind" (added to the date-based id)
  /// so an irrigation reminder and a pesticide reminder due on the same
  /// calendar date never collide/overwrite each other.
  static const _pesticideIdOffset = 1000000000;

  /// Recurring care reminders use [_careIdOffset] + entry type index ×
  /// 1 000 000 + days since 1970-01-01 of the due date. Days stay below
  /// 1 000 000 until the year 4707 and EntryType has ~10 values, so these
  /// ids live in [500 000 000, 600 000 000): above every irrigation id
  /// (yyyymmdd < 100 000 000) and below the pesticide ones.
  static const _careIdOffset = 500000000;
  static const _careIdTypeStride = 1000000;

  /// Snoozed reminders use [_snoozeIdOffset] + the second they fire at,
  /// modulo [_snoozeIdRange]: above every date-based id, below 2^31 (the
  /// platform limit), and the same on every reschedule.
  static const _snoozeIdOffset = 1500000000;
  static const _snoozeIdRange = 600000000;

  /// Darwin category ids, which select the action buttons shown on iOS/macOS.
  static const _irrigationCategoryId = 'irrigation';
  static const _pesticideCategoryId = 'pesticide';
  static const _careCategoryId = 'care';

  /// SharedPreferences keys — shared with SettingsRepository, which cannot be
  /// imported here (it depends on this service).
  static const _enabledKey = 'notifications_enabled';
  static const _timeKey = 'notification_time_minutes';
  static const defaultTimeMinutes = 9 * 60;

  static final _plugin = FlutterLocalNotificationsPlugin();

  /// Localizations resolved from the device locale — notifications are also
  /// built from background isolates, where no [BuildContext] exists.
  static AppLocalizations get _l10n => systemL10n();

  /// [onResponse] handles notification taps (and action buttons that open
  /// the app) in the UI isolate; the other actions go to
  /// [onBackgroundNotificationResponse].
  static Future<void> initialize({
    DidReceiveNotificationResponseCallback? onResponse,
    @visibleForTesting DBusClient? linuxSession,
  }) {
    final running =
        _initialize(onResponse: onResponse, linuxSession: linuxSession);
    // Whoever reschedules meanwhile waits for it, and goes on if it fails.
    void done([Object? _]) => _initializing = null;
    _initializing = running.then(done, onError: done);
    return running;
  }

  static Future<void>? _initializing;

  static Future<void> _initialize({
    DidReceiveNotificationResponseCallback? onResponse,
    DBusClient? linuxSession,
  }) async {
    await _initTimezone();
    if (Platform.isLinux) {
      await initializeLinuxNotifications(() async {
        await _initializePlugin(onResponse: onResponse);
        _linuxReady = true;
      }, client: linuxSession);
    } else {
      await _initializePlugin(onResponse: onResponse);
    }

    if (Platform.isAndroid) {
      final androidPlugin = _android;
      await androidPlugin?.createNotificationChannel(
        AndroidNotificationChannel(
          _channelId,
          _l10n.irrigationChannelName,
          importance: Importance.defaultImportance,
        ),
      );
      await androidPlugin?.createNotificationChannel(
        AndroidNotificationChannel(
          _pesticideChannelId,
          _l10n.pesticideChannelName,
          importance: Importance.defaultImportance,
        ),
      );
      await androidPlugin?.createNotificationChannel(
        AndroidNotificationChannel(
          _careChannelId,
          _l10n.careChannelName,
          description: _l10n.careChannelDescription,
          importance: Importance.defaultImportance,
        ),
      );
    }
  }

  static Future<void> _initializePlugin({
    DidReceiveNotificationResponseCallback? onResponse,
  }) async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    final l10n = _l10n;
    final watered = DarwinNotificationAction.plain(
        ReminderAction.water, l10n.notificationActionWatered);
    final snooze = DarwinNotificationAction.plain(
        ReminderAction.snooze, l10n.notificationActionSnooze);
    // Permissions are NOT requested here — the user opts in from the
    // onboarding or the settings screen (see [requestPermissions]).
    final darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      notificationCategories: [
        DarwinNotificationCategory(_irrigationCategoryId,
            actions: [watered, snooze]),
        DarwinNotificationCategory(_pesticideCategoryId, actions: [snooze]),
        DarwinNotificationCategory(_careCategoryId, actions: [snooze]),
      ],
    );
    const linux = LinuxInitializationSettings(
      defaultActionName: 'Open',
    );

    await _plugin.initialize(
      InitializationSettings(
          android: android, iOS: darwin, macOS: darwin, linux: linux),
      onDidReceiveNotificationResponse: onResponse,
      onDidReceiveBackgroundNotificationResponse:
          onBackgroundNotificationResponse,
    );
  }

  /// The tap that launched the app from a terminated state, if any — it
  /// never reaches the onResponse callback given to [initialize].
  static Future<NotificationResponse?> launchResponse() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details == null || !details.didNotificationLaunchApp) return null;
      return details.notificationResponse;
    } catch (_) {
      // Not implemented on every desktop platform.
      return null;
    }
  }

  /// Loads the timezone database and sets the device zone as tz.local, which
  /// zonedSchedule() relies on. Needed once per isolate.
  static Future<void> _initTimezone() async {
    tz_data.initializeTimeZones();
    try {
      final timezoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneName.identifier));
    } catch (e) {
      AppLog.instance
          .write('Notifications', 'time zone unknown, using UTC', error: e);
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  /// Payload of the desktop reminder: a tap opens the agenda.
  static const agendaPayload = 'agenda';
  static const _dueCareId = 1;

  /// Set once the Linux plugin is talking to the session's D-Bus.
  static bool _linuxReady = false;

  /// Shows the day's due care right now; see DesktopReminderController.
  /// Returns false when it can't be shown: on Windows, which the plugin
  /// doesn't support, or on Linux without a notification server.
  static Future<bool> showDueCare(String title, String body) async {
    if (!Platform.isLinux) return false;
    await _initializing;
    if (!_linuxReady) return false;
    try {
      await _plugin.show(_dueCareId, title, body,
          const NotificationDetails(linux: LinuxNotificationDetails()),
          payload: agendaPayload);
      return true;
    } catch (e) {
      AppLog.instance
          .write('Notifications', 'due care not shown', error: e);
      return false;
    }
  }

  /// Asks the OS for notification permissions. Call only after an explicit
  /// user gesture (onboarding opt-in or the settings toggle).
  ///
  /// Returns whether scheduled reminders are allowed afterwards: always
  /// false on Linux and Windows, which can't schedule any (see
  /// ReminderAvailability for the whole picture).
  static Future<bool> requestPermissions() async {
    try {
      await _initializing;
      if (Platform.isAndroid) {
        return await _android?.requestNotificationsPermission() ?? false;
      }
      if (Platform.isIOS) {
        return await _ios?.requestPermissions(
                alert: true, badge: true, sound: true) ??
            false;
      }
      if (Platform.isMacOS) {
        return await _macOS?.requestPermissions(
                alert: true, badge: true, sound: true) ??
            false;
      }
    } catch (e) {
      // E.g. a request already in progress (a double tap).
      AppLog.instance
          .write('Notifications', 'permission request failed', error: e);
      return hasPermission();
    }
    return false;
  }

  /// Whether the OS shows this app's notifications, without asking anything.
  /// False on Linux and Windows, like [requestPermissions].
  static Future<bool> hasPermission() async {
    try {
      await _initializing;
      if (Platform.isAndroid) {
        return await _android?.areNotificationsEnabled() ?? false;
      }
      if (Platform.isIOS) {
        return (await _ios?.checkPermissions())?.isEnabled ?? false;
      }
      if (Platform.isMacOS) {
        return (await _macOS?.checkPermissions())?.isEnabled ?? false;
      }
    } catch (e) {
      AppLog.instance.write('Notifications', 'permission unknown', error: e);
    }
    return false;
  }

  /// Whether reminders can fire at the exact minute. Only Android ever says
  /// no; they are then scheduled as inexact alarms.
  static Future<bool> canScheduleExact() async {
    if (!Platform.isAndroid) return true;
    try {
      return await _android?.canScheduleExactNotifications() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Opens Android's "Alarms & reminders" page for this app.
  static Future<void> requestExactPermission() async {
    if (!Platform.isAndroid) return;
    try {
      await _android?.requestExactAlarmsPermission();
    } catch (e) {
      AppLog.instance
          .write('Notifications', 'exact alarm request failed', error: e);
    }
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  static IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
  static MacOSFlutterLocalNotificationsPlugin? get _macOS =>
      _plugin.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();

  // INotificationService --------------------------------------------------

  @override
  Future<void> rescheduleAll(List<PlantWithSpecies> plants,
          {List<PlantReminder> reminders = const []}) =>
      rescheduleAllNotifications(plants, reminders: reminders);

  // Static API ------------------------------------------------------------

  static final _rescheduling = LatestJobRunner();

  /// Makes the schedule match the plants: one notification per due date
  /// (and, for care [reminders], per entry type), listing all plants due
  /// that day. What is no longer due is cancelled — a plant watered or
  /// deleted on another device (applied locally by a sync pull) loses its
  /// stale reminder here instead of firing it later.
  ///
  /// Runs after almost every write, so it never throws: a data write must
  /// not fail over its reminder. Overlapping calls collapse into the latest.
  ///
  /// [enabled] overrides the persisted setting when the caller already knows
  /// it (e.g. the settings toggle mid-write); when null it is read from
  /// SharedPreferences.
  static Future<void> rescheduleAllNotifications(
    List<PlantWithSpecies> plants, {
    List<PlantReminder> reminders = const [],
    bool? enabled,
  }) async {
    // flutter_local_notifications only implements scheduling on
    // Android, iOS and macOS; calling zonedSchedule()/cancelAll() elsewhere
    // throws UnimplementedError.
    if (!supportsScheduling) return;
    await applySchedule(const _PluginReminderGateway(), plants,
        reminders: reminders, enabled: enabled);
  }

  /// Whether the OS shows reminders on its own, with the app closed.
  static bool get supportsScheduling =>
      Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

  /// [rescheduleAllNotifications] against any [gateway].
  @visibleForTesting
  static Future<void> applySchedule(
    ReminderGateway gateway,
    List<PlantWithSpecies> plants, {
    List<PlantReminder> reminders = const [],
    bool? enabled,
  }) async {
    try {
      await _rescheduling.run(() async {
        // The startup initialisation runs after the first frame.
        await _initializing;
        await _reschedule(gateway, plants, reminders, enabled);
      });
    } catch (e, st) {
      AppLog.instance
          .write('Notifications', 'reschedule failed', error: e, stack: st);
    }
  }

  static Future<void> _reschedule(
    ReminderGateway gateway,
    List<PlantWithSpecies> plants,
    List<PlantReminder> reminders,
    bool? enabled,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    // SharedPreferences caches per isolate, and snoozes are written from the
    // notification-action isolate.
    await prefs.reload();
    final isEnabled = enabled ?? (prefs.getBool(_enabledKey) ?? true);
    final now = tz.TZDateTime.now(tz.local);
    final postponements = AgendaPostponementsStore(prefs).load();

    final byId = {for (final item in plants) item.plant.id: item};
    final careDue = {
      for (final r in reminders)
        if (r.plant.isActive &&
            r.status.reminder.enabled &&
            r.status.isDue(now.toLocal()) &&
            !postponements.isPutOff(_careKey(r), r.status.lastDoneAt, now))
          (r.plant.id, r.entryType): r.plant,
    };
    PlantModel? stillDue(ReminderKind kind, EntryType? type, String id) =>
        switch (kind) {
          ReminderKind.irrigation
              when (byId[id]?.needsWatering ?? false) &&
                  !postponements.isPutOff(_irrigationKey(id),
                      byId[id]!.plant.lastIrrigatedAt, now) =>
            byId[id]!.plant,
          ReminderKind.pesticide
              when (byId[id]?.needsPesticideReapplication ?? false) &&
                  !postponements.isPutOff(_pesticideKey(id),
                      byId[id]!.plant.lastPesticideAppliedAt, now) =>
            byId[id]!.plant,
          ReminderKind.care => careDue[(id, type)],
          _ => null,
        };

    await reconcileReminders(
      gateway,
      !isEnabled
          ? const []
          : [
              ..._plannedReminders(plants, reminders, postponements, now,
                  timeMinutes: prefs.getInt(_timeKey) ?? defaultTimeMinutes),
              ...await _snoozedReminders(
                  ReminderSnoozeStore(prefs), now, stillDue),
            ],
      isStale: (shown) {
        if (!isEnabled) return true;
        final payload = ReminderPayload.decode(shown.payload);
        if (payload != null) {
          return payload.plantIds.every(
              (id) => stillDue(payload.kind, payload.entryType, id) == null);
        }
        // Android doesn't say which plants it listed: only when nothing of
        // that kind is due it surely is stale.
        final kind = _kindOfId(shown.id);
        return kind != null &&
            switch (kind) {
              ReminderKind.care => careDue.isEmpty,
              _ => byId.keys.every((id) => stillDue(kind, null, id) == null),
            };
      },
    );
  }

  /// The reminders due from [now] on, one per date and kind (and entry type).
  static List<ScheduledReminder> _plannedReminders(
    List<PlantWithSpecies> plants,
    List<PlantReminder> reminders,
    AgendaPostponements postponements,
    tz.TZDateTime now, {
    required int timeMinutes,
  }) {
    final hour = timeMinutes ~/ 60;
    final minute = timeMinutes % 60;
    tz.TZDateTime at(DateTime date) =>
        tz.TZDateTime(tz.local, date.year, date.month, date.day, hour, minute);

    return [
      for (final MapEntry(key: date, value: due) in groupPlantsByDueDate(
              plants, now.toLocal(),
              hour: hour, minute: minute, postponements: postponements)
          .entries)
        ScheduledReminder(
          kind: ReminderKind.irrigation,
          id: _dateNotificationId(date),
          when: at(date),
          plants: due,
        ),
      for (final MapEntry(key: date, value: due)
          in groupPlantsByPesticideDueDate(plants, now.toLocal(),
                  hour: hour, minute: minute, postponements: postponements)
              .entries)
        ScheduledReminder(
          kind: ReminderKind.pesticide,
          id: _dateNotificationId(date, kindOffset: _pesticideIdOffset),
          when: at(date),
          plants: due,
        ),
      for (final MapEntry(key: (:date, :type), value: due)
          in groupRemindersByDueDate(reminders, now.toLocal(),
                  hour: hour, minute: minute, postponements: postponements)
              .entries)
        ScheduledReminder(
          kind: ReminderKind.care,
          id: careNotificationId(date, type),
          when: at(date),
          plants: due,
          entryType: type,
        ),
    ];
  }

  /// Snoozed reminders, narrowed to the plants that still need it — one
  /// watered, archived or deleted meanwhile drops out, and an empty one is
  /// skipped.
  static Future<List<ScheduledReminder>> _snoozedReminders(
    ReminderSnoozeStore store,
    tz.TZDateTime now,
    PlantModel? Function(ReminderKind kind, EntryType? type, String id)
        stillDue,
  ) async {
    final result = <ScheduledReminder>[];
    final ids = <int>{};
    for (final snooze in await store.loadPending(now.toLocal())) {
      final due = [
        for (final id in snooze.plantIds)
          if (stillDue(snooze.kind, snooze.entryType, id) case final plant?)
            plant,
      ];
      if (due.isEmpty) continue;
      var id = snooze.at.millisecondsSinceEpoch ~/ 1000 % _snoozeIdRange;
      while (!ids.add(id)) {
        id = (id + 1) % _snoozeIdRange;
      }
      result.add(ScheduledReminder(
        kind: snooze.kind,
        id: _snoozeIdOffset + id,
        when: tz.TZDateTime.from(snooze.at, tz.local),
        plants: due,
        entryType: snooze.entryType,
      ));
    }
    return result;
  }

  /// The kind [id] was made for; null for a snooze, which can be any.
  static ReminderKind? _kindOfId(int id) => switch (id) {
        < _careIdOffset => ReminderKind.irrigation,
        < _pesticideIdOffset => ReminderKind.care,
        < _snoozeIdOffset => ReminderKind.pesticide,
        _ => null,
      };

  /// Schedules one reminder of [kind] listing [plants], with the action
  /// buttons of that kind and a payload naming the plants. [entryType] is
  /// required for (and only for) [ReminderKind.care].
  static Future<void> _schedule(
    ReminderKind kind,
    int id,
    tz.TZDateTime when,
    List<PlantModel> plants, {
    EntryType? entryType,
    required bool exact,
  }) async {
    final l10n = _l10n;
    final nicknames = [for (final plant in plants) plant.nickname];
    final count = nicknames.length;
    final names = nicknames.join(', ');
    // Up to 2 plants the names fit comfortably; beyond that just the count.
    final body = switch ((kind, count)) {
      (ReminderKind.irrigation, 1) =>
        l10n.irrigationNotificationBody(nicknames.single),
      (ReminderKind.irrigation, 2) =>
        l10n.irrigationNotificationBodyMany(count, names),
      (ReminderKind.irrigation, _) =>
        l10n.irrigationNotificationBodyCount(count),
      (ReminderKind.pesticide, 1) =>
        l10n.pesticideNotificationBody(nicknames.single),
      (ReminderKind.pesticide, 2) =>
        l10n.pesticideNotificationBodyMany(count, names),
      (ReminderKind.pesticide, _) =>
        l10n.pesticideNotificationBodyCount(count),
      (ReminderKind.care, 1) => l10n.careNotificationBody(nicknames.single),
      (ReminderKind.care, 2) => l10n.careNotificationBodyMany(count, names),
      (ReminderKind.care, _) => l10n.careNotificationBodyCount(count),
    };
    final title = switch (kind) {
      ReminderKind.irrigation => l10n.irrigationNotificationTitle,
      ReminderKind.pesticide => l10n.pesticideNotificationTitle,
      ReminderKind.care =>
        l10n.careNotificationTitle(entryType!.label(l10n), entryType.emoji),
    };
    final (channelId, channelName, channelDescription, groupKey, categoryId) =
        switch (kind) {
      ReminderKind.irrigation => (
          _channelId,
          l10n.irrigationChannelName,
          l10n.irrigationChannelDescription,
          _groupKey,
          _irrigationCategoryId,
        ),
      ReminderKind.pesticide => (
          _pesticideChannelId,
          l10n.pesticideChannelName,
          l10n.pesticideChannelDescription,
          _pesticideGroupKey,
          _pesticideCategoryId,
        ),
      ReminderKind.care => (
          _careChannelId,
          l10n.careChannelName,
          l10n.careChannelDescription,
          _careGroupKey,
          _careCategoryId,
        ),
    };

    // Neither action opens the app: they run in
    // onBackgroundNotificationResponse.
    final snooze = AndroidNotificationAction(
        ReminderAction.snooze, l10n.notificationActionSnooze,
        showsUserInterface: false, cancelNotification: true);
    final actions = [
      if (kind == ReminderKind.irrigation)
        AndroidNotificationAction(
            ReminderAction.water, l10n.notificationActionWatered,
            showsUserInterface: false, cancelNotification: true),
      snooze,
    ];

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          groupKey: groupKey,
          // Long plant lists stay readable when the user expands the card.
          styleInformation: BigTextStyleInformation(body),
          actions: actions,
        ),
        iOS: DarwinNotificationDetails(
          threadIdentifier: channelId,
          categoryIdentifier: categoryId,
        ),
      ),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: ReminderPayload(kind, [for (final plant in plants) plant.id],
              entryType: entryType)
          .encode(),
      // No matchDateTimeComponents — one-shot; the schedule is rebuilt after
      // every irrigation/save/delete/sync pull and by the 12 h background
      // check.
    );
  }

  /// Called from the WorkManager background isolate every 12 h to recover
  /// notifications lost after a device reboot.
  /// [beforeReschedule] runs first against the same database (the
  /// background sync pass); its failures never prevent the reschedule.
  static Future<void> checkAndRescheduleAll({
    Future<void> Function(AppDatabase db, Workspace? workspace)?
        beforeReschedule,
  }) async {
    await AppLog.instance.init();

    await _initTimezone();
    // Re-initialise the plugin inside the background isolate
    await _initializePlugin();

    final active = await _openActiveDatabase();
    if (active == null) return;
    try {
      if (beforeReschedule != null) {
        try {
          await beforeReschedule(active.db, active.workspace);
        } catch (e) {
          AppLog.instance
              .write('Notifications', 'pre-reschedule step failed', error: e);
        }
      }
      await PlantsRepository(active.db, const NotificationService())
          .rescheduleNotifications();
      // Also keeps the home-screen widget current when the app isn't opened.
      await _publishHomeWidget(active.db);
    } finally {
      await active.db.close();
    }
  }

  /// Handles "Watered" / "Remind in 3 h" from a background isolate, with no
  /// Riverpod: writes go straight to the active workspace's database. The
  /// UI isolate's Drift streams don't see them; the app refreshes its
  /// queries when resumed. Synced on the next sync pass (in the app or the
  /// WorkManager task).
  static Future<void> _handleBackgroundResponse(
      NotificationResponse response) async {
    final action = response.actionId;
    final payload = ReminderPayload.decode(response.payload);
    if (payload == null || payload.plantIds.isEmpty) return;
    if (action != ReminderAction.water && action != ReminderAction.snooze) {
      return;
    }

    try {
      DartPluginRegistrant.ensureInitialized();
      await _initTimezone();
      // iOS keeps the plugin's state from the UI engine; re-initialising
      // there would only re-register the categories.
      if (Platform.isAndroid) await _initializePlugin();

      final active = await _openActiveDatabase();
      if (active == null) return;
      try {
        final plantsRepo =
            PlantsRepository(active.db, const NotificationService());
        if (action == ReminderAction.water) {
          await recordWatered(active.db, active.workspace, payload.plantIds);
        } else {
          await snoozeReminder(payload);
        }
        await plantsRepo.rescheduleNotifications();
        await _publishHomeWidget(active.db);
      } finally {
        await active.db.close();
      }
    } catch (e, st) {
      await AppLog.instance.init();
      AppLog.instance.write('Notifications', 'action $action failed',
          error: e, stack: st);
    }
  }

  /// Handles a home-screen widget action in the widget's background
  /// isolate: "Watered" on [waterPlantIds], if any, then a fresh widget
  /// snapshot (all a stale-day refresh asks for).
  static Future<void> handleWidgetAction(
      {List<String> waterPlantIds = const []}) async {
    try {
      DartPluginRegistrant.ensureInitialized();
      final active = await _openActiveDatabase();
      if (active == null) return;
      try {
        if (waterPlantIds.isNotEmpty) {
          await _initTimezone();
          await _initializePlugin();
          await recordWatered(active.db, active.workspace, waterPlantIds);
          await PlantsRepository(active.db, const NotificationService())
              .rescheduleNotifications();
        }
        await _publishHomeWidget(active.db);
      } finally {
        await active.db.close();
      }
    } catch (e, st) {
      await AppLog.instance.init();
      AppLog.instance.write('Notifications', 'widget action failed',
          error: e, stack: st);
    }
  }

  /// Never fails the background task that calls it.
  static Future<void> _publishHomeWidget(AppDatabase db) async {
    if (!Platform.isAndroid) return;
    try {
      await publishHomeWidgetFromDatabase(db);
    } catch (e) {
      AppLog.instance
          .write('Notifications', 'home widget refresh failed', error: e);
    }
  }

  /// The "Watered" action's writes: an irrigation entry per plant still
  /// active, refreshing each plant's irrigation status.
  @visibleForTesting
  static Future<void> recordWatered(
      AppDatabase db, Workspace? workspace, List<String> plantIds) async {
    final plantsRepo = PlantsRepository(db, const NotificationService());
    final entriesRepo = EntriesRepository(
      db,
      workspace == null
          ? PhotoStorage()
          : PhotoStorage(baseDirName: photoDirNameFor(workspace)),
    );
    // Skip plants deleted or archived since the notification was scheduled.
    final existing = {
      for (final plant in await plantsRepo.getAll())
        if (plant.isActive) plant.id
    };
    final now = DateTime.now();
    for (final plantId in plantIds.where(existing.contains)) {
      await entriesRepo.create(EntryModel(
        id: const Uuid().v4(),
        plantId: plantId,
        date: now,
        type: EntryType.irrigation,
        createdAt: now,
      ));
      await plantsRepo.refreshPlantStatus(plantId, reschedule: false);
    }
  }

  /// Persists a snooze of [payload]'s reminder; it is scheduled by the next
  /// [rescheduleAllNotifications], which the caller must trigger.
  static Future<void> snoozeReminder(ReminderPayload payload) async {
    final prefs = await SharedPreferences.getInstance();
    // Don't overwrite snoozes saved by another isolate with a stale cache.
    await prefs.reload();
    await ReminderSnoozeStore(prefs).add(ReminderSnooze(
      payload.kind,
      payload.plantIds,
      DateTime.now().add(ReminderSnoozeStore.snoozeDuration),
      entryType: payload.entryType,
    ));
  }

  /// Opens the active workspace's database from an isolate without Riverpod
  /// (WorkManager, notification actions). Null when that file doesn't exist
  /// yet: opening it would create an empty database, and rescheduling from
  /// it would cancel every pending reminder.
  static Future<({AppDatabase db, Workspace? workspace})?>
      _openActiveDatabase() async {
    final prefs = await SharedPreferences.getInstance();
    // The cache may predate a workspace switch made in the UI isolate.
    await prefs.reload();
    final repo = WorkspaceRepository(prefs);
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, repo.activeDbFileName()));
    if (!file.existsSync()) return null;
    final workspace = repo.loadActiveWorkspace();
    return (db: openIsolateDatabase(file, workspace), workspace: workspace);
  }

  /// Opens [workspace]'s database [file] for writes stamped with its
  /// deviceId, like the UI isolate's.
  @visibleForTesting
  static AppDatabase openIsolateDatabase(File file, Workspace? workspace) {
    // The UI isolate may hold the same file open: wait for its locks
    // instead of failing with SQLITE_BUSY.
    return AppDatabase.forTesting(
        NativeDatabase(file,
            setup: (raw) => raw.execute('PRAGMA busy_timeout = 5000;')),
        deviceId: workspace?.deviceId);
  }

  // ---------------------------------------------------------------------------

  /// Computes the next occurrence of the user's reminder time ([hour]:[minute],
  /// default 9:00) on or after the plant's due irrigation date.
  ///
  /// Exposed for unit testing; prefer [rescheduleAllNotifications] in
  /// production code.
  @visibleForTesting
  static DateTime computeNextIrrigationDate(
    DateTime? lastIrrigatedAt,
    int frequencyDays,
    DateTime now, {
    int hour = 9,
    int minute = 0,
  }) {
    final base = lastIrrigatedAt == null
        ? now
        : lastIrrigatedAt.add(Duration(days: frequencyDays));

    // For overdue plants `base` can be arbitrarily far in the past; clamp to
    // the next reminder time strictly after `now`, otherwise zonedSchedule()
    // throws for dates in the past.
    var scheduled = DateTime(base.year, base.month, base.day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = DateTime(now.year, now.month, now.day, hour, minute);
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
    }
    return scheduled;
  }

  /// Groups the plants due on the same date into a single reminder: date
  /// (at midnight) → every plant due that day. Plants that are no longer
  /// active, or without an irrigation frequency (own or species default),
  /// are skipped.
  @visibleForTesting
  static Map<DateTime, List<PlantModel>> groupPlantsByDueDate(
    List<PlantWithSpecies> plants,
    DateTime now, {
    int hour = 9,
    int minute = 0,
    AgendaPostponements postponements = const AgendaPostponements(),
  }) {
    final groups = <DateTime, List<PlantModel>>{};
    for (final item in plants) {
      if (!item.plant.isActive) continue;
      // The weather adjustment included.
      final frequencyDays = item.scheduledFrequencyDays;
      if (frequencyDays == null) continue;

      final scheduled = _putOff(
          computeNextIrrigationDate(
              item.plant.lastIrrigatedAt, frequencyDays, now,
              hour: hour, minute: minute),
          postponements.untilOf(
              _irrigationKey(item.plant.id), item.plant.lastIrrigatedAt));
      final date = DateTime(scheduled.year, scheduled.month, scheduled.day);
      groups.putIfAbsent(date, () => []).add(item.plant);
    }
    return groups;
  }

  /// Groups the plants due for pesticide reapplication on the same date,
  /// mirroring [groupPlantsByDueDate]. Plants that are no longer active, or
  /// without an active pesticide reminder (no recurrence set on their most
  /// recent 'pesticide' entry), are skipped.
  @visibleForTesting
  static Map<DateTime, List<PlantModel>> groupPlantsByPesticideDueDate(
    List<PlantWithSpecies> plants,
    DateTime now, {
    int hour = 9,
    int minute = 0,
    AgendaPostponements postponements = const AgendaPostponements(),
  }) {
    final groups = <DateTime, List<PlantModel>>{};
    for (final item in plants) {
      if (!item.plant.isActive) continue;
      final frequencyDays = item.plant.pesticideReapplicationDays;
      final lastApplied = item.plant.lastPesticideAppliedAt;
      if (frequencyDays == null || lastApplied == null) continue;

      final scheduled = _putOff(
          computeNextIrrigationDate(lastApplied, frequencyDays, now,
              hour: hour, minute: minute),
          postponements.untilOf(_pesticideKey(item.plant.id), lastApplied));
      final date = DateTime(scheduled.year, scheduled.month, scheduled.day);
      groups.putIfAbsent(date, () => []).add(item.plant);
    }
    return groups;
  }

  /// Groups the enabled care [reminders] due on the same date for the same
  /// entry type into a single notification. Reminders of plants that are no
  /// longer active are skipped, and a plant listed twice for the same
  /// (date, type) — duplicate reminders created on two synced devices — is
  /// kept once.
  @visibleForTesting
  static Map<({DateTime date, EntryType type}), List<PlantModel>>
      groupRemindersByDueDate(
    List<PlantReminder> reminders,
    DateTime now, {
    int hour = 9,
    int minute = 0,
    AgendaPostponements postponements = const AgendaPostponements(),
  }) {
    final groups = <({DateTime date, EntryType type}), List<PlantModel>>{};
    for (final item in reminders) {
      if (!item.plant.isActive || !item.status.reminder.enabled) continue;

      final scheduled = _putOff(
          computeNextIrrigationDate(item.status.dueDate, 0, now,
              hour: hour, minute: minute),
          postponements.untilOf(_careKey(item), item.status.lastDoneAt));
      final key = (
        date: DateTime(scheduled.year, scheduled.month, scheduled.day),
        type: item.entryType,
      );
      final plants = groups.putIfAbsent(key, () => []);
      if (plants.every((p) => p.id != item.plant.id)) plants.add(item.plant);
    }
    return groups;
  }

  /// The later of [scheduled] and the day the task was put off [until].
  static DateTime _putOff(DateTime scheduled, DateTime? until) =>
      until != null && until.isAfter(scheduled) ? until : scheduled;

  static String _irrigationKey(String plantId) => AgendaTask.keyOf(
      plantId, AgendaTaskKind.irrigation, EntryType.irrigation);
  static String _pesticideKey(String plantId) => AgendaTask.keyOf(
      plantId, AgendaTaskKind.pesticide, EntryType.pesticide);
  static String _careKey(PlantReminder reminder) => AgendaTask.keyOf(
      reminder.plant.id, AgendaTaskKind.care, reminder.entryType);

  /// Deterministic id of the care reminder of [type] due on [date]; see
  /// [_careIdOffset] for the layout.
  @visibleForTesting
  static int careNotificationId(DateTime date, EntryType type) {
    final days = DateTime.utc(date.year, date.month, date.day)
        .difference(DateTime.utc(1970))
        .inDays;
    return _careIdOffset + type.index * _careIdTypeStride + days;
  }

  /// One deterministic id per due date (e.g. 2026-07-16 → 20260716), so a
  /// reschedule for the same day replaces the pending notification instead
  /// of stacking a new one. [kindOffset] namespaces ids across reminder
  /// kinds (irrigation vs. pesticide) so they never collide.
  static int _dateNotificationId(DateTime date, {int kindOffset = 0}) =>
      kindOffset + date.year * 10000 + date.month * 100 + date.day;
}

class _PluginReminderGateway implements ReminderGateway {
  const _PluginReminderGateway();

  FlutterLocalNotificationsPlugin get _plugin => NotificationService._plugin;

  @override
  Future<bool> canScheduleExact() => NotificationService.canScheduleExact();

  @override
  Future<Set<int>> pendingIds() async => {
        for (final request in await _plugin.pendingNotificationRequests())
          request.id,
      };

  @override
  Future<List<ShownReminder>> shown() async => [
        for (final active in await _plugin.getActiveNotifications())
          if (active.id case final id?) (id: id, payload: active.payload),
      ];

  @override
  Future<void> schedule(ScheduledReminder reminder, {required bool exact}) =>
      NotificationService._schedule(
          reminder.kind, reminder.id, reminder.when, reminder.plants,
          entryType: reminder.entryType, exact: exact);

  @override
  Future<void> cancel(int id) => _plugin.cancel(id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();
}
