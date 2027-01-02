import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/workspaces/domain/workspace_paths.dart';
import '../../features/workspaces/presentation/providers/workspace_providers.dart';
import 'app_database.dart';

part 'database_provider.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  // Only what the database depends on: reopening it on a rename or a login
  // would pull it from under a running sync.
  final (fileName, deviceId) = ref.watch(activeWorkspaceProvider
      .select((w) => (dbFileNameFor(w), w.deviceId)));
  final db = AppDatabase(fileName: fileName, deviceId: deviceId);
  ref.onDispose(db.close);
  return db;
}
