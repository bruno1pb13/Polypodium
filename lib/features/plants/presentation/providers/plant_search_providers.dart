import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/enums.dart';
import '../../../../core/utils/string_utils.dart';
import '../../../entries/domain/active_conditions.dart';
import '../../../entries/domain/entry_model.dart';
import '../../../entries/presentation/providers/entries_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/plants_providers.dart';
import '../../domain/plant_filters.dart';
import '../../domain/plant_model.dart';

part 'plant_search_providers.g.dart';

@riverpod
class PlantSearchQuery extends _$PlantSearchQuery {
  Timer? _debounceTimer;

  @override
  String build() {
    ref.onDispose(() => _debounceTimer?.cancel());
    return '';
  }

  void setQuery(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
    // Clearing is one tap, not typing: nothing to wait for.
    if (query.isEmpty) {
      state = query;
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      state = query;
    });
  }
}

@riverpod
class PlantSortOptionNotifier extends _$PlantSortOptionNotifier {
  static const _key = 'plants_sort';

  @override
  PlantSortOption build() {
    final saved = ref.watch(sharedPreferencesProvider).value?.getString(_key);
    return PlantSortOption.values.asNameMap()[saved] ??
        PlantSortOption.wateringNeeds;
  }

  void setSortOption(PlantSortOption option) {
    state = option;
    ref.read(sharedPreferencesProvider).value?.setString(_key, option.name);
  }
}

/// Filters of the plant list; gone with the screen, unlike the sort.
class PlantFiltersNotifier extends Notifier<PlantFilters> {
  @override
  PlantFilters build() => const PlantFilters();

  void update(PlantFilters Function(PlantFilters filters) change) =>
      state = change(state);
}

final plantFiltersProvider =
    NotifierProvider.autoDispose<PlantFiltersNotifier, PlantFilters>(
        PlantFiltersNotifier.new);

/// Pest and chlorosis entries of every plant, newest first.
final _conditionEntriesProvider = StreamProvider.autoDispose((ref) => ref
    .watch(entriesRepositoryProvider)
    .watchOfTypes(const [EntryType.pest, EntryType.chlorosis]));

/// Whether the Home list also shows plants that are no longer active (dead,
/// donated or archived). Off by default.
@riverpod
class PlantShowArchivedNotifier extends _$PlantShowArchivedNotifier {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

@riverpod
Future<List<PlantWithSpecies>> filteredSortedPlants(Ref ref) async {
  // Watch synchronous providers FIRST to ensure they are not disposed during await
  final query = ref.watch(plantSearchQueryProvider).normalize();
  final sortOption = ref.watch(plantSortOptionNotifierProvider);
  final showArchived = ref.watch(plantShowArchivedNotifierProvider);

  final filters = ref.watch(plantFiltersProvider);
  // Only read while a filter needs them.
  final conditions = filters.conditions.any((c) =>
          c == PlantCondition.pest || c == PlantCondition.chlorosis)
      ? ref.watch(_conditionEntriesProvider.future)
      : null;

  final plantsAsync = await ref.watch(plantsWithSpeciesProvider.future);

  Iterable<PlantWithSpecies> filtered = plantsAsync;

  if (!showArchived) {
    filtered = filtered.where((p) => p.plant.isActive);
  }

  if (filters.isNotEmpty) {
    final entries = await conditions ?? const <EntryModel>[];
    final withPest = plantsWithActiveCondition(entries, EntryType.pest);
    final withChlorosis =
        plantsWithActiveCondition(entries, EntryType.chlorosis);
    filtered = filtered.where((p) => filters.matches(p,
        withPest: withPest, withChlorosis: withChlorosis));
  }

  if (query.isNotEmpty) {
    filtered = filtered.where((p) =>
        p.plant.nickname.normalize().contains(query) ||
        p.species.popularName.normalize().contains(query) ||
        p.species.scientificName.normalize().contains(query) ||
        (p.location?.name.normalize().contains(query) ?? false) ||
        (p.pot?.name.normalize().contains(query) ?? false) ||
        matchesPlantShortCode(query, p.plant.shortCode));
  }

  final sorted = filtered.toList();

  switch (sortOption) {
    case PlantSortOption.wateringNeeds:
      sorted.sort((a, b) {
        final aVal = a.daysRelativeToSchedule ?? -999;
        final bVal = b.daysRelativeToSchedule ?? -999;
        return bVal.compareTo(aVal);
      });
      break;
    case PlantSortOption.nameAZ:
      sorted.sort((a, b) => a.plant.nickname
          .toLowerCase()
          .compareTo(b.plant.nickname.toLowerCase()));
      break;
    case PlantSortOption.nameZA:
      sorted.sort((a, b) => b.plant.nickname
          .toLowerCase()
          .compareTo(a.plant.nickname.toLowerCase()));
      break;
    case PlantSortOption.lastWatered:
      sorted.sort((a, b) {
        final aDate = a.plant.lastIrrigatedAt ?? DateTime(0);
        final bDate = b.plant.lastIrrigatedAt ?? DateTime(0);
        return bDate.compareTo(aDate);
      });
      break;
    case PlantSortOption.dateAdded:
      sorted.sort((a, b) => b.plant.createdAt.compareTo(a.plant.createdAt));
      break;
  }

  return sorted;
}
