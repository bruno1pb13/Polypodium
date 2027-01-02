// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'root_navigator.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's navigator, for what lives outside it: notification taps and the
/// strips shown above every screen.

@ProviderFor(rootNavigatorKey)
final rootNavigatorKeyProvider = RootNavigatorKeyProvider._();

/// The app's navigator, for what lives outside it: notification taps and the
/// strips shown above every screen.

final class RootNavigatorKeyProvider extends $FunctionalProvider<
    GlobalKey<NavigatorState>,
    GlobalKey<NavigatorState>,
    GlobalKey<NavigatorState>> with $Provider<GlobalKey<NavigatorState>> {
  /// The app's navigator, for what lives outside it: notification taps and the
  /// strips shown above every screen.
  RootNavigatorKeyProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'rootNavigatorKeyProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$rootNavigatorKeyHash();

  @$internal
  @override
  $ProviderElement<GlobalKey<NavigatorState>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GlobalKey<NavigatorState> create(Ref ref) {
    return rootNavigatorKey(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GlobalKey<NavigatorState> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GlobalKey<NavigatorState>>(value),
    );
  }
}

String _$rootNavigatorKeyHash() => r'b69edea089f1e9def3e477207fb092cc09e63424';
