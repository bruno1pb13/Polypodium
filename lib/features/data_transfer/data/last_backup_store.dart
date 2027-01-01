import 'package:shared_preferences/shared_preferences.dart';

/// Remembers, per workspace, when it was last exported to a backup.
class LastBackupStore {
  const LastBackupStore(this._prefs);

  final SharedPreferences _prefs;

  static String _key(String workspaceId) => 'last_backup_at_$workspaceId';

  DateTime? load(String workspaceId) {
    final millis = _prefs.getInt(_key(workspaceId));
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> save(String workspaceId, DateTime when) =>
      _prefs.setInt(_key(workspaceId), when.millisecondsSinceEpoch);
}
