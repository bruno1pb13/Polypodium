import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/enums.dart';
import '../../../../core/utils/string_utils.dart';
import '../../data/species_repository.dart';
import '../../domain/species_model.dart';
import '../../domain/starter_species.dart';

import '../../../../core/sync/sync_providers.dart';

part 'species_providers.g.dart';

@Riverpod(keepAlive: true)
SpeciesRepository speciesRepository(Ref ref) {
  return SpeciesRepository(ref.watch(appDatabaseProvider));
}

@riverpod
class SpeciesNotifier extends _$SpeciesNotifier {
  @override
  Stream<List<SpeciesModel>> build() =>
      ref.watch(speciesRepositoryProvider).watchAll();

  Future<void> save(SpeciesModel species) async {
    await ref.read(speciesRepositoryProvider).save(species);

    // Trigger immediate sync if logged in
    try {
      final syncService = ref.read(syncServiceProvider);
      if (syncService.isLoggedIn) {
        ref.read(syncNotifierProvider.notifier).sync().catchError((_) {});
      }
    } catch (_) {
      // SharedPreferences might not be ready in tests
    }
  }

  Future<void> delete(String id) async {
    await ref.read(speciesRepositoryProvider).delete(id);

    // Trigger immediate sync if logged in
    try {
      final syncService = ref.read(syncServiceProvider);
      if (syncService.isLoggedIn) {
        ref.read(syncNotifierProvider.notifier).sync().catchError((_) {});
      }
    } catch (_) {
      // SharedPreferences might not be ready in tests
    }
  }

  /// The id of the garden's species with these names, created if there is
  /// none yet, with the care values of [starter] when given. Species are the
  /// same when their scientific names are (authors aside); without one, when
  /// the popular names are.
  Future<String> getOrCreateFromExternal({
    required String popularName,
    required String scientificName,
    StarterSpecies? starter,
  }) async {
    final existing = await ref.read(speciesRepositoryProvider).getAll();

    bool isSame(SpeciesModel s) => scientificName.trim().isEmpty
        ? s.scientificName.trim().isEmpty &&
            s.popularName.searchKey() == popularName.searchKey()
        : sameScientificName(s.scientificName, scientificName) ||
            (starter?.hasScientificName(s.scientificName) ?? false);

    final match = existing.where(isSame).firstOrNull;
    if (match != null) return match.id;

    // If not, create a new local species
    final newSpecies = SpeciesModel(
      id: const Uuid().v4(),
      popularName: popularName,
      scientificName: scientificName,
      defaultIrrigationFrequencyDays: starter?.wateringDays,
      recommendedSoilIds: [],
      light: starter?.light,
      humidity: starter?.humidity,
      petToxicity: starter?.petToxicity ?? PetToxicity.unknown,
      createdAt: DateTime.now(),
    );

    await save(newSpecies);
    return newSpecies.id;
  }
}
