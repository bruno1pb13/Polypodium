import 'package:flutter/foundation.dart';

/// Moves of agenda tasks the user made on this device: the task is due on
/// [until] instead of when its schedule says.
@immutable
class AgendaPostponement {
  const AgendaPostponement({required this.until, required this.doneAt});

  /// Local midnight of the day the task is now due.
  final DateTime until;

  /// When the care had last been done, or null if never. Once it is done
  /// again the postponement is over.
  final DateTime? doneAt;

  @override
  bool operator ==(Object other) =>
      other is AgendaPostponement &&
      other.until == until &&
      other.doneAt == doneAt;

  @override
  int get hashCode => Object.hash(until, doneAt);
}

/// The postponements in force, by [AgendaTask.key].
@immutable
class AgendaPostponements {
  const AgendaPostponements([this.byTask = const {}]);

  final Map<String, AgendaPostponement> byTask;

  /// The day the task [key], last done at [doneAt], was postponed to; null
  /// when it follows its schedule.
  DateTime? untilOf(String key, DateTime? doneAt) {
    final postponement = byTask[key];
    if (postponement == null || !_same(postponement.doneAt, doneAt)) {
      return null;
    }
    return postponement.until;
  }

  /// Whether the task [key], last done at [doneAt], was put off to a day
  /// after [now]'s.
  bool isPutOff(String key, DateTime? doneAt, DateTime now) =>
      untilOf(key, doneAt)
          ?.isAfter(DateTime(now.year, now.month, now.day, 23, 59, 59)) ??
      false;

  static bool _same(DateTime? a, DateTime? b) =>
      a == null ? b == null : b != null && a.isAtSameMomentAs(b);

  /// Long past, a postponement only takes space: by then the task is overdue
  /// whichever day it counts from.
  static const _keptDays = 90;

  Map<String, dynamic> toJson({DateTime? now}) {
    final oldest =
        (now ?? DateTime.now()).subtract(const Duration(days: _keptDays));
    return {
      for (final MapEntry(:key, :value) in byTask.entries)
        if (value.until.isAfter(oldest))
          key: {
            'until': value.until.toIso8601String(),
            if (value.doneAt != null) 'doneAt': value.doneAt!.toIso8601String(),
          },
    };
  }

  /// Lenient: what can't be read is left out.
  factory AgendaPostponements.fromJson(Object? json) {
    if (json is! Map) return const AgendaPostponements();
    final byTask = <String, AgendaPostponement>{};
    for (final MapEntry(:key, :value) in json.entries) {
      if (key is! String || value is! Map) continue;
      final until = DateTime.tryParse('${value['until']}');
      if (until == null) continue;
      byTask[key] = AgendaPostponement(
        until: until,
        doneAt: DateTime.tryParse('${value['doneAt']}'),
      );
    }
    return AgendaPostponements(byTask);
  }
}
