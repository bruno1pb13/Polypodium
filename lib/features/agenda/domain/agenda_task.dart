import '../../../core/enums.dart';
import '../../../core/utils/date_utils.dart';
import '../../plants/domain/plant_model.dart';
import '../../reminders/domain/reminder_model.dart';
import 'agenda_postponements.dart';

enum AgendaTaskKind { irrigation, pesticide, care }

enum AgendaBucket { overdue, today, upcoming }

/// One pending care task of a plant, due on [dueDate].
class AgendaTask {
  final PlantWithSpecies plant;
  final AgendaTaskKind kind;
  final EntryType entryType;

  /// Local midnight of the calendar day the task is due.
  final DateTime dueDate;

  /// Positive = days overdue, 0 = due today, negative = days until due.
  final int daysRelative;

  /// Days between one time and the next.
  final int? intervalDays;

  /// When it was last done, if ever.
  final DateTime? doneAt;

  /// Whether [dueDate] is a day the user moved the task to.
  final bool isPostponed;

  const AgendaTask({
    required this.plant,
    required this.kind,
    required this.entryType,
    required this.dueDate,
    required this.daysRelative,
    this.intervalDays,
    this.doneAt,
    this.isPostponed = false,
  });

  /// Identifies the task across rebuilds of the agenda.
  String get key => keyOf(plant.plant.id, kind, entryType);

  static String keyOf(String plantId, AgendaTaskKind kind, EntryType type) =>
      '$plantId-${kind.name}-${type.name}';

  /// The day [days] after the task is due, or after today if that has
  /// already passed.
  DateTime dayAfter(int days) {
    final now = DateTime.now();
    final from = isDue ? now : dueDate;
    return DateTime(from.year, from.month, from.day + days);
  }

  AgendaBucket get bucket => daysRelative > 0
      ? AgendaBucket.overdue
      : daysRelative == 0
          ? AgendaBucket.today
          : AgendaBucket.upcoming;

  /// Overdue or due today.
  bool get isDue => daysRelative >= 0;
}

/// How far ahead the agenda looks, in days after today.
const agendaHorizonDays = 7;

/// Every pending task of the active plants, due up to [agendaHorizonDays]
/// days from today: irrigation, pesticide reapplication and enabled
/// recurring reminders. Sorted most overdue first, then by due date; ties
/// by task kind and plant nickname.
///
/// Tasks in [postponements] are due on the day they were moved to.
///
/// The due-date math is the one the plant model and [ReminderStatus] already
/// do (calendar days, like the notifications).
List<AgendaTask> buildAgendaTasks({
  required List<PlantWithSpecies> plants,
  required List<ReminderStatus> reminders,
  AgendaPostponements postponements = const AgendaPostponements(),
}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime dayAt(int daysRelative) =>
      DateTime(today.year, today.month, today.day - daysRelative);
  bool inRange(int daysRelative) => daysRelative >= -agendaHorizonDays;

  final active = {
    for (final p in plants)
      if (p.plant.isActive) p.plant.id: p,
  };

  final tasks = <AgendaTask>[];
  void add(
    PlantWithSpecies plant,
    AgendaTaskKind kind,
    EntryType type,
    int daysRelative, {
    required int? intervalDays,
    required DateTime? doneAt,
  }) {
    AgendaTask task(int days, {required bool isPostponed}) => AgendaTask(
          plant: plant,
          kind: kind,
          entryType: type,
          dueDate: dayAt(days),
          daysRelative: days,
          intervalDays: intervalDays,
          doneAt: doneAt,
          isPostponed: isPostponed,
        );
    var result = task(daysRelative, isPostponed: false);
    if (postponements.untilOf(result.key, doneAt) case final until?) {
      final days = calendarDaysBetween(until, now);
      // Never brings a task forward.
      if (days < daysRelative) result = task(days, isPostponed: true);
    }
    if (inRange(result.daysRelative)) tasks.add(result);
  }

  for (final p in active.values) {
    final irrigation = p.daysRelativeToSchedule;
    if (irrigation != null) {
      add(p, AgendaTaskKind.irrigation, EntryType.irrigation, irrigation,
          intervalDays: p.effectiveFrequencyDays,
          doneAt: p.plant.lastIrrigatedAt);
    }
    final pesticide = p.pesticideDaysRelative;
    if (pesticide != null) {
      add(p, AgendaTaskKind.pesticide, EntryType.pesticide, pesticide,
          intervalDays: p.plant.pesticideReapplicationDays,
          doneAt: p.plant.lastPesticideAppliedAt);
    }
  }

  for (final status in reminders) {
    if (!status.reminder.enabled) continue;
    final plant = active[status.reminder.plantId];
    if (plant == null) continue;
    add(plant, AgendaTaskKind.care, status.reminder.entryType,
        status.daysRelative(now),
        intervalDays: status.reminder.intervalDays, doneAt: status.lastDoneAt);
  }

  tasks.sort((a, b) {
    final byDays = b.daysRelative.compareTo(a.daysRelative);
    if (byDays != 0) return byDays;
    final byKind = a.kind.index.compareTo(b.kind.index);
    if (byKind != 0) return byKind;
    final byName = a.plant.plant.nickname
        .toLowerCase()
        .compareTo(b.plant.plant.nickname.toLowerCase());
    if (byName != 0) return byName;
    return a.entryType.index.compareTo(b.entryType.index);
  });
  return tasks;
}
