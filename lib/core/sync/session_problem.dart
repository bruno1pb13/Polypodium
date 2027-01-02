import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/workspaces/presentation/providers/workspace_providers.dart';
import 'sync_exceptions.dart';

part 'session_problem.g.dart';

/// Why the active workspace can't sync until the user does something about
/// it — as opposed to being offline, which solves itself.
enum SessionProblem {
  /// The server no longer accepts the workspace's token.
  expired,

  /// The account was removed from the workspace's garden.
  gardenAccessDenied;

  static SessionProblem? of(Object error) => switch (error) {
        SessionExpiredException() => expired,
        GardenAccessDeniedException() => gardenAccessDenied,
        _ => null,
      };
}

/// The active workspace's [SessionProblem], if any. Stays until a sync goes
/// through, the user signs in again or another workspace is opened.
@Riverpod(keepAlive: true)
class SessionProblemNotifier extends _$SessionProblemNotifier {
  @override
  SessionProblem? build() {
    final activeId = ref.watch(activeWorkspaceIdNotifierProvider);
    // A new token is a new session.
    ref.watch(workspacesNotifierProvider.select((workspaces) =>
        workspaces.where((w) => w.id == activeId).firstOrNull?.token));
    return null;
  }

  void report(SessionProblem? problem) => state = problem;
}
