import 'package:flutter/foundation.dart';

import '../../../core/enums.dart';
import 'plant_model.dart';

/// Conditions the plant list can be narrowed to; [noSchedule] is a plant
/// without a watering frequency, its own or from the species.
enum PlantCondition { needsWater, noSchedule, pest, chlorosis }

/// What the plant list is narrowed to. Choices of the same kind add up
/// (Varanda or Sala); different kinds narrow each other (Varanda and needs
/// water). Empty shows everything.
@immutable
class PlantFilters {
  const PlantFilters({
    this.conditions = const {},
    this.toxicity = const {},
    this.locationIds = const {},
    this.potIds = const {},
  });

  /// Stands for "no location" or "no pot" among the ids.
  static const none = '';

  final Set<PlantCondition> conditions;
  final Set<PetToxicity> toxicity;
  final Set<String> locationIds;
  final Set<String> potIds;

  int get count =>
      conditions.length + toxicity.length + locationIds.length + potIds.length;

  bool get isEmpty => count == 0;
  bool get isNotEmpty => !isEmpty;

  /// [withPest] and [withChlorosis] are the ids of the plants whose latest
  /// entry still reports each.
  bool matches(
    PlantWithSpecies p, {
    required Set<String> withPest,
    required Set<String> withChlorosis,
  }) {
    final id = p.plant.id;
    return (conditions.isEmpty ||
            conditions.any((c) => switch (c) {
                  PlantCondition.needsWater => p.needsWatering,
                  PlantCondition.noSchedule =>
                    p.plant.isActive && p.scheduledFrequencyDays == null,
                  PlantCondition.pest => withPest.contains(id),
                  PlantCondition.chlorosis => withChlorosis.contains(id),
                })) &&
        (toxicity.isEmpty || toxicity.contains(p.species.petToxicity)) &&
        (locationIds.isEmpty ||
            locationIds.contains(p.plant.locationId ?? none)) &&
        (potIds.isEmpty || potIds.contains(p.plant.potId ?? none));
  }

  PlantFilters toggleCondition(PlantCondition value) =>
      _copy(conditions: _toggled(conditions, value));
  PlantFilters toggleToxicity(PetToxicity value) =>
      _copy(toxicity: _toggled(toxicity, value));
  PlantFilters toggleLocation(String id) =>
      _copy(locationIds: _toggled(locationIds, id));
  PlantFilters togglePot(String id) => _copy(potIds: _toggled(potIds, id));

  PlantFilters _copy({
    Set<PlantCondition>? conditions,
    Set<PetToxicity>? toxicity,
    Set<String>? locationIds,
    Set<String>? potIds,
  }) =>
      PlantFilters(
        conditions: conditions ?? this.conditions,
        toxicity: toxicity ?? this.toxicity,
        locationIds: locationIds ?? this.locationIds,
        potIds: potIds ?? this.potIds,
      );

  static Set<T> _toggled<T>(Set<T> set, T value) =>
      set.contains(value) ? ({...set}..remove(value)) : {...set, value};
}
