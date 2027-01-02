import '../diagnostics/app_log.dart';

/// Runs a part of the startup the app can do without: when it fails, or
/// never answers, the reason goes to the log and the app goes on.
Future<void> optionalStep(String name, Future<void> Function() step,
    {Duration timeout = const Duration(seconds: 20)}) async {
  try {
    await step().timeout(timeout);
  } catch (e, st) {
    AppLog.instance.write('Startup', '$name failed', error: e, stack: st);
  }
}
