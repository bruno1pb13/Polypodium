// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(workspaceRepository)
final workspaceRepositoryProvider = WorkspaceRepositoryProvider._();

final class WorkspaceRepositoryProvider extends $FunctionalProvider<
    WorkspaceRepository,
    WorkspaceRepository,
    WorkspaceRepository> with $Provider<WorkspaceRepository> {
  WorkspaceRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'workspaceRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$workspaceRepositoryHash();

  @$internal
  @override
  $ProviderElement<WorkspaceRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WorkspaceRepository create(Ref ref) {
    return workspaceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkspaceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkspaceRepository>(value),
    );
  }
}

String _$workspaceRepositoryHash() =>
    r'b0fe320ad13912da114e1cc0b204ac1eb40820a6';

@ProviderFor(WorkspacesNotifier)
final workspacesNotifierProvider = WorkspacesNotifierProvider._();

final class WorkspacesNotifierProvider
    extends $NotifierProvider<WorkspacesNotifier, List<Workspace>> {
  WorkspacesNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'workspacesNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$workspacesNotifierHash();

  @$internal
  @override
  WorkspacesNotifier create() => WorkspacesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Workspace> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Workspace>>(value),
    );
  }
}

String _$workspacesNotifierHash() =>
    r'04bc1c75a94a50edcfd97cd140668758cd1823d6';

abstract class _$WorkspacesNotifier extends $Notifier<List<Workspace>> {
  List<Workspace> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<Workspace>, List<Workspace>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<List<Workspace>, List<Workspace>>,
        List<Workspace>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ActiveWorkspaceIdNotifier)
final activeWorkspaceIdNotifierProvider = ActiveWorkspaceIdNotifierProvider._();

final class ActiveWorkspaceIdNotifierProvider
    extends $NotifierProvider<ActiveWorkspaceIdNotifier, String> {
  ActiveWorkspaceIdNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'activeWorkspaceIdNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$activeWorkspaceIdNotifierHash();

  @$internal
  @override
  ActiveWorkspaceIdNotifier create() => ActiveWorkspaceIdNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$activeWorkspaceIdNotifierHash() =>
    r'8ec109edbcffcc12aa3d630b2122fb8d156c6d3d';

abstract class _$ActiveWorkspaceIdNotifier extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<String, String>, String, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// The active workspace. Follows a rename, a login or a logout, but not its
/// [Workspace.lastSyncAt], which changes at every sync: whoever shows that
/// watches the list.

@ProviderFor(activeWorkspace)
final activeWorkspaceProvider = ActiveWorkspaceProvider._();

/// The active workspace. Follows a rename, a login or a logout, but not its
/// [Workspace.lastSyncAt], which changes at every sync: whoever shows that
/// watches the list.

final class ActiveWorkspaceProvider
    extends $FunctionalProvider<Workspace, Workspace, Workspace>
    with $Provider<Workspace> {
  /// The active workspace. Follows a rename, a login or a logout, but not its
  /// [Workspace.lastSyncAt], which changes at every sync: whoever shows that
  /// watches the list.
  ActiveWorkspaceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'activeWorkspaceProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$activeWorkspaceHash();

  @$internal
  @override
  $ProviderElement<Workspace> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Workspace create(Ref ref) {
    return activeWorkspace(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Workspace value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Workspace>(value),
    );
  }
}

String _$activeWorkspaceHash() => r'5722bf9d196101804bd565d728b383986a14f2c3';

/// What [workspaceId] takes on this device, measured afresh whenever a
/// screen starts watching it.

@ProviderFor(workspaceDiskUsage)
final workspaceDiskUsageProvider = WorkspaceDiskUsageFamily._();

/// What [workspaceId] takes on this device, measured afresh whenever a
/// screen starts watching it.

final class WorkspaceDiskUsageProvider extends $FunctionalProvider<
        AsyncValue<WorkspaceDiskUsage>,
        WorkspaceDiskUsage,
        FutureOr<WorkspaceDiskUsage>>
    with
        $FutureModifier<WorkspaceDiskUsage>,
        $FutureProvider<WorkspaceDiskUsage> {
  /// What [workspaceId] takes on this device, measured afresh whenever a
  /// screen starts watching it.
  WorkspaceDiskUsageProvider._(
      {required WorkspaceDiskUsageFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'workspaceDiskUsageProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$workspaceDiskUsageHash();

  @override
  String toString() {
    return r'workspaceDiskUsageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<WorkspaceDiskUsage> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<WorkspaceDiskUsage> create(Ref ref) {
    final argument = this.argument as String;
    return workspaceDiskUsage(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceDiskUsageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceDiskUsageHash() =>
    r'1fb97ec811e52fe5502ee0fda9c1eeae661f2d78';

/// What [workspaceId] takes on this device, measured afresh whenever a
/// screen starts watching it.

final class WorkspaceDiskUsageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<WorkspaceDiskUsage>, String> {
  WorkspaceDiskUsageFamily._()
      : super(
          retry: null,
          name: r'workspaceDiskUsageProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// What [workspaceId] takes on this device, measured afresh whenever a
  /// screen starts watching it.

  WorkspaceDiskUsageProvider call(
    String workspaceId,
  ) =>
      WorkspaceDiskUsageProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'workspaceDiskUsageProvider';
}
