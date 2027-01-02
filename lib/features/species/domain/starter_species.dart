import '../../../core/enums.dart';
import '../../../core/utils/string_utils.dart';

/// A common house or garden plant from the app's own short list
/// (assets/data/starter_species.json), with general care values.
///
/// The values are starting points, not measurements: how often to water
/// depends on the pot, the climate and the season. Whatever is filled from
/// here must be presented as a suggestion the user can change.
class StarterSpecies {
  const StarterSpecies({
    required this.scientificName,
    this.synonyms = const [],
    required this.ptNames,
    required this.enNames,
    required this.wateringDays,
    this.light,
    this.humidity,
    this.petToxicity = PetToxicity.unknown,
  });

  factory StarterSpecies.fromJson(Map<String, dynamic> json) => StarterSpecies(
        scientificName: json['scientificName'] as String,
        synonyms: _names(json['synonyms']),
        ptNames: _names(json['pt']),
        enNames: _names(json['en']),
        wateringDays: json['wateringDays'] as int,
        light: LightRequirement.fromName(json['light'] as String?),
        humidity: HumidityLevel.fromName(json['humidity'] as String?),
        petToxicity: PetToxicity.fromName(json['petToxicity'] as String?),
      );

  static List<String> _names(Object? json) =>
      (json as List<dynamic>? ?? const []).cast<String>();

  final String scientificName;

  /// Older scientific names, still common in shops and in other datasets.
  final List<String> synonyms;
  final List<String> ptNames;
  final List<String> enNames;
  final int wateringDays;
  final LightRequirement? light;
  final HumidityLevel? humidity;

  /// For cats and dogs. Unknown in the list unless a reliable source states
  /// it: docs/toxicidade-plantas.md has each plant's.
  final PetToxicity petToxicity;

  List<String> _localNames(String languageCode) =>
      languageCode == 'pt' ? ptNames : enNames;

  List<String> _foreignNames(String languageCode) =>
      languageCode == 'pt' ? enNames : ptNames;

  /// How well [query] (a [StringNormalization.searchKey]) matches, lower is
  /// better; null when it doesn't.
  int? matchRank(String query) {
    int? best;
    for (final name in [
      ...ptNames,
      ...enNames,
      scientificName,
      ...synonyms,
    ]) {
      final rank = searchRank(name.searchKey(), query);
      if (rank != null && (best == null || rank < best)) best = rank;
    }
    return best;
  }

  /// The popular name to show in [languageCode]: the one [query] matches, or
  /// else the most common one.
  String popularName(String languageCode, {String query = ''}) {
    final names = _localNames(languageCode);
    return names.firstWhere((n) => n.searchKey().contains(query),
        orElse: () => names.first);
  }

  /// The name that made [query] match when it isn't one in [languageCode]
  /// nor the scientific name: a name in the other language or a synonym.
  String? matchedAlias(String languageCode, String query) {
    bool matches(String name) => name.searchKey().contains(query);
    if (query.isEmpty ||
        _localNames(languageCode).any(matches) ||
        matches(scientificName)) {
      return null;
    }
    return [..._foreignNames(languageCode), ...synonyms]
        .where(matches)
        .firstOrNull;
  }

  /// Whether [name] is this species' scientific name, or an older one.
  bool hasScientificName(String name) => [scientificName, ...synonyms]
      .any((own) => sameScientificName(own, name));
}

/// Whether two scientific names are of the same species, whatever author
/// either one carries ("Monstera deliciosa" and "Monstera deliciosa Liebm.").
/// Varieties and subspecies are different.
bool sameScientificName(String a, String b) {
  final keyA = _withoutAuthor(a);
  return keyA.isNotEmpty && keyA == _withoutAuthor(b);
}

/// The leading words up to the author, which starts with a capital letter or
/// a parenthesis ("Epipremnum aureum (Linden & André) G.S.Bunting").
String _withoutAuthor(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  final kept = [words.first];
  for (final word in words.skip(1)) {
    if (RegExp(r'^[^a-zà-ÿ×]').hasMatch(word)) break;
    if (word != '×' && word != 'x') kept.add(word);
  }
  return kept.join(' ').toLowerCase();
}

/// 0 when [name] starts with [query], 1 when one of its words does, 2 when it
/// is anywhere else in it, null when it isn't. Both already search keys.
int? searchRank(String name, String query) {
  if (name.startsWith(query)) return 0;
  if (name.contains(' $query')) return 1;
  return name.contains(query) ? 2 : null;
}
