// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_availability.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(reminderPermissions)
final reminderPermissionsProvider = ReminderPermissionsProvider._();

final class ReminderPermissionsProvider extends $FunctionalProvider<
    ReminderPermissions,
    ReminderPermissions,
    ReminderPermissions> with $Provider<ReminderPermissions> {
  ReminderPermissionsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reminderPermissionsProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reminderPermissionsHash();

  @$internal
  @override
  $ProviderElement<ReminderPermissions> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReminderPermissions create(Ref ref) {
    return reminderPermissions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReminderPermissions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReminderPermissions>(value),
    );
  }
}

String _$reminderPermissionsHash() =>
    r'6bd21cff9177a6131f9babbddbdaf3770e8d5fbb';

/// What the OS allows right now. Invalidate it after asking for a
/// permission; the app does so itself when resumed, since the answer can
/// change in the OS settings.

@ProviderFor(reminderPermissionState)
final reminderPermissionStateProvider = ReminderPermissionStateProvider._();

/// What the OS allows right now. Invalidate it after asking for a
/// permission; the app does so itself when resumed, since the answer can
/// change in the OS settings.

final class ReminderPermissionStateProvider extends $FunctionalProvider<
        AsyncValue<
            ({
              bool exact,
              bool granted,
            })>,
        ({
          bool exact,
          bool granted,
        }),
        FutureOr<
            ({
              bool exact,
              bool granted,
            })>>
    with
        $FutureModifier<
            ({
              bool exact,
              bool granted,
            })>,
        $FutureProvider<
            ({
              bool exact,
              bool granted,
            })> {
  /// What the OS allows right now. Invalidate it after asking for a
  /// permission; the app does so itself when resumed, since the answer can
  /// change in the OS settings.
  ReminderPermissionStateProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reminderPermissionStateProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reminderPermissionStateHash();

  @$internal
  @override
  $FutureProviderElement<
      ({
        bool exact,
        bool granted,
      })> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<
      ({
        bool exact,
        bool granted,
      })> create(Ref ref) {
    return reminderPermissionState(ref);
  }
}

String _$reminderPermissionStateHash() =>
    r'f922391d88dd979461967d878442f9c8276996df';

/// The real state of the reminders on this device: what the user chose
/// together with what the OS allows.

@ProviderFor(reminderAvailability)
final reminderAvailabilityProvider = ReminderAvailabilityProvider._();

/// The real state of the reminders on this device: what the user chose
/// together with what the OS allows.

final class ReminderAvailabilityProvider extends $FunctionalProvider<
        AsyncValue<ReminderAvailability>,
        ReminderAvailability,
        FutureOr<ReminderAvailability>>
    with
        $FutureModifier<ReminderAvailability>,
        $FutureProvider<ReminderAvailability> {
  /// The real state of the reminders on this device: what the user chose
  /// together with what the OS allows.
  ReminderAvailabilityProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'reminderAvailabilityProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$reminderAvailabilityHash();

  @$internal
  @override
  $FutureProviderElement<ReminderAvailability> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<ReminderAvailability> create(Ref ref) {
    return reminderAvailability(ref);
  }
}

String _$reminderAvailabilityHash() =>
    r'313e710a9d04750726778169923b9a1a8d66d1fa';
