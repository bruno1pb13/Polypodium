import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/sync/auto_sync_controller.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/unsaved_changes_guard.dart';
import '../../admin/data/admin_client.dart';
import '../../admin/presentation/screens/server_admin_screen.dart';
import '../data/garden_client.dart';
import '../domain/garden.dart';
import '../domain/workspace_model.dart';
import 'providers/workspace_providers.dart';
import 'screens/garden_members_screen.dart';
import 'widgets/garden_picker_dialog.dart';

// What can be done to a workspace, shared by the list's quick menu and the
// workspace's own screen.

/// Rebuilds the whole shell for the newly active workspace and syncs it
/// right away -- a just-added workspace's database is empty until then.
void openWorkspaceHome(BuildContext context, WidgetRef ref) {
  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const AppShell()),
    (route) => false,
  );
  ref.read(autoSyncControllerProvider.notifier).syncNow();
}

Future<void> activateWorkspace(
    BuildContext context, WidgetRef ref, String id) async {
  if (ref.read(activeWorkspaceIdNotifierProvider) == id) return;
  if (!await UnsavedChangesGuard.confirmLeaveAll(context)) return;
  await ref.read(activeWorkspaceIdNotifierProvider.notifier).setActive(id);
  if (context.mounted) openWorkspaceHome(context, ref);
}

Future<void> openGardenMembers(BuildContext context, Workspace ws) async {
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
Future<void> openOtherGarden(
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
  if (!await UnsavedChangesGuard.confirmLeaveAll(context)) return;
  if (!context.mounted) return;
  final picked = await showDialog<Garden>(
    context: context,
    builder: (_) => GardenPickerDialog(gardens: gardens),
  );
  if (picked == null || !context.mounted) return;
  await ref
      .read(workspacesNotifierProvider.notifier)
      .openGardenWorkspace(ws, gardenChoiceFor(picked, context.l10n),
          defaultName: context.l10n.myGarden);
  if (context.mounted) openWorkspaceHome(context, ref);
}

/// Creates an empty garden on [ws]'s server and switches to a new
/// workspace syncing it.
Future<void> createSharedGarden(
    BuildContext context, WidgetRef ref, Workspace ws) async {
  if (!await UnsavedChangesGuard.confirmLeaveAll(context)) return;
  if (!context.mounted) return;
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
  if (context.mounted) openWorkspaceHome(context, ref);
}

Future<void> disconnectWorkspace(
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

/// Removes [ws] and its data from this device. True when the user went
/// ahead with it; removing the open one goes home to the local garden.
Future<bool> removeWorkspace(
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
  if (confirm != true) return false;
  final wasActive = ref.read(activeWorkspaceIdNotifierProvider) == ws.id;
  await ref.read(workspacesNotifierProvider.notifier).removeRemote(ws.id);
  if (wasActive && context.mounted) openWorkspaceHome(context, ref);
  return true;
}

/// Re-checks the account's role against the server before opening the
/// admin panel -- the cached [Workspace.role] may be stale if another
/// admin demoted this account since the last login.
Future<void> openServerAdmin(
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

  // Read again: the session may have been renewed while the server answered.
  final workspaces = ref.read(workspacesNotifierProvider.notifier);
  final updated = workspaces.getById(ws.id).copyWith(role: role);
  await workspaces.upsert(updated);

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

Future<void> renameWorkspace(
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
