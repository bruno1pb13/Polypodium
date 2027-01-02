import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../locations/presentation/providers/locations_providers.dart';
import '../../../pots/presentation/providers/pots_providers.dart';
import '../../../soils/presentation/providers/soils_providers.dart';
import '../../../species/presentation/providers/species_providers.dart';
import 'plants_providers.dart';

/// Reads the plants and everything they refer to again, for the "try again"
/// of the screens that put them together.
void reloadGarden(WidgetRef ref) {
  ref.invalidate(plantsNotifierProvider);
  ref.invalidate(speciesNotifierProvider);
  ref.invalidate(soilsNotifierProvider);
  ref.invalidate(locationsNotifierProvider);
  ref.invalidate(potsNotifierProvider);
}
