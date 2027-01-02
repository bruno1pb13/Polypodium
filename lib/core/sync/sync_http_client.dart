import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:polypodium_core/polypodium_core.dart';

import '../../features/entries/domain/entry_author.dart';
import '../enums.dart';
import 'sync_exceptions.dart';

/// Declares every [EntryType] this build can parse (unless a backfill pull
/// narrows it), so the server withholds the ones it can't. Without it the
/// server assumes a pre-header release and only sends the original types
/// (see Polypodium_server's docs/api.md).
const entryTypesHeader = 'X-Polypodium-Entry-Types';

/// Selects the server garden a sync or photo request acts on. Sent only for
/// a workspace that targets a garden other than the account's personal one,
/// so requests stay exactly as before for every other workspace.
const gardenHeader = 'X-Polypodium-Garden';

/// The [gardenHeader] entry for [gardenId], or nothing when it is null.
Map<String, String> gardenHeaders(String? gardenId) =>
    gardenId == null ? const {} : {gardenHeader: gardenId};

class ChangesPage {
  final List<SyncChange> changes;
  final int nextCursor;
  final bool hasMore;

  /// The entity restriction as echoed by the server; null when none was
  /// asked for, or the server predates it and sent every entity.
  final Set<String>? entities;

  /// Every entity type the server stores; null when it predates reporting
  /// them.
  final Set<String>? supportedEntities;

  /// How many changes the whole pull from this page's `since` holds, this
  /// page included; null when not asked for, or the server predates it.
  final int? remaining;

  /// Who is behind each entry of [changes], by entry id, where the server
  /// knows. Null when none of the changes says: the server predates it.
  final Map<String, EntryAuthor>? entryAuthors;
  const ChangesPage(
      {required this.changes,
      required this.nextCursor,
      required this.hasMore,
      this.entities,
      this.supportedEntities,
      this.remaining,
      this.entryAuthors});
}

class ReceiveResult {
  final int appliedCount;

  /// Entity types of the batch the server dropped instead of storing; null
  /// when it predates reporting them.
  final Set<String>? ignoredEntityTypes;
  const ReceiveResult({required this.appliedCount, this.ignoredEntityTypes});
}

/// Pure HTTP transport for the sync protocol -- no storage or merge logic,
/// just request/response shapes. The server exposes the same
/// `/sync/changes` + `/sync/receive` + `/sync/ack` contract this client
/// calls; see Polypodium_server's sync_handler.dart.
class SyncHttpClient {
  const SyncHttpClient({this.gardenId});

  /// Garden every request targets; null for the personal garden.
  final String? gardenId;

  Future<ChangesPage> fetchChanges({
    required String serverUrl,
    required String token,
    required int since,
    int limit = 100,
    Set<String>? entryTypes,
    Set<String>? entities,
    bool count = false,
  }) async {
    final query = 'since=$since&limit=$limit'
        '${entities == null ? '' : '&entities=${entities.join(',')}'}'
        '${count ? '&count=1' : ''}';
    final response = await http
        .get(
          Uri.parse('$serverUrl/api/v1/sync/changes?$query'),
          headers: {
            ..._authHeaders(token),
            entryTypesHeader:
                (entryTypes ?? EntryType.values.map((t) => t.name)).join(','),
          },
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 401) {
      throw const SessionExpiredException();
    }
    if (response.statusCode == 403 && gardenId != null) {
      throw const GardenAccessDeniedException();
    }
    if (response.statusCode != 200) {
      throw const SyncReceiveException();
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final rows = (data['changes'] as List<dynamic>).cast<Map<String, dynamic>>();
    final changes = rows.map(SyncChange.fromJson).toList();

    return ChangesPage(
      changes: changes,
      nextCursor: data['nextCursor'] as int,
      hasMore: data['hasMore'] as bool? ?? false,
      entities: _stringSet(data['entities']),
      supportedEntities: _stringSet(data['supportedEntities']),
      remaining: data['remaining'] as int?,
      entryAuthors: _entryAuthors(rows),
    );
  }

  static Map<String, EntryAuthor>? _entryAuthors(
      List<Map<String, dynamic>> rows) {
    if (!rows.any((row) => row.containsKey('createdBy'))) return null;
    return {
      for (final row in rows)
        if (row['entityType'] == 'entry')
          if (row['createdBy'] case final String createdBy)
            row['entityId'] as String: EntryAuthor(
                createdBy: createdBy, updatedBy: row['updatedBy'] as String?),
    };
  }

  Future<ReceiveResult> receiveChanges({
    required String serverUrl,
    required String token,
    required String deviceId,
    required List<SyncChange> changes,
  }) async {
    final response = await http
        .post(
          Uri.parse('$serverUrl/api/v1/sync/receive'),
          headers: _authHeaders(token),
          body: jsonEncode({
            'deviceId': deviceId,
            'changes': changes.map((c) => c.toJson()).toList(),
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 401) {
      throw const SessionExpiredException();
    }
    if (response.statusCode == 403 && gardenId != null) {
      throw const GardenAccessDeniedException();
    }
    if (response.statusCode != 200) {
      throw const SyncSendException();
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return ReceiveResult(
      appliedCount: data['appliedCount'] as int? ?? 0,
      ignoredEntityTypes: _stringSet(data['ignoredEntityTypes']),
    );
  }

  /// Best-effort: failures here don't affect correctness, only the
  /// server's own `/sync/status` bookkeeping, so callers may ignore errors.
  Future<void> ack({
    required String serverUrl,
    required String token,
    required String deviceId,
    required int cursor,
  }) async {
    await http
        .post(
          Uri.parse('$serverUrl/api/v1/sync/ack'),
          headers: _authHeaders(token),
          body: jsonEncode({'deviceId': deviceId, 'cursor': cursor}),
        )
        .timeout(const Duration(seconds: 10));
  }

  Map<String, String> _authHeaders(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        ...gardenHeaders(gardenId),
      };

  static Set<String>? _stringSet(Object? json) =>
      (json as List<dynamic>?)?.cast<String>().toSet();
}
