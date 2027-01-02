import 'package:intl/intl.dart';

import '../../../../core/enums.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entry_model.dart';

/// Calendar months (1–12) in which [entries] record a flowering.
Set<int> bloomMonths(Iterable<EntryModel> entries) => {
      for (final e in entries)
        if (e.type == EntryType.bloom) e.date.toLocal().month,
    };

/// "set, out, nov".
String formatMonths(AppLocalizations l10n, Iterable<int> months) {
  final format = DateFormat.MMM(l10n.localeName);
  return (months.toList()..sort())
      .map((m) => format.format(DateTime(2000, m)))
      .join(', ');
}

/// When the plant flowered, next to when its species usually does
/// ([speciesMonths], empty when unknown). Null without flowering entries.
String? bloomSummary(AppLocalizations l10n, Iterable<EntryModel> entries,
    Iterable<int> speciesMonths) {
  final seen = bloomMonths(entries);
  if (seen.isEmpty) return null;
  final flowered = l10n.bloomSeenIn(formatMonths(l10n, seen));
  if (speciesMonths.isEmpty) return flowered;
  final usual = l10n.bloomSpeciesIn(formatMonths(l10n, speciesMonths));
  final outside = seen.difference(speciesMonths.toSet());
  return [
    flowered,
    usual,
    if (outside.length == seen.length) l10n.bloomOutOfSeason,
  ].join(' ');
}
