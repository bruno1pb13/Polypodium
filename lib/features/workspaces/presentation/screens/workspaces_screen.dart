import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/links/external_links.dart';
import '../../../../core/storage/photo_storage_provider.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../../core/utils/byte_format.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../../admin/data/admin_client.dart';
import '../../data/workspace_auth_client.dart';
import '../../data/workspace_migration_service.dart';
import '../../domain/garden.dart';
import '../../domain/workspace_model.dart';
import '../providers/workspace_providers.dart';
import '../widgets/garden_picker_dialog.dart';
import '../widgets/workspace_login_dialog.dart';
import '../widgets/workspace_reconnect.dart';
import '../workspace_actions.dart';
import 'workspace_detail_screen.dart';

class WorkspacesScreen extends ConsumerWidget {
  const WorkspacesScreen({super.key});

  static const _routeName = 'workspaces';

  /// Opens the screen in the visible tab, above what is there, from anywhere
  /// in the app; [root] is any navigator when there is no shell. Does nothing
  /// when it is the screen already showing.
  static Future<void> open(NavigatorState root) async {
    final navigator = AppShell.contentNavigator(root);
    var showing = false;
    navigator.popUntil((route) {
      showing = route.settings.name == _routeName;
      return true;
    });
    if (showing) return;
    await navigator.push(MaterialPageRoute<void>(
      settings: const RouteSettings(name: _routeName),
      builder: (_) => const WorkspacesScreen(),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspaces = ref.watch(workspacesNotifierProvider);
    final activeId = ref.watch(activeWorkspaceIdNotifierProvider);

    final local =
        workspaces.firstWhere((w) => w.type == WorkspaceType.local);
    final remotes =
        workspaces.where((w) => w.type == WorkspaceType.remote).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.gardensTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: context.l10n.workspacesHelp,
            onPressed: () => _openDocs(context),
          ),
        ],
      ),
      body: ReadableListView(
        children: [
          const _WorkspacesIntro(),
          _WorkspaceTile(workspace: local, isActive: activeId == local.id),
          const Divider(),
          for (final ws in remotes)
            _WorkspaceTile(workspace: ws, isActive: activeId == ws.id),
          if (remotes.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    context.l10n.noRemoteWorkspaces,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.menu_book_outlined),
                    label: Text(context.l10n.viewDocumentation),
                    onPressed: () => _openDocs(context),
                  ),
                ],
              ),
            ),
          _DiskUsageTotal(workspaceIds: [for (final w in workspaces) w.id]),
          // Keeps the last line clear of the floating button.
          const SizedBox(height: 88),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addRemote(context, ref),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.addRemoteWorkspace),
      ),
    );
  }

  void _openDocs(BuildContext context) => openExternalLink(
      context, ExternalLinks.serverDocs(context.l10n.localeName));

  Future<void> _addRemote(BuildContext context, WidgetRef ref) async {
    if (!await UnsavedChangesGuard.confirmLeaveAll(context)) return;
    if (!context.mounted) return;
    const authClient = WorkspaceAuthClient();
    const migrationService = WorkspaceMigrationService();
    const adminClient = AdminClient();
    // The account onRegister just created, for the weather step after it.
    Workspace? registered;
    final previousId = ref.read(activeWorkspaceIdNotifierProvider);

    await showDialog<bool>(
      context: context,
      builder: (_) => WorkspaceLoginDialog(
        title: context.l10n.addRemoteWorkspace,
        checkServer: authClient.checkServer,
        checkHasUsers: authClient.hasUsers,
        onSubmit: (serverUrl, email, password) async {
          final ws = await ref
              .read(workspacesNotifierProvider.notifier)
              .createAndLoginRemote(
                serverUrl: serverUrl,
                email: email,
                password: password,
                defaultName: context.l10n.myGarden,
                pickGarden: (gardens) => _pickGarden(context, gardens),
              );
          await ref
              .read(activeWorkspaceIdNotifierProvider.notifier)
              .setActive(ws.id);
        },
        onRegister: (serverUrl, workspaceName, email, password,
            {registrationToken}) async {
          final ws = await ref
              .read(workspacesNotifierProvider.notifier)
              .createAndRegisterRemote(
                serverUrl: serverUrl,
                name: workspaceName,
                email: email,
                password: password,
                registrationToken: registrationToken,
              );
          registered = ws;
          await ref
              .read(activeWorkspaceIdNotifierProvider.notifier)
              .setActive(ws.id);
        },
        supportsWeather: () async {
          final ws = registered;
          if (ws == null) return false;
          final settings = await adminClient.getDataSettings(
              serverUrl: ws.serverUrl!, token: ws.token!);
          return settings.supportsWeather;
        },
        onEnableWeather: () async {
          final ws = registered!;
          await adminClient.updateDataSettings(
              serverUrl: ws.serverUrl!, token: ws.token!, weatherEnabled: true);
        },
        hasLocalDataToMigrate: () => migrationService.hasPendingLocalData(
          ref.read(workspacesNotifierProvider.notifier).getById(
                Workspace.localId,
              ),
        ),
        onMigrate: () async {
          final local = ref
              .read(workspacesNotifierProvider.notifier)
              .getById(Workspace.localId);
          final sync = ref.read(syncServiceProvider);
          // What the garden already has comes first, so that a plant copied
          // there before is recognized and left as it is.
          await sync.sync();
          await migrationService.migrateLocalInto(
            local: local,
            targetDb: ref.read(appDatabaseProvider),
            targetPhotos: ref.read(photoStorageProvider),
          );
          await sync.sync();
        },
      ),
    );
    // Even when the last, optional step was dismissed.
    if (context.mounted &&
        ref.read(activeWorkspaceIdNotifierProvider) != previousId) {
      openWorkspaceHome(context, ref);
    }
  }

  Future<GardenChoice?> _pickGarden(
      BuildContext context, List<Garden> gardens) async {
    final picked = await showDialog<Garden>(
      context: context,
      builder: (_) => GardenPickerDialog(gardens: gardens),
    );
    if (picked == null || !context.mounted) return null;
    return gardenChoiceFor(picked, context.l10n);
  }
}

/// What workspaces are, above the list, for whoever lands here without
/// knowing; the app bar's help button leads on to the documentation.
class _WorkspacesIntro extends StatelessWidget {
  const _WorkspacesIntro();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Card(
        elevation: 0,
        color: scheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline,
                  size: 20, color: scheme.onSecondaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.workspacesIntro,
                  style: TextStyle(color: scheme.onSecondaryContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A garden in the list: a tap opens its screen, the menu has what is done
/// most often.
class _WorkspaceTile extends ConsumerWidget {
  const _WorkspaceTile({required this.workspace, required this.isActive});

  final Workspace workspace;
  final bool isActive;

  bool get _isLocal => workspace.type == WorkspaceType.local;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: Icon(_isLocal
          ? Icons.smartphone_outlined
          : (workspace.isLoggedIn
              ? Icons.cloud_done_outlined
              : Icons.cloud_off_outlined)),
      title: Row(
        children: [
          Flexible(
              child: Text(workspace.name, overflow: TextOverflow.ellipsis)),
          if (_isLocal) ...[
            const SizedBox(width: 8),
            Chip(
              label: Text(context.l10n.localChip),
              visualDensity: VisualDensity.compact,
            ),
          ],
          if (isActive) ...[
            const SizedBox(width: 8),
            Icon(Icons.check_circle,
                size: 18, color: Theme.of(context).colorScheme.primary),
          ],
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_isLocal
              ? context.l10n.dataOnlyOnDevice
              : (workspace.isLoggedIn
                  ? [
                      workspace.userEmail ?? context.l10n.connected,
                      if (workspace.gardenName != null) workspace.gardenName!,
                    ].join(' · ')
                  : context.l10n.disconnected)),
          _DiskUsageLine(workspaceId: workspace.id),
        ],
      ),
      selected: isActive,
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => WorkspaceDetailScreen(workspaceId: workspace.id))),
      trailing: _isLocal && isActive
          ? null
          : PopupMenuButton<VoidCallback>(
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                if (!isActive)
                  PopupMenuItem(
                      value: () =>
                          activateWorkspace(context, ref, workspace.id),
                      child: Text(context.l10n.gardenOpenThis)),
                if (!_isLocal) ...[
                  PopupMenuItem(
                      value: () => renameWorkspace(context, ref, workspace),
                      child: Text(context.l10n.rename)),
                  if (workspace.isLoggedIn)
                    PopupMenuItem(
                        value: () =>
                            disconnectWorkspace(context, ref, workspace),
                        child: Text(context.l10n.disconnect))
                  else
                    PopupMenuItem(
                        value: () =>
                            showWorkspaceReconnect(context, ref, workspace),
                        child: Text(context.l10n.reconnect)),
                ],
              ],
            ),
    );
  }
}

/// What one workspace takes on this device; blank while it's measured.
class _DiskUsageLine extends ConsumerWidget {
  const _DiskUsageLine({required this.workspaceId});

  final String workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usage = ref.watch(workspaceDiskUsageProvider(workspaceId)).value;
    if (usage == null) return const SizedBox.shrink();
    final locale = context.l10n.localeName;
    return Text(context.l10n.diskUsage(
      formatBytes(usage.total, locale),
      formatBytes(usage.photos, locale),
    ));
  }
}

/// The sum over every workspace, once all of them are measured.
class _DiskUsageTotal extends ConsumerWidget {
  const _DiskUsageTotal({required this.workspaceIds});

  final List<String> workspaceIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var total = 0;
    for (final id in workspaceIds) {
      final usage = ref.watch(workspaceDiskUsageProvider(id)).value;
      if (usage == null) return const SizedBox.shrink();
      total += usage.total;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Text(
        context.l10n.diskUsageTotal(
            formatBytes(total, context.l10n.localeName)),
        style: Theme.of(context).textTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
    );
  }
}
