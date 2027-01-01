import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/workspaces/presentation/providers/workspace_providers.dart';
import '../../features/workspaces/presentation/screens/workspaces_screen.dart';
import '../../features/workspaces/presentation/widgets/workspace_reconnect.dart';
import '../l10n/l10n.dart';
import '../sync/auto_sync_controller.dart';
import '../sync/session_problem.dart';
import 'app_strip.dart';
import 'root_navigator.dart';

/// Says that the active workspace stopped syncing for a reason only the user
/// can solve, and leads to the solution: signing in again or, when the
/// account lost the garden, the workspaces screen.
class SessionProblemBanner extends ConsumerWidget {
  const SessionProblemBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problem = ref.watch(sessionProblemNotifierProvider);
    final activeId = ref.watch(activeWorkspaceIdNotifierProvider);
    // Not activeWorkspaceProvider, which doesn't follow a rename.
    ref.watch(workspacesNotifierProvider);
    final workspace =
        ref.read(workspacesNotifierProvider.notifier).getById(activeId);
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;

    return AppStrip(
      message: switch (problem) {
        null => null,
        SessionProblem.expired => l10n.sessionExpiredBanner(workspace.name),
        SessionProblem.gardenAccessDenied =>
          l10n.gardenAccessBanner(workspace.name),
      },
      icon: problem == SessionProblem.gardenAccessDenied
          ? Icons.no_accounts_outlined
          : Icons.lock_clock_outlined,
      background: cs.errorContainer,
      foreground: cs.onErrorContainer,
      actionLabel: problem == SessionProblem.gardenAccessDenied
          ? l10n.gardenAccessOpenWorkspaces
          : l10n.sessionSignInAgain,
      onAction: () async {
        final navigator = ref.read(rootNavigatorKeyProvider).currentState;
        if (navigator == null) return;
        if (problem == SessionProblem.gardenAccessDenied) {
          await navigator.push(MaterialPageRoute<void>(
              builder: (_) => const WorkspacesScreen()));
          return;
        }
        final autoSync = ref.read(autoSyncControllerProvider.notifier);
        if (await showWorkspaceReconnect(navigator.context, ref, workspace)) {
          await autoSync.syncNow();
        }
      },
    );
  }
}
