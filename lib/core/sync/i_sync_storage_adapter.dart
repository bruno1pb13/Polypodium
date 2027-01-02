import 'package:polypodium_core/polypodium_core.dart';

import '../../features/entries/domain/entry_author.dart';
import 'i_photo_record_store.dart';

/// Storage-side half of the sync contract -- reading/writing local entity
/// tables. Kept separate from transport (SyncHttpClient) and orchestration
/// (SyncOrchestrator) so each can vary independently (SOLID: single
/// responsibility + dependency inversion -- the orchestrator depends on
/// this abstraction, not on Drift directly).
abstract interface class ISyncStorageAdapter {
  /// Entity types [applyRemoteChange] applies; any other is ignored.
  Set<String> get entityTypes;

  /// Local changes across every entity type (including tombstones -- sync
  /// must propagate deletes) with rev > [since], merge-sorted by rev, with
  /// at most [limit] returned. [deviceId] stamps who authored these
  /// changes on the wire (the adapter has no notion of device identity
  /// itself).
  Future<List<SyncChange>> localChangesSince(
    int since, {
    required int limit,
    required String deviceId,
  });

  /// Same as [localChangesSince], for [entityType] only.
  Future<List<SyncChange>> localChangesOfTypeSince(
    String entityType,
    int since, {
    required int limit,
    required String deviceId,
  });

  /// Applies one remote change via last-write-wins; a no-op if the local
  /// row (when one exists) is already newer. Applying resets the row's
  /// local rev to 0 -- data that just arrived from a peer is inherently
  /// already in sync with that peer, so it must not be redelivered to it
  /// on the next push.
  ///
  /// A change whose photo was downloaded carries its `photoPath` next to the
  /// `photoKey`; one still with the key alone keeps whatever photo the local
  /// row has, and the missing download is recorded in [photoRecords].
  Future<void> applyRemoteChange(SyncChange change);

  /// Applies [changes] in order, as one write.
  Future<void> applyRemoteChanges(List<SyncChange> changes);

  /// Keeps who is behind each entry, by entry id. Apart from the rows: it
  /// neither competes in last-write-wins nor counts as a local change.
  Future<void> saveEntryAuthors(Map<String, EntryAuthor> authors);

  /// Whether [change], of an entity with a photo, would replace the local
  /// row, and the photo file that row has now.
  Future<({bool applies, String? photoPath})> photoChangeOutcome(
      SyncChange change);

  IPhotoRecordStore get photoRecords;
}
