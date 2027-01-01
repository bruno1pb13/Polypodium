import '../../../core/enums.dart';
import 'entry_model.dart';

/// Plants whose latest entry of [type] (pest or chlorosis) reports it as
/// still there, i.e. with a severity above 0. [entries] are newest first.
Set<String> plantsWithActiveCondition(
    List<EntryModel> entries, EntryType type) {
  final seen = <String>{};
  final active = <String>{};
  for (final e in entries) {
    if (e.type != type || !seen.add(e.plantId)) continue;
    if ((e.numericValue ?? 1) > 0) active.add(e.plantId);
  }
  return active;
}
