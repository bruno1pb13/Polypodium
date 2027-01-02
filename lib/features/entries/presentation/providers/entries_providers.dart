import 'dart:async';

import 'package:flutter/foundation.dart';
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

/// Entries just created by [EntryMutations.createMany], with what is needed
/// to take them back (see [EntryMutations.undoCreate]).
class CreatedEntries {
  const CreatedEntries({
    this.entries = const [],
    this.lastIrrigatedBefore = const {},
  });

  final List<EntryModel> entries;

  /// Last watering of each plant watered by [entries], as it was before.
  final Map<String, DateTime?> lastIrrigatedBefore;
}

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
  ///
  /// All or nothing: a batch that fails half way leaves no entry behind, so
  /// it can be tried again without repeating any. Returns what [undoCreate] takes back.
  Future<CreatedEntries> createMany(List<EntryModel> entries,
      {int? reminderIntervalDays}) async {
    if (entries.isEmpty) return const CreatedEntries();
    entries = [for (final e in entries) await _withFromPot(e)];
    final entriesRepo = _ref.read(entriesRepositoryProvider);
    final plantsRepo = _ref.read(plantsRepositoryProvider);
    final lastIrrigatedBefore = <String, DateTime?>{};
    var needsReschedule = false;
    Future<void> write() async {
      for (final entry in entries) {
        await entriesRepo.create(entry);
        if (reminderIntervalDays != null &&
            reminderEntryTypes.contains(entry.type)) {
          await _ref
              .read(remindersRepositoryProvider)
              .setInterval(entry.plantId, entry.type, reminderIntervalDays);
        }
        if (entry.type == EntryType.irrigation) {
          final before =
              (await plantsRepo.getById(entry.plantId))?.lastIrrigatedAt;
          lastIrrigatedBefore.putIfAbsent(entry.plantId, () => before);
          // A watering recorded late never moves the last one back, even
          // when that one's entry is gone.
          if (before == null || !before.isAfter(entry.date)) {
            await plantsRepo.refreshPlantStatus(entry.plantId,
                reschedule: false);
            needsReschedule = true;
          }
        } else if (entry.type == EntryType.pesticide) {
          await plantsRepo.refreshPesticideStatus(entry.plantId,
              reschedule: false);
          needsReschedule = true;
        } else if (reminderEntryTypes.contains(entry.type)) {
          // Moves the derived due date of a recurring reminder of this type.
          needsReschedule = true;
        }
      }
    }

    await _ref.read(appDatabaseProvider).transaction(write);
    if (needsReschedule) await _reschedule();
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
    return CreatedEntries(
        entries: entries, lastIrrigatedBefore: lastIrrigatedBefore);
  }

  /// Takes back [created]: removes exactly those entries and puts each
  /// plant's last watering back to what it was. Not for entries that move
  /// the plant (a repotting with a new soil or pot) or set its pesticide
  /// reminder.
  Future<void> undoCreate(CreatedEntries created) async {
    if (created.entries.isEmpty) return;
    final entriesRepo = _ref.read(entriesRepositoryProvider);
    final plantsRepo = _ref.read(plantsRepositoryProvider);
    await _ref.read(appDatabaseProvider).transaction(() async {
      for (final entry in created.entries) {
        await entriesRepo.delete(entry.id);
      }
      for (final MapEntry(key: plantId, value: before)
          in created.lastIrrigatedBefore.entries) {
        await plantsRepo.refreshPlantStatus(plantId,
            reschedule: false, notBefore: before);
      }
    });
    await _reschedule();
    _triggerSync();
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
  Future<CreatedEntries> recordIrrigation(Iterable<String> plantIds) {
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

  /// Saves the edited note, photos, [date] and type-specific [data] of the
  /// existing entry [entryId] (see [EntriesRepository.edit]) and recomputes
  /// what the plant derives from them. The new photos' files are deleted if
  /// the entry is gone by then.
  Future<void> edit(String entryId,
      {required String? note,
      required List<String> photoPaths,
      Iterable<String> newPhotoPaths = const [],
      DateTime? date,
      EntryData? data}) async {
    final repo = _ref.read(entriesRepositoryProvider);
    final changesPlant = date != null || data != null;
    final before = changesPlant ? await repo.getById(entryId) : null;
    final edited = await repo.edit(entryId,
        note: note, photoPaths: photoPaths, date: date, data: data);
    if (!edited) {
      final storage = _ref.read(photoStorageProvider);
      for (final path in newPhotoPaths) {
        await storage.deletePhoto(path);
      }
      return;
    }
    if (before != null) await _refreshAfterEdit(before);
    _triggerSync();
  }

  Future<void> _refreshAfterEdit(EntryModel before) async {
    final plantsRepo = _ref.read(plantsRepositoryProvider);
    if (before.type == EntryType.irrigation) {
      final last = (await plantsRepo.getById(before.plantId))?.lastIrrigatedAt;
      // A last watering other than this one stands, even without an entry.
      await plantsRepo.refreshPlantStatus(before.plantId,
          reschedule: false, notBefore: last == before.date ? null : last);
    } else if (before.type == EntryType.pesticide) {
      await plantsRepo.refreshPesticideStatus(before.plantId,
          reschedule: false);
    } else if (!reminderEntryTypes.contains(before.type)) {
      return;
    }
    await _reschedule();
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

  /// Moves the reminders after entries were saved. They are saved by then, so
  /// a notification failure must not read as the entries having failed.
  Future<void> _reschedule() async {
    try {
      await _ref.read(plantsRepositoryProvider).rescheduleNotifications();
    } catch (e) {
      debugPrint('[EntryMutations] reschedule: $e');
    }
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
