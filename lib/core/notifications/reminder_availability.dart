import 'dart:io' show Platform;

import 'package:geolocator/geolocator.dart' show Geolocator;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/settings/presentation/providers/settings_providers.dart';
import '../diagnostics/app_log.dart';
import 'notification_service.dart';

part 'reminder_availability.g.dart';

/// How reminders reach the user on this platform.
enum ReminderDelivery {
  /// The OS shows them at the chosen time, with the app closed too (Android,
  /// iOS, macOS).
  scheduled,

  /// Only while the app is open (Linux, Windows); see
  /// DesktopReminderController.
  whileOpen,
}

/// Whether reminders really reach the user, and what is missing when not.
class ReminderAvailability {
  const ReminderAvailability({
    required this.delivery,
    required this.enabled,
    required this.permissionGranted,
    this.exactTime = true,
  });

  final ReminderDelivery delivery;

  /// The app's own setting: what the user wants.
  final bool enabled;

  /// Whether the OS lets the app show notifications. Always true where
  /// [delivery] is [ReminderDelivery.whileOpen], which needs no permission.
  final bool permissionGranted;

  /// Whether they arrive at the chosen minute. False on Android without the
  /// exact alarm permission: they can be several minutes late.
  final bool exactTime;

  /// Reminders are on and will show.
  bool get isActive => enabled && permissionGranted;

  /// The user wants them, but the OS is in the way.
  bool get isBlocked => enabled && !permissionGranted;
}

/// The OS side of [ReminderAvailability].
abstract interface class ReminderPermissions {
  ReminderDelivery get delivery;

  Future<bool> isGranted();

  /// Asks the OS. Only after an explicit gesture of the user. Returns
  /// whether reminders are allowed afterwards; once the user has refused,
  /// the OS may answer without showing anything (see [openSystemSettings]).
  Future<bool> request();

  Future<bool> canBeExact();

  /// Opens the OS page where the exact alarm permission is given.
  Future<void> requestExact();

  /// Opens the app's page in the OS settings.
  Future<void> openSystemSettings();
}

class PlatformReminderPermissions implements ReminderPermissions {
  const PlatformReminderPermissions();

  @override
  ReminderDelivery get delivery => NotificationService.supportsScheduling
      ? ReminderDelivery.scheduled
      : ReminderDelivery.whileOpen;

  @override
  Future<bool> isGranted() async =>
      delivery == ReminderDelivery.whileOpen ||
      await NotificationService.hasPermission();

  @override
  Future<bool> request() async =>
      delivery == ReminderDelivery.whileOpen ||
      await NotificationService.requestPermissions();

  @override
  Future<bool> canBeExact() => NotificationService.canScheduleExact();

  @override
  Future<void> requestExact() => NotificationService.requestExactPermission();

  @override
  Future<void> openSystemSettings() async {
    try {
      if (Platform.isMacOS) {
        await launchUrl(Uri.parse(
            'x-apple.systempreferences:com.apple.preference.notifications'));
      } else if (Platform.isAndroid || Platform.isIOS) {
        await Geolocator.openAppSettings();
      }
    } catch (e) {
      AppLog.instance
          .write('Notifications', 'system settings not opened', error: e);
    }
  }
}

@Riverpod(keepAlive: true)
ReminderPermissions reminderPermissions(Ref ref) =>
    const PlatformReminderPermissions();

/// What the OS allows right now. Invalidate it after asking for a
/// permission; the app does so itself when resumed, since the answer can
/// change in the OS settings.
@riverpod
Future<({bool granted, bool exact})> reminderPermissionState(Ref ref) async {
  final permissions = ref.watch(reminderPermissionsProvider);
  final (granted, exact) =
      await (permissions.isGranted(), permissions.canBeExact()).wait;
  return (granted: granted, exact: exact);
}

/// The real state of the reminders on this device: what the user chose
/// together with what the OS allows.
@riverpod
Future<ReminderAvailability> reminderAvailability(Ref ref) async {
  final enabled = ref.watch(notificationsEnabledNotifierProvider);
  final delivery = ref.watch(reminderPermissionsProvider).delivery;
  final state = await ref.watch(reminderPermissionStateProvider.future);
  return ReminderAvailability(
    delivery: delivery,
    enabled: enabled,
    permissionGranted: state.granted,
    exactTime: state.exact,
  );
}
