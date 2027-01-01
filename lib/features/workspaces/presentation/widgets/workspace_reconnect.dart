import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../data/workspace_auth_client.dart';
import '../../domain/workspace_model.dart';
import '../providers/workspace_providers.dart';
import 'workspace_login_dialog.dart';

/// Asks for the password of [workspace]'s account and renews its session,
/// keeping its data. True when the user signed in.
Future<bool> showWorkspaceReconnect(
    BuildContext context, WidgetRef ref, Workspace workspace) async {
  final workspaces = ref.read(workspacesNotifierProvider.notifier);
  return await showDialog<bool>(
        context: context,
        builder: (_) => WorkspaceLoginDialog(
          title: context.l10n.reconnectWorkspace(workspace.name),
          serverUrlEditable: false,
          initialServerUrl: workspace.serverUrl,
          initialEmail: workspace.userEmail,
          checkServer: const WorkspaceAuthClient().checkServer,
          onSubmit: (serverUrl, email, password) => workspaces
              .reconnectRemote(workspace.id, password, email: email),
        ),
      ) ??
      false;
}
