import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'root_navigator.g.dart';

/// The app's navigator, for what lives outside it: notification taps and the
/// strips shown above every screen.
@Riverpod(keepAlive: true)
GlobalKey<NavigatorState> rootNavigatorKey(Ref ref) =>
    GlobalKey<NavigatorState>();
