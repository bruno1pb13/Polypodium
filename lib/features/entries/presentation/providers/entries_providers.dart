import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/review/review_prompter.dart';
import '../../../../core/storage/photo_storage_provider.dart';
import '../../../plants/presentation/providers/plants_providers.dart';
import '../../../pots/presentation/providers/pots_providers.dart';
import '../../../reminders/domain/reminder_model.dart';
import '../../../reminders/presentation/providers/reminders_providers.dart';
import '../../../../core/enums.dart';
import '../../data/entries_repository.dart';
import '../../domain/entry_details.dart';
import '../../domain/entry_model.dart';

import '../../../../core/sync/sync_providers.dart';

part 'entries_providers.g.dart';

typedef PlantAlertStatus = ({
  bool hasActiveChlorosis,
  int? chlorosisSeverity,
  bool hasActivePest,
  int? pestSeverity,
});

const PlantAlertStatus noPlantAlerts = (
  hasActiveChlorosis: false,
  chlorosisSeverity: null,
  hasActivePest: false,
  pestSeverity: null,
);

/// Whether chlorosis and/or pest are currently active in each plant that had
/// any, and the severity of the most recent entry. A condition is "active"
/// when the most recent entry of that type has numericValue > 0.
/// numericValue == 0 means the condition was resolved.
final plantAlertStatusesProvider =
    StreamProvider.autoDispose<Map<String, PlantAlertStatus>>((ref) => ref
            .watch(entriesRepositoryProvider)
            .watchLatestValues(const [EntryType.chlorosis, EntryType.pest])
            .map((latest) {
          final statuses = <String, PlantAlertStatus>{};
          for (final (:plantId, :type, :value) in latest) {
            if ((value ?? 1) <= 0) continue;
            final status = statuses[plantId] ?? noPlantAlerts;
            final isPest = type == EntryType.pest;
            statuses[plantId] = (
              hasActiveChlorosis: !isPest || status.hasActiveChlorosis,
              chlorosisSeverity:
                  isPest ? status.chlorosisSeverity : value?.toInt(),
              hasActivePest: isPest || status.hasActivePest,
              pestSeverity: isPest ? value?.toInt() : status.pestSeverity,
            );
          }
          return statuses;
        }));

/// [plantAlertStatusesProvider] for one plant.
final plantAlertStatusProvider =
    StreamProvider.autoDispose.family<PlantAlertStatus, String>(
        (ref, plantId) => _forPlant(ref, plantAlertStatusesProvider,
            (statuses) => statuses[plantId] ?? noPlantAlerts));

/// Every plant's cover: the photo picked for it, or its latest photo.
final plantCoverPhotosProvider =
    StreamProvider.autoDispose<Map<String, String?>>((ref) =>
        ref.watch(appDatabaseProvider).entriesDao.watchCoverPhotoPaths());

/// [plantCoverPhotosProvider] for one plant.
final plantCoverPhotoProvider =
    StreamProvider.autoDispose.family<String?, String>((ref, plantId) =>
        _forPlant(ref, plantCoverPhotosProvider, (covers) => covers[plantId]));

/// One plant's share of a provider that reads the whole garden in a single
/// query, notifying only when that share changes.
Stream<T> _forPlant<A, T>(
    Ref ref, StreamProvider<A> garden, T Function(A all) pick) {
  final value = ref.watch(garden.select((all) => all.whenData(pick)));
  if (value.hasValue) return Stream.value(value.requireValue);
  if (value.hasError) return Stream.error(value.error!, value.stackTrace);
  return Completer<T>().future.asStream();
}

@Riverpod(keepAlive: true)
EntriesRepository entriesRepository(Ref ref) {
  return EntriesRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(photoStorageProvider),
  );
}

@Riverpod(keepAlive: true)
EntryMutations entryMutations(Ref ref) => EntryMutations(ref);

/// Entry create/delete plus their side effects (plant status refresh, sync
/// trigger). Lives in a keepAlive provider so in-flight work survives the
/// autoDispose lifecycle of the notifiers/screens that initiate it — an
/// autoDispose Ref becomes unusable after the first await if nothing is
/// watching the provider (e.g. bulk entry creation for unwatched plants).
class EntryMutations {
  EntryMutations(this._ref);

  final Ref _ref;

  Future<void> create(EntryModel entry) => createMany([entry]);

  /// Creates [entries] (typically one per plant, for bulk actions) and
  /// refreshes the affected plants' status, rescheduling notifications and
  /// triggering sync once for the whole batch instead of once per entry.
  /// A repotting entry with a new soil moves its plant to that soil.
  ///
  /// With [reminderIntervalDays], entries of a [reminderEntryTypes] type also
  /// set their plant's recurring reminder for that type to that interval
  /// (see [RemindersRepository.setInterval]).
  Future<void> createMany(List<EntryModel> entries,
      {int? reminderIntervalDays}) async {
    if (entries.isEmpty) return;
    entries = [for (final e in entries) await _withFromPot(e)];
    final entriesRepo = _ref.read(entriesRepositoryProvider);
    final plantsRepo = _ref.read(plantsRepositoryProvider);
    var needsReschedule = false;
    for (final entry in entries) {
      await entriesRepo.create(entry);
      if (reminderIntervalDays != null &&
          reminderEntryTypes.contains(entry.type)) {
        await _ref
            .read(remindersRepositoryProvider)
            .setInterval(entry.plantId, entry.type, reminderIntervalDays);
      }
      if (entry.type == EntryType.irrigation) {
        await plantsRepo.refreshPlantStatus(entry.plantId, reschedule: false);
        needsReschedule = true;
      } else if (entry.type == EntryType.pesticide) {
        await plantsRepo.refreshPesticideStatus(entry.plantId,
            reschedule: false);
        needsReschedule = true;
      } else if (reminderEntryTypes.contains(entry.type)) {
        // Moves the derived due date of a recurring reminder of this type.
        needsReschedule = true;
      }
    }
    if (needsReschedule) await plantsRepo.rescheduleNotifications();
    for (final entry in entries) {
      if (entry.type == EntryType.repotting) {
        await _applyNewSoil(entry);
        await _applyNewPot(entry);
      }
    }
    _triggerSync();
    if (entries.any((e) => e.type == EntryType.irrigation)) {
      _ref.read(reviewPrompterProvider)?.recordWatering().catchError((_) {});
    }
  }

  /// Saves the plant with the soil picked on a repotting [entry], through
  /// [PlantMutations.save] so the change gets its history entry and syncs
  /// like an edit. Only done here, where the entry is created: a repotting
  /// pulled by sync arrives with the plant row its device already updated.
  Future<void> _applyNewSoil(EntryModel entry) async {
    final details = entry.details;
    if (details is! RepottingDetails) return;
    final soilId = details.newSoilId;
    if (soilId == null) return;
    final plant =
        await _ref.read(plantsRepositoryProvider).getById(entry.plantId);
    if (plant == null || plant.soilId == soilId) return;
    await _ref
        .read(plantMutationsProvider)
        .save(plant.copyWith(soilId: soilId));
  }

  /// A repotting into a pot notes the pot each plant leaves.
  Future<EntryModel> _withFromPot(EntryModel entry) async {
    final details = entry.details;
    if (details is! RepottingDetails || details.toPotId == null) return entry;
    final plant =
        await _ref.read(plantsRepositoryProvider).getById(entry.plantId);
    final from = plant?.potId;
    if (from == null || from == details.toPotId) return entry;
    return entry.copyWith(
        extraData: details.copyWith(fromPotId: from).encode());
  }

  /// Moves the plant into the pot picked on a repotting [entry]; the entry
  /// itself is the move's diary record. Same scope as [_applyNewSoil].
  Future<void> _applyNewPot(EntryModel entry) async {
    final details = entry.details;
    if (details is! RepottingDetails) return;
    final potId = details.toPotId;
    if (potId == null) return;
    await _ref
        .read(potsRepositoryProvider)
        .movePlantToPot(entry.plantId, potId, recordEntry: false);
  }

  /// Records a plain irrigation entry, dated now, for each of [plantIds].
  Future<void> recordIrrigation(Iterable<String> plantIds) {
    final now = DateTime.now();
    return createMany([
      for (final plantId in plantIds)
        EntryModel(
          id: const Uuid().v4(),
          plantId: plantId,
          date: now,
          type: EntryType.irrigation,
          createdAt: now,
        ),
    ]);
  }

  /// Saves the edited note and photos of the existing entry [entryId] (see
  /// [EntriesRepository.edit]). The new photos' files are deleted if the
  /// entry is gone by then.
  Future<void> edit(String entryId,
      {required String? note,
      required List<String> photoPaths,
      Iterable<String> newPhotoPaths = const []}) async {
    final edited = await _ref
        .read(entriesRepositoryProvider)
        .edit(entryId, note: note, photoPaths: photoPaths);
    if (!edited) {
      final storage = _ref.read(photoStorageProvider);
      for (final path in newPhotoPaths) {
        await storage.deletePhoto(path);
      }
      return;
    }
    _triggerSync();
  }

  Future<void> delete(String id) async {
    final entry = await _ref.read(entriesRepositoryProvider).getById(id);
    await _ref.read(entriesRepositoryProvider).delete(id);

    if (entry != null && entry.type == EntryType.irrigation) {
      await _ref
          .read(plantsRepositoryProvider)
          .refreshPlantStatus(entry.plantId);
    } else if (entry != null && entry.type == EntryType.pesticide) {
      await _ref
          .read(plantsRepositoryProvider)
          .refreshPesticideStatus(entry.plantId);
    } else if (entry != null && reminderEntryTypes.contains(entry.type)) {
      await _ref.read(plantsRepositoryProvider).rescheduleNotifications();
    }
    _triggerSync();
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

@riverpod
class EntriesNotifier extends _$EntriesNotifier {
  @override
  Stream<List<EntryModel>> build(String plantId) =>
      ref.watch(entriesRepositoryProvider).watchByPlant(plantId);

  // The synchronous ref.read hands the work to the keepAlive mutations
  // service before any await, so it completes even if this autoDispose
  // notifier is disposed mid-operation.
  Future<void> create(EntryModel entry) =>
      ref.read(entryMutationsProvider).create(entry);

  Future<void> delete(String id) => ref.read(entryMutationsProvider).delete(id);
}
