import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/notifications/notification_provider.dart';
import '../../../../core/storage/photo_storage_provider.dart';
import '../../../entries/domain/entry_model.dart';
import '../../../entries/presentation/providers/entries_providers.dart';
import '../../data/plants_repository.dart';
import '../../domain/plant_model.dart';
import '../../../locations/presentation/providers/locations_providers.dart';
import '../../../pots/presentation/providers/pots_providers.dart';
import '../../../soils/domain/soil_model.dart';
import '../../../soils/presentation/providers/soils_providers.dart';
import '../../../species/presentation/providers/species_providers.dart';
import '../../../weather/presentation/providers/weather_providers.dart';

import '../../../../core/sync/sync_providers.dart';

part 'plants_providers.g.dart';

@Riverpod(keepAlive: true)
PlantsRepository plantsRepository(Ref ref) {
  return PlantsRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(notificationServiceProvider),
  );
}

@riverpod
class PlantsNotifier extends _$PlantsNotifier {
  @override
  Stream<List<PlantModel>> build() =>
      ref.watch(plantsRepositoryProvider).watchAll();

  // The synchronous ref.read hands the work to the keepAlive mutations
  // service before any await, so it completes even if this autoDispose
  // notifier is disposed mid-operation (or was never listened to).
  Future<void> save(PlantModel plant) =>
      ref.read(plantMutationsProvider).save(plant);

  Future<void> setStatus(String plantId, PlantStatus status) =>
      ref.read(plantMutationsProvider).setStatus(plantId, status);

  Future<void> irrigate(String plantId) =>
      ref.read(plantMutationsProvider).irrigate(plantId);

  Future<void> delete(String plantId) =>
      ref.read(plantMutationsProvider).delete(plantId);
}

@Riverpod(keepAlive: true)
PlantMutations plantMutations(Ref ref) => PlantMutations(ref);

/// Plant save/status/irrigate/delete plus their side effects (history entry,
/// sync trigger). Lives in a keepAlive provider for the same reason as
/// [EntryMutations]: an autoDispose Ref becomes unusable after the first
/// await if nothing is watching the provider.
class PlantMutations {
  PlantMutations(this._ref);

  final Ref _ref;

  Future<void> save(PlantModel plant) async {
    final plantsRepo = _ref.read(plantsRepositoryProvider);
    final oldPlant = await plantsRepo.getById(plant.id);

    // A pot change on an existing plant goes through the pot move, which
    // records it in the diary as a repotting; the location was already
    // picked on the form.
    final potChanged = oldPlant != null && oldPlant.potId != plant.potId;
    await plantsRepo
        .save(potChanged ? plant.copyWith(potId: oldPlant.potId) : plant);
    if (potChanged) {
      await _ref
          .read(potMutationsProvider)
          .movePlants([plant.id], plant.potId, applyPotLocation: false);
    }

    final note = await _generateHistoryNote(oldPlant, plant);
    if (note != null) {
      final entry = EntryModel(
        id: const Uuid().v4(),
        plantId: plant.id,
        date: DateTime.now(),
        type: EntryType.history,
        note: note,
        createdAt: DateTime.now(),
      );
      await _ref.read(entryMutationsProvider).create(entry);
    }
    _triggerSync();
  }

  /// Moves the plant through its lifecycle (dead, donated, archived, or back
  /// to active). Goes through [save], so the change lands in the diary as a
  /// history entry and the reminders are rebuilt without it.
  Future<void> setStatus(String plantId, PlantStatus status) async {
    final plant = await _ref.read(plantsRepositoryProvider).getById(plantId);
    if (plant == null || plant.status == status) return;
    await save(plant.copyWith(status: status, statusChangedAt: DateTime.now()));
  }

  Future<void> irrigate(String plantId) async {
    await _ref.read(plantsRepositoryProvider).irrigate(plantId);
    _triggerSync();
  }

  Future<void> delete(String plantId) async {
    final photoPaths =
        await _ref.read(plantsRepositoryProvider).delete(plantId);
    final photoStorage = _ref.read(photoStorageProvider);
    for (final path in photoPaths) {
      await photoStorage.deletePhoto(path);
    }
    _triggerSync();
  }

  /// Picks [photoId] as the plant's cover (null: back to the latest photo).
  Future<void> setCoverPhoto(String plantId, String? photoId) async {
    await _ref.read(plantsRepositoryProvider).setCoverPhoto(plantId, photoId);
    _triggerSync();
  }

  Future<String?> _generateHistoryNote(PlantModel? old, PlantModel next) async {
    // History notes are persisted (and synced) as entry text, so they are
    // written once in the device language at the time of the change. The
    // explicit pattern (instead of DateFormat.yMd) avoids requiring intl's
    // per-locale date symbols, which aren't loaded outside the widget tree.
    final l10n = systemL10n();
    final dateFmt = DateFormat(l10n.dateFormatPattern);

    if (old == null) {
      // Creation
      final species = await _ref.read(speciesRepositoryProvider).getAll().then(
          (list) => list.where((s) => s.id == next.speciesId).firstOrNull);
      final location = next.locationId == null
          ? null
          : await _ref.read(locationsRepositoryProvider).getAll().then(
              (list) => list.where((l) => l.id == next.locationId).firstOrNull);

      final sb = StringBuffer();
      sb.writeln(l10n.historyPlantAdded);
      sb.writeln('• ${l10n.historyFieldNickname}: ${next.nickname}');
      if (species != null) {
        sb.writeln(
            '• ${l10n.historyFieldSpecies}: ${species.label}');
      }
      final soil = await _ref.read(soilsRepositoryProvider).getAll().then(
          (list) => list.where((s) => s.id == next.soilId).firstOrNull);
      sb.writeln(
          '• ${l10n.historyFieldSoil}: ${_soilName(soil, next.soilId, l10n)}');
      if (location != null) {
        sb.writeln('• ${l10n.historyFieldLocation}: ${location.name}');
      }
      if (next.potId != null) {
        final pot = await _ref.read(potsRepositoryProvider).getById(next.potId!);
        if (pot != null) sb.writeln('• ${l10n.historyFieldPot}: ${pot.name}');
      }
      if (next.parentPlantId != null) {
        sb.writeln('• ${l10n.historyFieldParent}: '
            '${await _plantName(next.parentPlantId, l10n)}');
      }
      sb.writeln(
          '• ${l10n.historyAcquiredOn}: ${dateFmt.format(next.acquisitionDate)}');
      if (next.irrigationFrequencyDays != null) {
        sb.writeln(
            '• ${l10n.historyCustomWatering(l10n.daysCount(next.irrigationFrequencyDays!))}');
      }
      return sb.toString().trim();
    }

    // Update
    final changes = <String>[];
    if (old.nickname != next.nickname) {
      changes
          .add('${l10n.historyFieldNickname}: ${old.nickname} → ${next.nickname}');
    }
    if (old.speciesId != next.speciesId) {
      final speciesList = await _ref.read(speciesRepositoryProvider).getAll();
      final oldS = speciesList.where((s) => s.id == old.speciesId).firstOrNull;
      final nextS =
          speciesList.where((s) => s.id == next.speciesId).firstOrNull;
      changes.add(
          '${l10n.historyFieldSpecies}: ${oldS?.popularName ?? l10n.unknown} → ${nextS?.popularName ?? l10n.unknown}');
    }
    if (old.soilId != next.soilId) {
      final soilList = await _ref.read(soilsRepositoryProvider).getAll();
      final oldSoil = soilList.where((s) => s.id == old.soilId).firstOrNull;
      final nextSoil = soilList.where((s) => s.id == next.soilId).firstOrNull;
      changes.add(
          '${l10n.historyFieldSoil}: ${_soilName(oldSoil, old.soilId, l10n)} → ${_soilName(nextSoil, next.soilId, l10n)}');
    }
    if (old.locationId != next.locationId) {
      final locList = await _ref.read(locationsRepositoryProvider).getAll();
      final oldL = locList.where((l) => l.id == old.locationId).firstOrNull;
      final nextL = locList.where((l) => l.id == next.locationId).firstOrNull;
      changes.add(
          '${l10n.historyFieldLocation}: ${oldL?.name ?? l10n.none} → ${nextL?.name ?? l10n.none}');
    }
    if (old.irrigationFrequencyDays != next.irrigationFrequencyDays) {
      final oldFreq = old.irrigationFrequencyDays == null
          ? l10n.defaultValue
          : l10n.daysCount(old.irrigationFrequencyDays!);
      final nextFreq = next.irrigationFrequencyDays == null
          ? l10n.defaultValue
          : l10n.daysCount(next.irrigationFrequencyDays!);
      changes.add('${l10n.historyFieldWateringFrequency}: $oldFreq → $nextFreq');
    }
    if (old.acquisitionDate.day != next.acquisitionDate.day ||
        old.acquisitionDate.month != next.acquisitionDate.month ||
        old.acquisitionDate.year != next.acquisitionDate.year) {
      changes.add(
          '${l10n.historyFieldAcquisitionDate}: ${dateFmt.format(old.acquisitionDate)} → ${dateFmt.format(next.acquisitionDate)}');
    }

    if (old.status != next.status) {
      changes.add(
          '${l10n.historyFieldStatus}: ${old.status.label(l10n)} → ${next.status.label(l10n)}');
    }

    if (old.parentPlantId != next.parentPlantId) {
      changes.add('${l10n.historyFieldParent}: '
          '${await _plantName(old.parentPlantId, l10n)} → '
          '${await _plantName(next.parentPlantId, l10n)}');
    }

    if (changes.isEmpty) return null;
    return '${l10n.historyUpdatedHeader}\n${changes.map((c) => '• $c').join('\n')}';
  }

  String _soilName(SoilModel? soil, String soilId, AppLocalizations l10n) =>
      soil?.name ??
      (soilId == SoilModel.notInformedId ? l10n.notInformed : l10n.unknown);

  /// Nickname of the plant [id] (deleted ones included), for history notes.
  Future<String> _plantName(String? id, AppLocalizations l10n) async {
    if (id == null) return l10n.none;
    final plant = await _ref.read(plantsRepositoryProvider).getById(id);
    return plant?.nickname ?? l10n.unknown;
  }

  /// Trigger immediate sync if logged in.
  void _triggerSync() {
    try {
      final syncService = _ref.read(syncServiceProvider);
      if (syncService.isLoggedIn) {
        _ref.read(syncNotifierProvider.notifier).sync().catchError((_) {});
      }
    } catch (_) {
      // SharedPreferences might not be ready in tests
    }
  }
}

/// Combines each plant with its resolved species for home-screen display.
@riverpod
Future<List<PlantWithSpecies>> plantsWithSpecies(Ref ref) async {
  // Watch all futures at once to keep them alive and potentially run in parallel
  final plantsStream = ref.watch(plantsNotifierProvider.future);
  final speciesStream = ref.watch(speciesNotifierProvider.future);
  final locationsStream = ref.watch(locationsNotifierProvider.future);
  final potsStream = ref.watch(potsNotifierProvider.future);
  final adjustmentsStream = ref.watch(wateringAdjustmentsProvider.future);

  final plants = await plantsStream;
  final species = await speciesStream;
  final locations = await locationsStream;
  final pots = await potsStream;
  final adjustments = await adjustmentsStream;

  final speciesById = {for (final s in species) s.id: s};
  final locationsById = {for (final l in locations) l.id: l};
  final potsById = {for (final pot in pots) pot.id: pot};

  // null when there's no server to compare against (local-only workspace).
  final cursor = await ref.watch(pushCursorToServerProvider.future);
  final plantsWithPendingEntries = cursor == null
      ? const <String>{}
      : await ref
          .watch(appDatabaseProvider)
          .entriesDao
          .plantsChangedSince(cursor);

  final results = <PlantWithSpecies>[];
  for (final p in plants) {
    if (!speciesById.containsKey(p.speciesId)) continue;

    final species = speciesById[p.speciesId]!;
    final location = p.locationId != null ? locationsById[p.locationId] : null;

    var isPendingSync = false;
    if (cursor != null) {
      isPendingSync = p.localRev > cursor ||
          species.localRev > cursor ||
          (location != null && location.localRev > cursor) ||
          plantsWithPendingEntries.contains(p.id);
    }

    results.add(PlantWithSpecies(
      plant: p,
      species: species,
      location: location,
      pot: p.potId != null ? potsById[p.potId] : null,
      isPendingSync: isPendingSync,
      wateringAdjustment: adjustments[p.id],
    ));
  }

  return results;
}

/// Survival of the species' plants: every non-deleted plant counts towards
/// [total], and all but the dead ones towards [alive] (donated and archived
/// plants survived, they just left the collection).
@riverpod
Future<({int alive, int total})> speciesSurvival(
    Ref ref, String speciesId) async {
  final plants = await ref.watch(plantsNotifierProvider.future);
  final ofSpecies = plants.where((p) => p.speciesId == speciesId);
  return (
    alive: ofSpecies.where((p) => p.status != PlantStatus.dead).length,
    total: ofSpecies.length,
  );
}
