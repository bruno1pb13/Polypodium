import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import 'providers/entries_providers.dart';

/// How long a plant just watered ignores another tap: long enough for a
/// double tap, short enough not to get in the way of a real second watering.
const _repeatWindow = Duration(seconds: 2);

/// Plants whose watering was just recorded (or is being recorded), so a
/// double tap doesn't create a second entry.
class WateringGuard {
  final _busy = <String>{};
  final _last = <String, DateTime>{};

  /// The plants of [plantIds] free to be watered now, marked as busy until
  /// [release].
  List<String> take(Iterable<String> plantIds) {
    final now = DateTime.now();
    _last.removeWhere((_, at) => now.difference(at) > _repeatWindow);
    return [
      for (final id in plantIds)
        if (!_last.containsKey(id) && _busy.add(id)) id,
    ];
  }

  void release(Iterable<String> plantIds, {required bool watered}) {
    _busy.removeAll(plantIds);
    if (watered) {
      for (final id in plantIds) {
        _last[id] = DateTime.now();
      }
    }
  }

  /// Lets [plantIds] be watered again right away (after an undo).
  void forget(Iterable<String> plantIds) => plantIds.forEach(_last.remove);
}

final wateringGuardProvider = Provider<WateringGuard>((_) => WateringGuard());

/// Records a watering, dated now, for each of [plantIds] and shows a snack
/// bar with "Undo". Plants watered by the same double tap are left out.
/// Returns whether the waterings were recorded.
Future<bool> waterPlants(
    BuildContext context, WidgetRef ref, Iterable<String> plantIds) async {
  final guard = ref.read(wateringGuardProvider);
  final ids = guard.take(plantIds);
  if (ids.isEmpty) return false;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final errorColor = Theme.of(context).colorScheme.error;
  final mutations = ref.read(entryMutationsProvider);
  try {
    final created = await mutations.recordIrrigation(ids);
    guard.release(ids, watered: true);
    showCreatedWithUndo(
      messenger,
      l10n,
      mutations,
      created,
      message: ids.length == 1
          ? l10n.irrigationRecorded
          : l10n.irrigationRecordedForPlants(ids.length),
      undoneMessage: l10n.wateringUndone,
      onUndo: () => guard.forget(ids),
    );
    return true;
  } catch (e) {
    guard.release(ids, watered: false);
    debugPrint('[waterPlants] $e');
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(l10n.irrigationRecordFailed),
        backgroundColor: errorColor,
      ));
    return false;
  }
}

/// Snack bar with [message] whose action removes exactly the entries in
/// [created], and then says [undoneMessage].
void showCreatedWithUndo(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  EntryMutations mutations,
  CreatedEntries created, {
  required String message,
  required String undoneMessage,
  VoidCallback? onUndo,
}) {
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 6),
      persist: false,
      action: SnackBarAction(
        label: l10n.undo,
        onPressed: () async {
          onUndo?.call();
          var result = undoneMessage;
          try {
            await mutations.undoCreate(created);
          } catch (e) {
            debugPrint('[showCreatedWithUndo] $e');
            result = l10n.undoFailed;
          }
          if (!messenger.mounted) return;
          messenger.showSnackBar(SnackBar(
            content: Text(result),
            duration: const Duration(seconds: 2),
          ));
        },
      ),
    ));
}
