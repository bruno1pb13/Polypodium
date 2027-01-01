// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(syncService)
final syncServiceProvider = SyncServiceProvider._();

final class SyncServiceProvider
    extends $FunctionalProvider<SyncService, SyncService, SyncService>
    with $Provider<SyncService> {
  SyncServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'syncServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$syncServiceHash();

  @$internal
  @override
  $ProviderElement<SyncService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncService create(Ref ref) {
    return syncService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncService>(value),
    );
  }
}

String _$syncServiceHash() => r'7ea779a917866f722e7985026e727c8d98decd1d';

/// The active workspace's running pull, or null when none is: drives the
/// first-sync overlay and the "still syncing" strip at the top of the app.

@ProviderFor(SyncProgressNotifier)
final syncProgressNotifierProvider = SyncProgressNotifierProvider._();

/// The active workspace's running pull, or null when none is: drives the
/// first-sync overlay and the "still syncing" strip at the top of the app.
final class SyncProgressNotifierProvider
    extends $NotifierProvider<SyncProgressNotifier, SyncProgress?> {
  /// The active workspace's running pull, or null when none is: drives the
  /// first-sync overlay and the "still syncing" strip at the top of the app.
  SyncProgressNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'syncProgressNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$syncProgressNotifierHash();

  @$internal
  @override
  SyncProgressNotifier create() => SyncProgressNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncProgress? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncProgress?>(value),
    );
  }
}

String _$syncProgressNotifierHash() =>
    r'ca99e4fa0252049d46aa54de7109350183caff4b';

/// The active workspace's running pull, or null when none is: drives the
/// first-sync overlay and the "still syncing" strip at the top of the app.

abstract class _$SyncProgressNotifier extends $Notifier<SyncProgress?> {
  SyncProgress? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SyncProgress?, SyncProgress?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<SyncProgress?, SyncProgress?>,
        SyncProgress?,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

/// The push cursor for the 'server' peer, or null when there's no server
/// to compare against (local-only workspace, or never logged in). Entities
/// with `localRev` greater than this haven't been delivered to the server
/// yet -- the basis for every "pending sync" badge in the UI.

@ProviderFor(pushCursorToServer)
final pushCursorToServerProvider = PushCursorToServerProvider._();

/// The push cursor for the 'server' peer, or null when there's no server
/// to compare against (local-only workspace, or never logged in). Entities
/// with `localRev` greater than this haven't been delivered to the server
/// yet -- the basis for every "pending sync" badge in the UI.

final class PushCursorToServerProvider
    extends $FunctionalProvider<AsyncValue<int?>, int?, FutureOr<int?>>
    with $FutureModifier<int?>, $FutureProvider<int?> {
  /// The push cursor for the 'server' peer, or null when there's no server
  /// to compare against (local-only workspace, or never logged in). Entities
  /// with `localRev` greater than this haven't been delivered to the server
  /// yet -- the basis for every "pending sync" badge in the UI.
  PushCursorToServerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'pushCursorToServerProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$pushCursorToServerHash();

  @$internal
  @override
  $FutureProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int?> create(Ref ref) {
    return pushCursorToServer(ref);
  }
}

String _$pushCursorToServerHash() =>
    r'91514ec6534bb0e5117d2b2bc4062ed03d9e81ef';

/// How many rows, of every synced kind, the server hasn't received yet.

@ProviderFor(pendingSyncCount)
final pendingSyncCountProvider = PendingSyncCountProvider._();

/// How many rows, of every synced kind, the server hasn't received yet.

final class PendingSyncCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// How many rows, of every synced kind, the server hasn't received yet.
  PendingSyncCountProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'pendingSyncCountProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$pendingSyncCountHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return pendingSyncCount(ref);
  }
}

String _$pendingSyncCountHash() => r'72f2f74ce359ad32ce47c7dcc4113e8c7fdbdea0';

@ProviderFor(SyncNotifier)
final syncNotifierProvider = SyncNotifierProvider._();

final class SyncNotifierProvider
    extends $NotifierProvider<SyncNotifier, AsyncValue<SyncResult?>> {
  SyncNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'syncNotifierProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$syncNotifierHash();

  @$internal
  @override
  SyncNotifier create() => SyncNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<SyncResult?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<SyncResult?>>(value),
    );
  }
}

String _$syncNotifierHash() => r'6c65e0188b48666f6efa80f049834ee70d11eaf3';

abstract class _$SyncNotifier extends $Notifier<AsyncValue<SyncResult?>> {
  AsyncValue<SyncResult?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<SyncResult?>, AsyncValue<SyncResult?>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<SyncResult?>, AsyncValue<SyncResult?>>,
        AsyncValue<SyncResult?>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
