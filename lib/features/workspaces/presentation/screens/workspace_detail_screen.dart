import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/sync/auto_sync_controller.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../../core/utils/byte_format.dart';
import '../../../../core/widgets/adaptive_layout.dart';
import '../../domain/workspace_model.dart';
import '../providers/workspace_providers.dart';
import '../widgets/account_password_dialogs.dart';
import '../widgets/workspace_reconnect.dart';
import '../workspace_actions.dart';
import 'mcp_access_screen.dart';

/// Everything about one garden on this device: its sync state, its people,
/// the server account behind it and how to remove it.
class WorkspaceDetailScreen extends ConsumerWidget {
  const WorkspaceDetailScreen({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ws = ref
        .watch(workspacesNotifierProvider)
        .where((w) => w.id == workspaceId)
        .firstOrNull;
    // Just removed: this screen is on its way out.
    if (ws == null) return const Scaffold();

    final l10n = context.l10n;
    final isActive = ref.watch(activeWorkspaceIdNotifierProvider) == ws.id;
    final isRemote = ws.type == WorkspaceType.remote;
    final error = Theme.of(context).colorScheme.error;

    return Scaffold(
      appBar: AppBar(title: Text(ws.name)),
      body: ReadableListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _StatusCard(workspace: ws, isActive: isActive),
          if (isRemote) ...[
            _SectionTitle(l10n.gardenSectionGarden),
            _Action(
              icon: Icons.edit_outlined,
              title: l10n.renameWorkspace,
              subtitle: l10n.gardenRenameSubtitle,
              onTap: () => renameWorkspace(context, ref, ws),
            ),
            if (ws.isLoggedIn) ...[
              _Action(
                icon: Icons.group_outlined,
                title: l10n.gardenMembers,
                subtitle: l10n.gardenMembersSubtitle,
                onTap: () => openGardenMembers(context, ws),
              ),
              _Action(
                icon: Icons.smart_toy_outlined,
                title: l10n.mcpAccess,
                subtitle: l10n.gardenMcpSubtitle,
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => McpAccessScreen(workspace: ws))),
              ),
              _Action(
                icon: Icons.swap_horiz,
                title: l10n.openGarden,
                subtitle: l10n.gardenOpenOtherSubtitle,
                onTap: () => openOtherGarden(context, ref, ws),
              ),
              _Action(
                icon: Icons.add,
                title: l10n.newSharedGarden,
                subtitle: l10n.gardenNewSubtitle,
                onTap: () => createSharedGarden(context, ref, ws),
              ),
              _SectionTitle(l10n.gardenSectionAccount, detail: ws.userEmail),
              _Action(
                icon: Icons.password,
                title: l10n.changePassword,
                subtitle: l10n.changePasswordSubtitle,
                onTap: () => _changePassword(context, ref, ws),
              ),
              _Action(
                icon: Icons.cloud_off_outlined,
                title: l10n.disconnect,
                subtitle: l10n.gardenDisconnectSubtitle,
                onTap: () => disconnectWorkspace(context, ref, ws),
              ),
              _Action(
                icon: Icons.devices_outlined,
                title: l10n.logoutEverywhere,
                subtitle: l10n.logoutEverywhereSubtitle,
                onTap: () => _logoutEverywhere(context, ref, ws),
              ),
              if (ws.isServerAdmin) ...[
                _SectionTitle(l10n.gardenSectionServer),
                _Action(
                  icon: Icons.admin_panel_settings_outlined,
                  title: l10n.serverAdministration,
                  subtitle: l10n.gardenAdminSubtitle,
                  onTap: () => openServerAdmin(context, ref, ws),
                ),
              ],
            ],
            const Divider(height: 32),
            _Action(
              icon: Icons.delete_outline,
              title: l10n.gardenRemoveFromDevice,
              subtitle: l10n.gardenRemoveSubtitle,
              color: error,
              onTap: () => _remove(context, ref, ws, isActive: isActive),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Workspace ws,
      {required bool isActive}) async {
    final navigator = Navigator.of(context);
    final removed = await removeWorkspace(context, ref, ws);
    // Removing the open garden already went home.
    if (removed && !isActive && navigator.mounted) navigator.pop();
  }

  Future<void> _changePassword(
      BuildContext context, WidgetRef ref, Workspace ws) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (ctx) => NewPasswordDialog(
        title: ctx.l10n.changePassword,
        body: ctx.l10n.changePasswordSubtitle,
        confirmLabel: ctx.l10n.changePassword,
        asksCurrent: true,
        onSubmit: (current, password) => ref
            .read(workspacesNotifierProvider.notifier)
            .changePassword(ws.id,
                currentPassword: current, newPassword: password),
      ),
    );
    if (changed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.passwordChanged)));
    }
  }

  Future<void> _logoutEverywhere(
      BuildContext context, WidgetRef ref, Workspace ws) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.devices_outlined),
        title: Text(ctx.l10n.logoutEverywhereTitle),
        content: SingleChildScrollView(
            child: Text(ctx.l10n.logoutEverywhereBody(ws.userEmail ?? ''))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.logoutEverywhere),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    Object? error;
    try {
      await ref
          .read(workspacesNotifierProvider.notifier)
          .logoutEverywhere(ws.id);
    } catch (e) {
      error = e;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error == null
            ? context.l10n.logoutEverywhereDone
            : localizedErrorMessage(error, context.l10n))));
  }
}

class _StatusCard extends ConsumerWidget {
  const _StatusCard({required this.workspace, required this.isActive});

  final Workspace workspace;
  final bool isActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final isRemote = workspace.type == WorkspaceType.remote;
    final usage = ref.watch(workspaceDiskUsageProvider(workspace.id)).value;
    // Only the open garden syncs, so only its state is known.
    final syncs = isActive && workspace.isLoggedIn;
    final sync = syncs ? ref.watch(syncNotifierProvider) : null;
    final pending = syncs ? ref.watch(pendingSyncCountProvider).value : null;
    final lastSync = workspace.lastSyncAt?.toLocal();

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Fact(
              l10n.gardenStatus,
              switch ((isRemote, workspace.isLoggedIn)) {
                (false, _) => l10n.dataOnlyOnDevice,
                (true, true) => l10n.gardenStatusConnected,
                (true, false) => l10n.gardenStatusDisconnected,
              },
            ),
            if (isRemote) ...[
              _Fact(
                l10n.gardenLastSync,
                [
                  if (lastSync == null)
                    l10n.gardenNeverSynced
                  else
                    DateFormat.yMMMd(locale).add_Hm().format(lastSync),
                  if (pending != null)
                    pending == 0
                        ? l10n.allSynced
                        : l10n.pendingEventsCount(pending),
                ].join(' · '),
              ),
              if (workspace.serverUrl != null)
                _Fact(l10n.gardenServerAddress, workspace.serverUrl!),
            ],
            if (usage != null)
              _Fact(
                l10n.gardenSpaceUsed,
                l10n.diskUsage(formatBytes(usage.total, locale),
                    formatBytes(usage.photos, locale)),
              ),
            if (sync?.hasError ?? false)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  localizedErrorMessage(sync!.error!, l10n),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (!isActive)
              FilledButton.icon(
                icon: const Icon(Icons.login),
                label: Text(l10n.gardenOpenThis),
                onPressed: () => activateWorkspace(context, ref, workspace.id),
              )
            else
              Text(l10n.gardenOpenNow,
                  style: Theme.of(context).textTheme.bodySmall),
            if (syncs)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: FilledButton.icon(
                  onPressed: sync!.isLoading
                      ? null
                      : () => ref.read(syncNotifierProvider.notifier).sync(),
                  icon: sync.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.sync),
                  label: Text(sync.isLoading ? l10n.syncing : l10n.syncNow),
                ),
              ),
            if (isRemote && !workspace.isLoggedIn)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.lock_open_outlined),
                  label: Text(l10n.sessionSignInAgain),
                  onPressed: () => _reconnect(context, ref),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _reconnect(BuildContext context, WidgetRef ref) async {
    final autoSync = ref.read(autoSyncControllerProvider.notifier);
    final signedIn = await showWorkspaceReconnect(context, ref, workspace);
    if (signedIn && isActive) await autoSync.syncNow();
  }
}

/// A label over its value.
class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            Text(value),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.detail});

  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          detail == null ? title : '$title · $detail',
          style: theme.textTheme.titleSmall
              ?.copyWith(color: theme.colorScheme.primary),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: TextStyle(color: color)),
        subtitle: Text(subtitle),
        onTap: onTap,
      );
}
