import 'package:uuid/uuid.dart';

import '../../features/plants/data/plants_repository.dart';
import '../../features/weather/data/weather_client.dart';
import '../../features/workspaces/data/garden_client.dart';
import '../../features/workspaces/data/workspace_auth_client.dart';
import '../../features/workspaces/domain/garden.dart';
import '../database/app_database.dart';
import '../notifications/notification_service.dart';
import '../storage/photo_storage.dart';
import 'drift_sync_cursor_store.dart';
import 'drift_sync_storage_adapter.dart';
import 'photo_sync_client.dart';
import 'sync_exceptions.dart';
import 'sync_http_client.dart';
import 'sync_orchestrator.dart';
import 'workspace_config_store.dart';

export 'sync_orchestrator.dart' show SyncProgress, SyncResult, SyncStage;

/// Thin facade over the sync module: owns login/session state (delegated to
/// [WorkspaceConfigStore]) and wires up [SyncOrchestrator] with this
/// workspace's concrete Drift/HTTP/photo dependencies. Kept separate from
/// SyncOrchestrator itself so Riverpod call sites (sync_providers.dart)
/// don't need to change when the sync protocol's internals do.
class SyncService {
  SyncService(
    AppDatabase db,
    this._store,
    PhotoStorage photoStorage, {
    WorkspaceAuthClient authClient = const WorkspaceAuthClient(),
    SyncHttpClient? httpClient,
    INotificationService notifications = const NotificationService(),
    WeatherClient weatherClient = const WeatherClient(),
    GardenClient gardenClient = const GardenClient(),
    void Function(SyncProgress? progress)? onProgress,
  })  : _db = db,
        _authClient = authClient,
        _weatherClient = weatherClient,
        _gardenClient = gardenClient,
        _onProgress = onProgress,
        _plantsRepo = PlantsRepository(db, notifications),
        _orchestrator = SyncOrchestrator(
          storage: DriftSyncStorageAdapter(db),
          cursors: DriftSyncCursorStore(db),
          // A workspace's garden is fixed when it is created, so the clients
          // can carry it instead of every call.
          httpClient:
              httpClient ?? SyncHttpClient(gardenId: _store.current.gardenId),
          photos: PhotoSyncClient(photoStorage,
              gardenId: _store.current.gardenId),
        );

  final AppDatabase _db;
  final WorkspaceConfigStore _store;
  final WorkspaceAuthClient _authClient;
  final WeatherClient _weatherClient;
  final GardenClient _gardenClient;
  final SyncOrchestrator _orchestrator;
  final PlantsRepository _plantsRepo;
  final void Function(SyncProgress? progress)? _onProgress;

  Future<SyncResult>? _running;
  bool _rerun = false;
  DateTime? _wateringFetchedAt;
  DateTime? _membersFetchedAt;

  /// How often a sync that moved nothing still refreshes the watering
  /// advice (the forecast behind it changes about daily).
  static const _wateringRefreshInterval = Duration(hours: 1);

  String? get token => _store.current.token;
  String? get deviceId => _store.current.deviceId;
  String? get serverUrl => _store.current.serverUrl;
  String? get userEmail => _store.current.userEmail;
  bool get isLoggedIn => _store.current.isLoggedIn;
  DateTime? get lastSyncAt => _store.current.lastSyncAt;

  Future<void> checkServer(String serverUrl) =>
      _authClient.checkServer(serverUrl);

  Future<void> login(String serverUrl, String email, String password) async {
    final id = deviceId ?? const Uuid().v4();
    final result = await _authClient.login(
      serverUrl: serverUrl,
      email: email,
      password: password,
      deviceId: id,
    );
    await _store.save(_store.current.copyWith(
      token: result.token,
      deviceId: result.deviceId,
      serverUrl: serverUrl,
      userEmail: email,
    ));
  }

  Future<void> logout() async {
    await _store.save(_store.current.disconnected());
  }

  /// Runs one sync at a time: a call while one runs joins it, and gets
  /// one more pass afterwards for whatever it was called for (a local edit
  /// to push, usually). Pulling the same pages twice over is what a big
  /// garden can't afford.
  Future<SyncResult> sync() {
    if (!isLoggedIn) {
      return Future.error(const NotAuthenticatedException());
    }
    final running = _running;
    if (running != null) {
      _rerun = true;
      return running;
    }
    return _running = _syncUntilSettled().whenComplete(() {
      _running = null;
      _onProgress?.call(null);
    });
  }

  Future<SyncResult> _syncUntilSettled() async {
    var pulled = 0;
    var pushed = 0;
    do {
      _rerun = false;
      final result = await _syncOnce();
      pulled += result.pulled;
      pushed += result.pushed;
    } while (_rerun && isLoggedIn);
    if (isLoggedIn) await _refreshWateringAdvice(changed: pulled + pushed > 0);
    if (isLoggedIn) await _refreshMembers();
    return SyncResult(pulled: pulled, pushed: pushed);
  }

  /// Fetches the watering advice now, e.g. after an admin changed the rules
  /// behind it.
  Future<void> refreshWateringAdvice() async {
    if (isLoggedIn) await _refreshWateringAdvice(changed: true);
  }

  /// Replaces the stored weather adjustments with the server's, right after
  /// the push so the advice already counts this device's latest waterings.
  /// Best effort: weather is extra, a failure keeps the previous advice
  /// (which expires on its own, see WateringAdjustment.maxAge).
  Future<void> _refreshWateringAdvice({required bool changed}) async {
    final now = DateTime.now();
    final last = _wateringFetchedAt;
    if (!changed &&
        last != null &&
        now.difference(last) < _wateringRefreshInterval) {
      return;
    }
    try {
      final advice = await _weatherClient.wateringAdvice(
        serverUrl: serverUrl!,
        token: token!,
        gardenId: _store.current.gardenId,
        now: now,
      );
      _wateringFetchedAt = now;
      if (await _db.wateringAdjustmentsDao.replaceAll(advice)) {
        await _plantsRepo.rescheduleNotifications();
      }
    } catch (e) {
      // ignore: avoid_print
      print('[SyncService] Watering advice not refreshed: $e');
    }
  }

  static const _membersRefreshInterval = Duration(hours: 1);

  /// Keeps who shares the garden, to name the author of each entry, and
  /// fetches the authors missing once somebody else is in it. Best effort,
  /// like the weather.
  Future<void> _refreshMembers() async {
    final now = DateTime.now();
    final last = _membersFetchedAt;
    if (last != null && now.difference(last) < _membersRefreshInterval) return;
    try {
      final url = serverUrl!;
      final session = token!;
      final gardenId = _store.current.gardenId ??
          workspaceGarden(
                  await _gardenClient.listGardens(
                      serverUrl: url, token: session),
                  null)
              ?.id;
      if (gardenId == null) return;
      final members = await _gardenClient.listMembers(
          serverUrl: url, token: session, gardenId: gardenId);
      await _db.entryAuthorsDao
          .replaceMembers({for (final m in members) m.userId: m.email});
      if (members.length > 1) {
        await _orchestrator.backfillEntryAuthors(
            serverUrl: url, token: session);
      }
      _membersFetchedAt = now;
    } on GardensUnsupportedException {
      _membersFetchedAt = now;
    } catch (e) {
      // ignore: avoid_print
      print('[SyncService] Garden members not refreshed: $e');
    }
  }

  Future<SyncResult> _syncOnce() async {
    final result = await _orchestrator.sync(
      serverUrl: serverUrl!,
      token: token!,
      deviceId: deviceId!,
      onProgress: _onProgress,
    );
    if (result.pulled > 0) {
      // The pull applies remote changes straight to the database, bypassing
      // PlantsRepository — rebuild the reminders so a plant watered or
      // deleted on another device doesn't fire its stale notification here.
      await _plantsRepo.rescheduleNotifications();
    }
    await _store.save(_store.current.copyWith(lastSyncAt: DateTime.now()));
    return result;
  }
}
