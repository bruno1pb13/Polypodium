import '../data/external_species_repository.dart';
import 'species_model.dart';
import 'starter_species.dart';

/// Something the species field can be set to.
sealed class SpeciesOption {
  const SpeciesOption();

  String get popularName;

  /// Empty when unknown.
  String get scientificName;

  /// What the field shows once the option is chosen.
  String get label => speciesLabel(popularName, scientificName);
}

/// A species already in the garden.
class SavedSpeciesOption extends SpeciesOption {
  const SavedSpeciesOption(this.species);

  final SpeciesModel species;

  @override
  String get popularName => species.popularName;

  @override
  String get scientificName => species.scientificName;
}

/// A common plant from the app's own list, with care suggestions.
class StarterSpeciesOption extends SpeciesOption {
  const StarterSpeciesOption(this.starter,
      {required this.popularName, this.alias});

  final StarterSpecies starter;

  @override
  final String popularName;

  /// Another name the search matched, shown to explain the result.
  final String? alias;

  @override
  String get scientificName => starter.scientificName;
}

/// A species from the Flora do Brasil dataset: names only.
class FloraSpeciesOption extends SpeciesOption {
  const FloraSpeciesOption(this.species);

  final ExternalSpecies species;

  @override
  String get popularName => species.popularName;

  @override
  String get scientificName => species.scientificName;
}

/// The typed text itself.
class CustomSpeciesOption extends SpeciesOption {
  const CustomSpeciesOption(this.popularName);

  @override
  final String popularName;

  @override
  String get scientificName => '';
}
