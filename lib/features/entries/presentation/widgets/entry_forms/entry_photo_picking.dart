import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/storage/photo_picker.dart';
import '../../../../../core/storage/photo_storage.dart';

/// Picks up to [room] photos and keeps a copy of each. Returns the copies
/// (none if the user backed out), or the message to show when it failed; a
/// failure leaves no copy behind.
Future<({List<String> paths, String? error})> pickEntryPhotos({
  required PhotoPicker picker,
  required PhotoStorage storage,
  required ImageSource source,
  required int room,
  required AppLocalizations l10n,
}) async {
  final saved = <String>[];
  if (room <= 0) return (paths: saved, error: null);
  try {
    final picked = await picker.pick(source, limit: room);
    for (final path in picked.take(room)) {
      saved.add(await storage.savePhoto(File(path)));
    }
    return (paths: saved, error: null);
  } catch (e) {
    debugPrint('[pickEntryPhotos] $e');
    for (final path in saved) {
      await storage.deletePhoto(path);
    }
    final denied = e is PlatformException && e.code.contains('access_denied');
    return (
      paths: const <String>[],
      error: denied ? l10n.photoAccessDenied : l10n.photoPickFailed,
    );
  }
}
