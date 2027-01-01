import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums.dart';
import '../../../defensivos/presentation/providers/defensivos_providers.dart';
import '../../../plants/presentation/providers/plants_providers.dart';
import '../../domain/carencia.dart';
import '../../domain/entry_model.dart';
import 'entries_providers.dart';

final _pesticideEntriesProvider =
    StreamProvider.autoDispose<List<EntryModel>>((ref) => ref
        .watch(entriesRepositoryProvider)
        .watchOfTypes(const [EntryType.pesticide]));

/// Today's carência of every plant in one, following the entries and the
/// defensivos catalog as they change. The other plants can be harvested.
final plantCarenciasProvider =
    Provider.autoDispose<Map<String, CarenciaStatus>>((ref) {
  final entries = ref.watch(_pesticideEntriesProvider).value ?? const [];
  final defensivos = ref.watch(defensivosNotifierProvider).value ?? const [];
  final catalog = carenciaDaysByDefensivo(defensivos);
  final byPlant = <String, List<EntryModel>>{};
  for (final entry in entries) {
    (byPlant[entry.plantId] ??= []).add(entry);
  }
  final now = DateTime.now();
  return {
    for (final MapEntry(key: plantId, value: applied) in byPlant.entries)
      if (carenciaOn(now, applied, catalog) case final status?) plantId: status,
  };
});

/// [plantCarenciasProvider] for one plant; null when it can be harvested.
final plantCarenciaProvider =
    Provider.autoDispose.family<CarenciaStatus?, String>((ref, plantId) =>
        ref.watch(plantCarenciasProvider.select((all) => all[plantId])));

typedef PlantCarencia = ({
  String plantId,
  String plantName,
  CarenciaStatus status,
});

final carenciaCheckerProvider =
    Provider<CarenciaChecker>((ref) => CarenciaChecker(ref));

/// One-off carência lookups, for checks made when saving an entry.
class CarenciaChecker {
  CarenciaChecker(this._ref);

  final Ref _ref;

  /// The plants among [plantIds] that are in carência on [day], in order.
  Future<List<PlantCarencia>> plantsInCarencia(
      List<String> plantIds, DateTime day) async {
    final catalog = carenciaDaysByDefensivo(
        await _ref.read(defensivosRepositoryProvider).getAll());
    final entriesRepo = _ref.read(entriesRepositoryProvider);
    final plantsRepo = _ref.read(plantsRepositoryProvider);
    final result = <PlantCarencia>[];
    for (final plantId in plantIds) {
      final status =
          carenciaOn(day, await entriesRepo.getByPlant(plantId), catalog);
      if (status == null) continue;
      final plant = await plantsRepo.getById(plantId);
      result.add((
        plantId: plantId,
        plantName: plant?.nickname ?? '',
        status: status,
      ));
    }
    return result;
  }
}
