import 'package:shared_preferences/shared_preferences.dart';

/// Remembers, per workspace, when it was last exported to a backup and when
/// the reminder to do so was last put off.
class LastBackupStore {
  const LastBackupStore(this._prefs);

  final SharedPreferences _prefs;

  static String _key(String workspaceId) => 'last_backup_at_$workspaceId';

  static String _putOffKey(String workspaceId) =>
      'backup_reminder_put_off_at_$workspaceId';

  DateTime? load(String workspaceId) => _date(_key(workspaceId));

  DateTime? loadPutOff(String workspaceId) => _date(_putOffKey(workspaceId));

  DateTime? _date(String key) {
    final millis = _prefs.getInt(key);
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> savePutOff(String workspaceId, DateTime when) =>
      _prefs.setInt(_putOffKey(workspaceId), when.millisecondsSinceEpoch);

  Future<void> save(String workspaceId, DateTime when) =>
      _prefs.setInt(_key(workspaceId), when.millisecondsSinceEpoch);
}
