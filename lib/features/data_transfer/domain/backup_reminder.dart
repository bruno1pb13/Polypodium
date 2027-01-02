/// Gardens smaller than this are quick to type in again.
const backupReminderMinPlants = 10;

const backupReminderInterval = Duration(days: 30);

/// Whether to suggest a backup of a garden that only exists on this device.
/// Without any backup, the time counts from the oldest plant; putting the
/// reminder off also holds it for [backupReminderInterval].
bool isBackupReminderDue({
  required Iterable<DateTime> plantsCreatedAt,
  required DateTime? lastBackup,
  required DateTime? putOffAt,
  required DateTime now,
}) {
  if (plantsCreatedAt.length < backupReminderMinPlants) return false;
  final since = lastBackup ??
      plantsCreatedAt.reduce((a, b) => a.isBefore(b) ? a : b);
  bool isOld(DateTime date) => now.difference(date) >= backupReminderInterval;
  return isOld(since) && (putOffAt == null || isOld(putOffAt));
}
