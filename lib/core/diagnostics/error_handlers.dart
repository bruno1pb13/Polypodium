import 'package:flutter/foundation.dart';

import 'app_log.dart';

/// Sends what no one caught to the [log]: build and layout errors, and
/// exceptions in futures nobody awaited. Nothing leaves the device.
void installErrorHandlers({AppLog? log}) {
  final target = log ?? AppLog.instance;
  String? last;

  /// A broken widget fails on every frame: the first one says it all.
  void write(String tag, Object error, StackTrace? stack) {
    final description = '$tag ${describeError(error)}';
    if (description == last) return;
    last = description;
    target.write(tag, 'uncaught error', error: error, stack: stack);
  }

  final presentError = FlutterError.onError;
  FlutterError.onError = (details) {
    write('Flutter', details.exception, details.stack);
    presentError?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    write('Uncaught', error, stack);
    return true;
  };
}
