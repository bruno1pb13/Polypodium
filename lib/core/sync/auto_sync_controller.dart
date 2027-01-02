import 'dart:async';
import 'dart:io' show Platform;

import 'package:battery_plus/battery_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/settings/presentation/providers/settings_providers.dart';
import '../../features/workspaces/presentation/providers/workspace_providers.dart';
import '../diagnostics/app_log.dart';
import 'session_problem.dart';
import 'sync_banner_controller.dart';
import 'sync_providers.dart';

part 'auto_sync_controller.g.dart';

const kSyncIntervalNormalMinutes = 5;
const kSyncIntervalBatterySaverMinutes = 30;

/// Drives periodic background sync while the app is open. Ticks every
/// minute and syncs once the elapsed time reaches the current interval --
/// 5 min normally, 30 min when Android reports the OS battery saver is on
/// (checked fresh on every tick, so it reacts without needing a Timer
/// reschedule). [syncNow] lets app-open and pull-to-refresh trigger the same
/// path/banner feedback; the manual "Sincronizar Agora" button in Settings
/// goes through [syncNotifierProvider] instead, since it has its own
/// loading/error UI.
@Riverpod(keepAlive: true)
class AutoSyncController extends _$AutoSyncController {
  Timer? _ticker;
  int _elapsedMinutes = 0;
  static const _tickInterval = Duration(minutes: 1);
  static final _battery = Battery();

  @override
  void build() {
    ref.onDispose(() => _ticker?.cancel());

    final enabled = ref.watch(autoSyncEnabledNotifierProvider);
    _ticker?.cancel();
    _elapsedMinutes = 0;
    if (enabled) {
      _ticker = Timer.periodic(_tickInterval, (_) => _onTick());
    }
  }

  Future<void> _onTick() async {
    _elapsedMinutes++;
    final interval = await _currentIntervalMinutes();
    if (_elapsedMinutes >= interval) {
      await syncNow();
    }
  }

  Future<int> _currentIntervalMinutes() async {
    if (!Platform.isAndroid) return kSyncIntervalNormalMinutes;
    try {
      final saving = await _battery.isInBatterySaveMode;
      return saving
          ? kSyncIntervalBatterySaverMinutes
          : kSyncIntervalNormalMinutes;
    } catch (_) {
      return kSyncIntervalNormalMinutes;
    }
  }

  /// Silent sync: no loading state, feedback is limited to the top banner
  /// (new content downloaded, or offline) so it never blocks the UI. What
  /// only the user can solve (an expired session) stays on top instead.
  Future<void> syncNow() async {
    _elapsedMinutes = 0;

    final workspace = ref.read(activeWorkspaceProvider);
    if (!workspace.isLoggedIn) return;

    try {
      final result = await ref.read(syncServiceProvider).sync();
      ref.invalidate(pendingSyncCountProvider);
      _reportProblem(workspace.id, null);
      if (result.pulled > 0) {
        ref
            .read(syncBannerControllerProvider.notifier)
            .showDownloaded(result.pulled);
      }
    } catch (e) {
      AppLog.instance.write('Sync', 'automatic sync failed', error: e);
      final problem = SessionProblem.of(e);
      final token = ref
          .read(workspacesNotifierProvider.notifier)
          .getById(workspace.id)
          .token;
      if (problem == SessionProblem.expired && token != workspace.token) {
        // The password changed while it ran: only the old session is over.
        if (token != null) return syncNow();
      } else if (problem != null) {
        _reportProblem(workspace.id, problem);
      } else {
        ref.read(syncBannerControllerProvider.notifier).showOffline();
      }
    }
  }

  /// A sync that ends after the user moved to another workspace says nothing
  /// about the one now open.
  void _reportProblem(String workspaceId, SessionProblem? problem) {
    if (ref.read(activeWorkspaceIdNotifierProvider) != workspaceId) return;
    ref.read(sessionProblemNotifierProvider.notifier).report(problem);
  }
}
