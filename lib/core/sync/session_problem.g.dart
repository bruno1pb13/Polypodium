// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_problem.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The active workspace's [SessionProblem], if any. Stays until a sync goes
/// through, the user signs in again or another workspace is opened.

@ProviderFor(SessionProblemNotifier)
final sessionProblemNotifierProvider = SessionProblemNotifierProvider._();

/// The active workspace's [SessionProblem], if any. Stays until a sync goes
/// through, the user signs in again or another workspace is opened.
final class SessionProblemNotifierProvider
    extends $NotifierProvider<SessionProblemNotifier, SessionProblem?> {
  /// The active workspace's [SessionProblem], if any. Stays until a sync goes
  /// through, the user signs in again or another workspace is opened.
  SessionProblemNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'sessionProblemNotifierProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$sessionProblemNotifierHash();

  @$internal
  @override
  SessionProblemNotifier create() => SessionProblemNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionProblem? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionProblem?>(value),
    );
  }
}

String _$sessionProblemNotifierHash() =>
    r'798ea1b15befdbddc2d973982980cffa9b8948f6';

/// The active workspace's [SessionProblem], if any. Stays until a sync goes
/// through, the user signs in again or another workspace is opened.

abstract class _$SessionProblemNotifier extends $Notifier<SessionProblem?> {
  SessionProblem? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SessionProblem?, SessionProblem?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<SessionProblem?, SessionProblem?>,
        SessionProblem?,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
