import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/features/entries/domain/active_conditions.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';
import 'package:polypodium/features/plants/domain/plant_filters.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/species/domain/species_model.dart';

void main() {
  PlantWithSpecies plant(String id,
          {String? locationId,
          String? potId,
          PetToxicity toxicity = PetToxicity.unknown}) =>
      PlantWithSpecies(
        plant: PlantModel(
          id: id,
          speciesId: 's1',
          nickname: id,
          soilId: 'loamy',
          locationId: locationId,
          potId: potId,
          acquisitionDate: DateTime(2024),
          createdAt: DateTime(2024),
        ),
        species: SpeciesModel(
          id: 's1',
          popularName: 'Samambaia',
          scientificName: 'Polypodium vulgare',
          petToxicity: toxicity,
          defaultIrrigationFrequencyDays: 3,
          recommendedSoilIds: const [],
          createdAt: DateTime(2024),
        ),
      );

  final plants = [
    plant('a', locationId: 'varanda', potId: 'v1', toxicity: PetToxicity.toxic),
    plant('b', locationId: 'sala', toxicity: PetToxicity.nonToxic),
    plant('c', toxicity: PetToxicity.toxic),
  ];

  List<String> ids(PlantFilters f, {Set<String> pest = const {}}) => [
        for (final p in plants)
          if (f.matches(p, withPest: pest, withChlorosis: const {})) p.plant.id,
      ];

  test('without filters everything matches', () {
    expect(ids(const PlantFilters()), ['a', 'b', 'c']);
  });

  test('choices of a kind add up, kinds narrow each other', () {
    final places =
        const PlantFilters().toggleLocation('varanda').toggleLocation('sala');
    expect(ids(places), ['a', 'b']);
    expect(ids(places.toggleToxicity(PetToxicity.toxic)), ['a']);
    expect(places.count, 2);
  });

  test('"none" stands for plants without a location or pot', () {
    expect(ids(const PlantFilters().toggleLocation(PlantFilters.none)), ['c']);
    expect(ids(const PlantFilters().togglePot(PlantFilters.none)), ['b', 'c']);
  });

  test('pests come from the latest entry of each plant', () {
    EntryModel pest(String plantId, double? severity) => EntryModel(
          id: '$plantId$severity',
          plantId: plantId,
          date: DateTime(2026),
          type: EntryType.pest,
          numericValue: severity,
          createdAt: DateTime(2026),
        );
    final active = plantsWithActiveCondition(
        [pest('a', 0), pest('b', null), pest('a', 3)], EntryType.pest);
    expect(active, {'b'});
    expect(
        ids(const PlantFilters().toggleCondition(PlantCondition.pest),
            pest: active),
        ['b']);
  });

  test('toggling twice removes the choice', () {
    final f = const PlantFilters().togglePot('v1').togglePot('v1');
    expect(f.isEmpty, isTrue);
  });

  test('plants without a watering frequency can be listed', () {
    final base = plant('d');
    final unscheduled = PlantWithSpecies(
      plant: base.plant,
      species: SpeciesModel(
        id: 's2',
        popularName: 'Cacto',
        scientificName: 'Cactaceae',
        defaultIrrigationFrequencyDays: null,
        recommendedSoilIds: const [],
        createdAt: DateTime(2024),
      ),
    );
    final filter =
        const PlantFilters().toggleCondition(PlantCondition.noSchedule);
    bool matches(PlantWithSpecies p) =>
        filter.matches(p, withPest: const {}, withChlorosis: const {});
    expect(matches(unscheduled), isTrue);
    expect(matches(base), isFalse);
  });
}
