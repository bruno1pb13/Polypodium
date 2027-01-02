import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/diagnostics/app_log.dart';
import 'package:polypodium/core/diagnostics/error_handlers.dart';
import 'package:polypodium/core/startup/optional_step.dart';
import 'package:polypodium/core/startup/startup_failed_app.dart';

void main() {
  test('an optional step that throws or hangs lets the app go on', () async {
    await optionalStep('broken', () => throw StateError('no plugin'));
    await optionalStep('stuck', () => Completer<void>().future,
        timeout: const Duration(milliseconds: 10));
    final log = await AppLog.instance.read();
    expect(log, contains('broken failed'));
    expect(log, contains('stuck failed'));
  });

  testWidgets('uncaught errors go to the log, a repeated one only once',
      (tester) async {
    final dir = Directory.systemTemp.createTempSync('handlers-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final log = AppLog();
    final flutterHandler = FlutterError.onError;
    final platformHandler = PlatformDispatcher.instance.onError;
    FlutterError.onError = (_) {};
    installErrorHandlers(log: log);
    for (var i = 0; i < 5; i++) {
      FlutterError.onError!(FlutterErrorDetails(
          exception: FlutterError('Broken layout\nnota secreta')));
    }
    PlatformDispatcher.instance.onError!(
        const FormatException('bad', 'nota secreta'), StackTrace.empty);
    FlutterError.onError = flutterHandler;
    PlatformDispatcher.instance.onError = platformHandler;

    final text = await log.read();
    expect('Broken layout'.allMatches(text), hasLength(1));
    expect(text, contains('FormatException: bad'));
    expect(text, isNot(contains('nota secreta')));
  });

  testWidgets('a failed startup explains itself and can be retried',
      (tester) async {
    var retries = 0;
    await tester.pumpWidget(StartupFailedApp(
        details: 'FormatException: x', onRetry: () => retries++));
    await tester.pumpAndSettle();
    expect(find.text('FormatException: x'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retries, 1);
  });
}
