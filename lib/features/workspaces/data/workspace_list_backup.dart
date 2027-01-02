import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../domain/workspace_model.dart';
import 'workspace_repository.dart';

/// Android's backup leaves the preferences out, because of the login tokens
/// in them. This keeps a copy of the workspace list without tokens next to
/// the databases, which are backed up: without it a restored phone wouldn't
/// know which database belongs to which workspace.
class WorkspaceListBackup {
  WorkspaceListBackup(this._dir);

  final Directory _dir;

  static const fileName = 'workspaces_backup.json';

  File get _file => File(p.join(_dir.path, fileName));

  String? _written;

  Future<void> save(List<Workspace> workspaces, String activeId) async {
    final text = jsonEncode({
      'activeId': activeId,
      'workspaces': [
        for (final w in workspaces)
          // The device id too: the phone this came from may still be in use.
          w.copyWith(token: null, deviceId: null, lastSyncAt: null).toJson(),
      ],
    });
    if (text == _written) return;
    // Renamed into place, so that a backup never picks up half a file.
    final temporary = File('${_file.path}.tmp');
    await temporary.writeAsString(text, flush: true);
    await temporary.rename(_file.path);
    _written = text;
  }

  /// Brings the list back after a restore, when [repository] has none.
  /// Remote workspaces come back disconnected.
  Future<void> restoreInto(WorkspaceRepository repository) async {
    if (!repository.needsBootstrap() || repository.hasLegacySession()) return;
    if (!await _file.exists()) return;
    final data =
        jsonDecode(await _file.readAsString()) as Map<String, dynamic>;
    final workspaces = [
      for (final w in data['workspaces'] as List<dynamic>)
        Workspace.fromJson(w as Map<String, dynamic>),
    ];
    if (!workspaces.any((w) => w.id == Workspace.localId)) return;
    await repository.saveActiveId(data['activeId'] as String);
    await repository.saveAll(workspaces);
  }
}
