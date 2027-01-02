import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/l10n/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/links/external_links.dart';
import '../../../../core/storage/photo_storage_provider.dart';
import '../../../../core/sync/auto_sync_controller.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../../core/utils/byte_format.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../../admin/data/admin_client.dart';
import '../../../admin/presentation/screens/server_admin_screen.dart';
import '../../data/garden_client.dart';
import '../../data/workspace_auth_client.dart';
import '../../data/workspace_migration_service.dart';
import '../../domain/garden.dart';
import '../../domain/workspace_model.dart';
import '../providers/workspace_providers.dart';
import '../widgets/garden_picker_dialog.dart';
import '../widgets/workspace_login_dialog.dart';
import '../widgets/workspace_reconnect.dart';
import 'garden_members_screen.dart';
import 'mcp_access_screen.dart';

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
        title: const Text('Workspaces'),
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
          _WorkspaceTile(
            workspace: local,
            isActive: activeId == local.id,
            onTap: () => _activate(context, ref, local.id),
          ),
          const Divider(),
          for (final ws in remotes)
            _WorkspaceTile(
              workspace: ws,
              isActive: activeId == ws.id,
              onTap: () => _activate(context, ref, ws.id),
              onRename: () => _rename(context, ref, ws),
              onReconnect:
                  !ws.isLoggedIn
                      ? () => showWorkspaceReconnect(context, ref, ws)
                      : null,
              onDisconnect:
                  ws.isLoggedIn ? () => _disconnect(context, ref, ws) : null,
              onDelete: () => _delete(context, ref, ws),
              onAdminPanel:
                  ws.isServerAdmin ? () => _openAdmin(context, ref, ws) : null,
              onGardenMembers:
                  ws.isLoggedIn ? () => _openMembers(context, ws) : null,
              onMcpAccess: ws.isLoggedIn
                  ? () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => McpAccessScreen(workspace: ws)))
                  : null,
              onOpenGarden:
                  ws.isLoggedIn ? () => _openGarden(context, ref, ws) : null,
              onNewGarden:
                  ws.isLoggedIn ? () => _newGarden(context, ref, ws) : null,
            ),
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

  /// Rebuilds the whole shell for the newly active workspace and syncs it
  /// right away -- a just-added workspace's database is empty until then.
  void _goHome(BuildContext context, WidgetRef ref) {
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AppShell()),
      (route) => false,
    );
    ref.read(autoSyncControllerProvider.notifier).syncNow();
  }

  Future<void> _activate(
      BuildContext context, WidgetRef ref, String id) async {
    if (ref.read(activeWorkspaceIdNotifierProvider) == id) return;
    if (!await UnsavedChangesGuard.confirmLeaveAll(context)) return;
    await ref.read(activeWorkspaceIdNotifierProvider.notifier).setActive(id);
    if (context.mounted) _goHome(context, ref);
  }

  Future<void> _addRemote(BuildContext context, WidgetRef ref) async {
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
      _goHome(context, ref);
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

  Future<void> _openMembers(BuildContext context, Workspace ws) async {
    final left = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => GardenMembersScreen(workspace: ws)),
    );
    if (left == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.gardenLeft)));
    }
  }

  /// Opens another garden of the same account in its own workspace, reusing
  /// this workspace's session.
  Future<void> _openGarden(
      BuildContext context, WidgetRef ref, Workspace ws) async {
    final List<Garden> gardens;
    try {
      gardens = await const GardenClient()
          .listGardens(serverUrl: ws.serverUrl!, token: ws.token!);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizedErrorMessage(e, context.l10n))));
      }
      return;
    }
    if (!context.mounted) return;
    final picked = await showDialog<Garden>(
      context: context,
      builder: (_) => GardenPickerDialog(gardens: gardens),
    );
    if (picked == null || !context.mounted) return;
    await ref
        .read(workspacesNotifierProvider.notifier)
        .openGardenWorkspace(ws, gardenChoiceFor(picked, context.l10n));
    if (context.mounted) _goHome(context, ref);
  }

  /// Creates an empty garden on [ws]'s server and switches to a new
  /// workspace syncing it.
  Future<void> _newGarden(
      BuildContext context, WidgetRef ref, Workspace ws) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NewGardenDialog(),
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    try {
      final garden = await const GardenClient().createGarden(
          serverUrl: ws.serverUrl!, token: ws.token!, name: name);
      await ref
          .read(workspacesNotifierProvider.notifier)
          .openGardenWorkspace(ws, (id: garden.id, name: garden.name));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizedErrorMessage(e, context.l10n))));
      }
      return;
    }
    if (context.mounted) _goHome(context, ref);
  }

  Future<void> _disconnect(
      BuildContext context, WidgetRef ref, Workspace ws) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.cloud_off_outlined),
        title: Text(ctx.l10n.disconnectWorkspaceTitle(ws.name)),
        content: Text(ctx.l10n.disconnectBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.disconnect),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(workspacesNotifierProvider.notifier).logoutRemote(ws.id);
    }
  }

  Future<void> _delete(
      BuildContext context, WidgetRef ref, Workspace ws) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.delete_outline, color: Theme.of(ctx).colorScheme.error),
        title: Text(ctx.l10n.deleteWorkspaceTitle(ws.name)),
        content: Text(ctx.l10n.deleteWorkspaceBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.deleteAction,
                style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(workspacesNotifierProvider.notifier).removeRemote(ws.id);
    }
  }

  /// Re-checks the account's role against the server before opening the
  /// admin panel -- the cached [Workspace.role] may be stale if another
  /// admin demoted this account since the last login.
  Future<void> _openAdmin(
      BuildContext context, WidgetRef ref, Workspace ws) async {
    String role;
    try {
      final info = await const AdminClient().me(
        serverUrl: ws.serverUrl!,
        token: ws.token!,
      );
      role = info.role;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizedErrorMessage(e, context.l10n))));
      }
      return;
    }

    final updated = ws.copyWith(role: role);
    await ref.read(workspacesNotifierProvider.notifier).upsert(updated);

    if (role != 'admin') {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.adminPermissionLost),
        ));
      }
      return;
    }

    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ServerAdminScreen(workspace: updated)),
      );
    }
  }

  Future<void> _rename(
      BuildContext context, WidgetRef ref, Workspace ws) async {
    final controller = TextEditingController(text: ws.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.renameWorkspace),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration:
              InputDecoration(helperText: ctx.l10n.renameWorkspaceHelper),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(ctx.l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newName != null && newName.isNotEmpty) {
      await ref.read(workspacesNotifierProvider.notifier).rename(ws.id, newName);
    }
  }
}

/// Asks for the new shared garden's name; pops it trimmed, or null.
class _NewGardenDialog extends StatefulWidget {
  const _NewGardenDialog();

  @override
  State<_NewGardenDialog> createState() => _NewGardenDialogState();
}

class _NewGardenDialogState extends State<_NewGardenDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.newSharedGarden),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.newSharedGardenBody),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: 100,
            decoration:
                InputDecoration(labelText: context.l10n.gardenNameLabel),
            onSubmitted: (v) => Navigator.pop(context, v.trim()),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(context.l10n.create),
        ),
      ],
    );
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

class _WorkspaceTile extends StatelessWidget {
  const _WorkspaceTile({
    required this.workspace,
    required this.isActive,
    required this.onTap,
    this.onRename,
    this.onReconnect,
    this.onDisconnect,
    this.onDelete,
    this.onAdminPanel,
    this.onGardenMembers,
    this.onMcpAccess,
    this.onOpenGarden,
    this.onNewGarden,
  });

  final Workspace workspace;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback? onRename;
  final VoidCallback? onReconnect;
  final VoidCallback? onDisconnect;
  final VoidCallback? onDelete;
  final VoidCallback? onAdminPanel;
  final VoidCallback? onGardenMembers;
  final VoidCallback? onMcpAccess;
  final VoidCallback? onOpenGarden;
  final VoidCallback? onNewGarden;

  bool get _isLocal => workspace.type == WorkspaceType.local;

  @override
  Widget build(BuildContext context) {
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
      onTap: onTap,
      trailing: _isLocal
          ? null
          : PopupMenuButton<String>(
              onSelected: (action) {
                switch (action) {
                  case 'rename':
                    onRename?.call();
                  case 'reconnect':
                    onReconnect?.call();
                  case 'disconnect':
                    onDisconnect?.call();
                  case 'delete':
                    onDelete?.call();
                  case 'admin':
                    onAdminPanel?.call();
                  case 'members':
                    onGardenMembers?.call();
                  case 'mcp':
                    onMcpAccess?.call();
                  case 'openGarden':
                    onOpenGarden?.call();
                  case 'newGarden':
                    onNewGarden?.call();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                    value: 'rename', child: Text(context.l10n.rename)),
                if (onReconnect != null)
                  PopupMenuItem(
                      value: 'reconnect',
                      child: Text(context.l10n.reconnect)),
                if (onDisconnect != null)
                  PopupMenuItem(
                      value: 'disconnect',
                      child: Text(context.l10n.disconnect)),
                if (onGardenMembers != null) ...[
                  const PopupMenuDivider(),
                  PopupMenuItem(
                      value: 'members',
                      child: Text(context.l10n.gardenMembers)),
                  if (onMcpAccess != null)
                    PopupMenuItem(
                        value: 'mcp', child: Text(context.l10n.mcpAccess)),
                  if (onOpenGarden != null)
                    PopupMenuItem(
                        value: 'openGarden',
                        child: Text(context.l10n.openGarden)),
                  if (onNewGarden != null)
                    PopupMenuItem(
                        value: 'newGarden',
                        child: Text(context.l10n.newSharedGarden)),
                ],
                if (onAdminPanel != null) ...[
                  const PopupMenuDivider(),
                  PopupMenuItem(
                      value: 'admin',
                      child: Text(context.l10n.serverAdministration)),
                ],
                const PopupMenuDivider(),
                PopupMenuItem(
                    value: 'delete', child: Text(context.l10n.deleteAction)),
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
