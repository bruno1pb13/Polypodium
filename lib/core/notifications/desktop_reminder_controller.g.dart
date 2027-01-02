// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'desktop_reminder_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(showDesktopNotification)
final showDesktopNotificationProvider = ShowDesktopNotificationProvider._();

final class ShowDesktopNotificationProvider extends $FunctionalProvider<
    ShowDesktopNotification,
    ShowDesktopNotification,
    ShowDesktopNotification> with $Provider<ShowDesktopNotification> {
  ShowDesktopNotificationProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'showDesktopNotificationProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$showDesktopNotificationHash();

  @$internal
  @override
  $ProviderElement<ShowDesktopNotification> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShowDesktopNotification create(Ref ref) {
    return showDesktopNotification(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShowDesktopNotification value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShowDesktopNotification>(value),
    );
  }
}

String _$showDesktopNotificationHash() =>
    r'a07edd9bae542bace19e2fa5f78d5844a10f18e1';

/// Reminders on Linux and Windows, where the OS can't be handed a schedule:
/// while the app is open, at the chosen time — or when it is opened or
/// resumed after it — the day's due care is shown once, as a system
/// notification or, without one, as the strip at the top of the app.
///
/// The state is the due care in that strip, or null. Listen to it to keep
/// it running.

@ProviderFor(DesktopReminderController)
final desktopReminderControllerProvider = DesktopReminderControllerProvider._();

/// Reminders on Linux and Windows, where the OS can't be handed a schedule:
/// while the app is open, at the chosen time — or when it is opened or
/// resumed after it — the day's due care is shown once, as a system
/// notification or, without one, as the strip at the top of the app.
///
/// The state is the due care in that strip, or null. Listen to it to keep
/// it running.
final class DesktopReminderControllerProvider
    extends $NotifierProvider<DesktopReminderController, List<AgendaTask>?> {
  /// Reminders on Linux and Windows, where the OS can't be handed a schedule:
  /// while the app is open, at the chosen time — or when it is opened or
  /// resumed after it — the day's due care is shown once, as a system
  /// notification or, without one, as the strip at the top of the app.
  ///
  /// The state is the due care in that strip, or null. Listen to it to keep
  /// it running.
  DesktopReminderControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'desktopReminderControllerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$desktopReminderControllerHash();

  @$internal
  @override
  DesktopReminderController create() => DesktopReminderController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<AgendaTask>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<AgendaTask>?>(value),
    );
  }
}

String _$desktopReminderControllerHash() =>
    r'34c97123b0fddc1053f1637e1bd528ee7027be2e';

/// Reminders on Linux and Windows, where the OS can't be handed a schedule:
/// while the app is open, at the chosen time — or when it is opened or
/// resumed after it — the day's due care is shown once, as a system
/// notification or, without one, as the strip at the top of the app.
///
/// The state is the due care in that strip, or null. Listen to it to keep
/// it running.

abstract class _$DesktopReminderController
    extends $Notifier<List<AgendaTask>?> {
  List<AgendaTask>? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<AgendaTask>?, List<AgendaTask>?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<List<AgendaTask>?, List<AgendaTask>?>,
        List<AgendaTask>?,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
