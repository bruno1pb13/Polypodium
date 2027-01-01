import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/starter_species.dart';

const starterSpeciesAsset = 'assets/data/starter_species.json';

List<StarterSpecies> parseStarterSpecies(String json) => [
      for (final item in jsonDecode(json) as List<dynamic>)
        StarterSpecies.fromJson(item as Map<String, dynamic>),
    ];

/// The common plants the app knows by itself, most popular first. Empty if
/// the asset can't be read: it only adds suggestions.
final starterSpeciesProvider =
    FutureProvider<List<StarterSpecies>>((ref) async {
  try {
    // The provider already keeps the result.
    return parseStarterSpecies(
        await rootBundle.loadString(starterSpeciesAsset, cache: false));
  } catch (_) {
    return const [];
  }
});
