import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/storage/photo_storage_provider.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../admin/presentation/providers/admin_providers.dart';
import '../../../plants/presentation/providers/plants_providers.dart';
import '../../../workspaces/domain/workspace_model.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../workspaces/presentation/providers/workspace_providers.dart';
import '../../data/data_export_service.dart';
import '../../data/data_import_service.dart';
import '../../data/last_backup_store.dart';
import '../../domain/data_transfer_permission.dart';

part 'data_transfer_providers.g.dart';

@riverpod
DataExportService dataExportService(Ref ref) =>
    DataExportService(ref.watch(appDatabaseProvider));

/// Kept alive because an import outlives the screen that started it, and
/// still has the reminders and the sync to see to at the end.
@Riverpod(keepAlive: true)
DataImportService dataImportService(Ref ref) => DataImportService(
      ref.watch(appDatabaseProvider),
      ref.watch(photoStorageProvider),
      onImported: () async {
        try {
          await ref.read(plantsRepositoryProvider).rescheduleNotifications();
          if (ref.read(syncServiceProvider).isLoggedIn) {
            unawaited(ref.read(syncNotifierProvider.notifier).sync());
          }
        } catch (e) {
          // The data is in; both happen again on their own.
          // ignore: avoid_print
          print('[DataImport] follow-up failed: $e');
        }
      },
    );

/// When the active workspace was last exported to a backup from this device,
/// or null if it never was.
@Riverpod(keepAlive: true)
class LastBackupAt extends _$LastBackupAt {
  @override
  DateTime? build() => _store.load(ref.watch(activeWorkspaceIdNotifierProvider));

  LastBackupStore get _store =>
      LastBackupStore(ref.read(sharedPreferencesProvider).requireValue);

  /// Records a backup of [workspaceId] that ended up with the user.
  Future<void> record(String workspaceId, DateTime when) async {
    await _store.save(workspaceId, when);
    if (workspaceId == ref.read(activeWorkspaceIdNotifierProvider)) {
      state = when;
    }
  }
}

/// Resolves whether the active workspace may export/import right now. The
/// server is asked fresh on every (re)build so a toggled admin setting takes
/// effect without re-login; invalidate this provider to re-check.
@riverpod
Future<DataTransferPermission> dataTransferPermission(Ref ref) async {
  final workspace = ref.watch(activeWorkspaceProvider);
  if (workspace.type == WorkspaceType.local) {
    return DataTransferPermission.allowed;
  }
  if (!workspace.isLoggedIn) {
    return const DataTransferPermission(
      canExport: false,
      canImport: false,
      deniedReason: DataTransferDeniedReason.notConnected,
    );
  }
  try {
    final info = await ref.watch(adminClientProvider).me(
          serverUrl: workspace.serverUrl!,
          token: workspace.token!,
        );
    return DataTransferPermission(
      canExport: info.canExportData,
      canImport: info.canImportData,
      deniedReason: DataTransferDeniedReason.disabledByAdmin,
    );
  } catch (_) {
    // Offline or unreachable server: fall back to the cached role — admins
    // are never restricted, but a member's permission can't be verified.
    if (workspace.isServerAdmin) return DataTransferPermission.allowed;
    return const DataTransferPermission(
      canExport: false,
      canImport: false,
      deniedReason: DataTransferDeniedReason.permissionUnverified,
    );
  }
}
