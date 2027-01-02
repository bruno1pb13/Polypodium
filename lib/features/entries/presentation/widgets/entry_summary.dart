import 'package:intl/intl.dart';

import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../domain/entry_details.dart';
import '../../domain/entry_model.dart';
import 'harvest_format.dart';

typedef EntrySummary = (String emoji, String text);

/// What an entry recorded besides its note, as an emoji and a text. Null when
/// there is nothing to add. [full] spells out every product with its dose
/// and the harvests during the carência, for where there is nowhere to tap
/// for more.
EntrySummary? entrySummary(AppLocalizations l10n, EntryModel entry,
    {bool full = false}) {
  final nv = entry.numericValue;
  final details = entry.details;

  return switch (entry.type) {
    EntryType.height when nv != null => ('📏', '${_fmt(nv)} cm'),
    EntryType.chlorosis when nv != null => nv.toInt() == 0
        ? ('💚', l10n.chlorosisCured)
        : ('🟡', _severityLabel(l10n, nv.toInt())),
    EntryType.pest => _pestSummary(l10n, details as PestDetails?, nv),
    EntryType.irrigation when nv != null => (
        '💧',
        _irrigationLabel(l10n, nv.toInt())
      ),
    EntryType.fertilizer =>
      _fertilizerSummary(l10n, details as FertilizerDetails?, full),
    EntryType.pruning when details is PruningDetails => (
        '✂️',
        _pruningLabel(l10n, details.reason)
      ),
    EntryType.pesticide =>
      _pesticideSummary(l10n, details as PesticideDetails?, entry.date, full),
    EntryType.repotting =>
      _repottingSummary(l10n, details as RepottingDetails?),
    EntryType.harvest
        when details is HarvestDetails && details.quantity != null =>
      (
        EntryType.harvest.emoji,
        formatHarvestAmount(l10n, details.quantity!, details.unit),
      ),
    EntryType.bloom when details is BloomDetails && details.stage != null =>
      (EntryType.bloom.emoji, details.stage!.label(l10n)),
    EntryType.observation when nv != null => (
        _healthEmoji(nv.toInt()),
        '${l10n.healthSummary(nv.toInt())} — ${_healthLabel(l10n, nv.toInt())}',
      ),
    _ => null,
  };
}

EntrySummary? _pestSummary(
    AppLocalizations l10n, PestDetails? details, double? nv) {
  if (nv != null && nv.toInt() == 0) return ('✅', l10n.pestEradicated);
  final pestType = details?.pestType;
  final parts = [
    if (pestType != null && pestType.isNotEmpty) pestType,
    if (nv != null) _severityLabel(l10n, nv.toInt()),
  ];
  if (parts.isEmpty) return null;
  return ('🐛', parts.join(' · '));
}

EntrySummary? _fertilizerSummary(
    AppLocalizations l10n, FertilizerDetails? details, bool full) {
  final products = details?.products ?? const [];
  if (products.isEmpty) return null;
  if (full || products.length == 1) {
    String text(FertilizerProduct p) =>
        p.dose == null ? p.name : '${p.name} · ${_fmt(p.dose!)} ml';
    return ('🌱', products.map(text).join(', '));
  }
  return ('🌱', l10n.productsCount(products.length));
}

EntrySummary? _pesticideSummary(
    AppLocalizations l10n, PesticideDetails? details, DateTime date, bool full) {
  if (details == null) return null;
  final products = details.products;
  if (full) {
    if (products.isEmpty) return null;
    String text(PesticideProduct p) =>
        (p.dose ?? '').isEmpty ? p.name : '${p.name} · ${p.dose}';
    return ('🧪', products.map(text).join(', '));
  }
  final recurrenceDays = details.recurrenceDays;

  final productsPart = switch (products) {
    [] => null,
    [final p] => p.name,
    _ => l10n.productsCount(products.length),
  };

  // Only worth showing while the next application is still ahead; on older
  // entries that date has long passed.
  final nextDate = recurrenceDays != null
      ? date.add(Duration(days: recurrenceDays))
      : null;
  final nextPart = nextDate != null && nextDate.isAfter(DateTime.now())
      ? l10n.nextPesticideApplication(
          DateFormat.yMd(l10n.localeName).format(nextDate))
      : null;

  final parts = [
    if (productsPart != null && productsPart.isNotEmpty) productsPart,
    if (nextPart != null) nextPart,
  ];
  if (parts.isEmpty) return null;
  return ('🧪', parts.join(' · '));
}

EntrySummary? _repottingSummary(
    AppLocalizations l10n, RepottingDetails? details) {
  if (details == null) return null;
  final diameter = details.potDiameterCm;
  final parts = [
    if (details.toPotName case final pot? when pot.isNotEmpty)
      l10n.repottingMovedToPot(pot)
    else if (details.isRemovalFromPot)
      l10n.repottingRemovedFromPot,
    if (diameter != null) l10n.potDiameterSummary(_fmt(diameter)),
    if (details.potMaterial != null) details.potMaterial!.label(l10n),
    if (details.newSoilName case final soil? when soil.isNotEmpty) soil,
  ];
  if (parts.isEmpty) return null;
  return (EntryType.repotting.emoji, parts.join(' · '));
}

String _fmt(double v) =>
    v == v.truncateToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

String _irrigationLabel(AppLocalizations l10n, int v) => switch (v) {
      1 => l10n.irrigationScarce,
      2 => l10n.irrigationModerate,
      3 => l10n.irrigationIntense,
      _ => '$v',
    };

String _severityLabel(AppLocalizations l10n, int v) => switch (v) {
      1 => l10n.severityMild,
      2 => l10n.severityModerate,
      3 => l10n.severitySevere,
      _ => '$v',
    };

String _pruningLabel(AppLocalizations l10n, String? key) => switch (key) {
      'formacao' => l10n.pruningFormation,
      'limpeza' => l10n.pruningCleaning,
      'rejuvenescimento' => l10n.pruningRejuvenation,
      'colheita' => l10n.pruningHarvest,
      _ => key ?? '',
    };

String _healthEmoji(int score) => switch (score) {
      1 => '🔴',
      2 => '🟠',
      3 => '🟡',
      4 => '🟢',
      5 => '💚',
      _ => '',
    };

String _healthLabel(AppLocalizations l10n, int score) => switch (score) {
      1 => l10n.healthCritical,
      2 => l10n.healthBad,
      3 => l10n.healthRegular,
      4 => l10n.healthGood,
      5 => l10n.healthExcellent,
      _ => '',
    };
