import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../storage/photo_storage.dart';
import 'sync_http_client.dart';

/// How a photo transfer ended.
enum PhotoTransferStatus {
  done,

  /// Network trouble, server errors or an expired session: the same request
  /// may work in a moment, so the sync stops here and resumes next time.
  temporaryFailure,

  /// The file is gone, or the server refuses it. Repeating won't help, so
  /// the sync carries on without this photo.
  permanentFailure,
}

/// Result of an upload (with the photo's key) or download (with its path).
class PhotoTransfer {
  const PhotoTransfer.done(String this.value, {this.reused = false})
      : status = PhotoTransferStatus.done;
  const PhotoTransfer.failed(this.status)
      : value = null,
        reused = false;

  final PhotoTransferStatus status;
  final String? value;

  /// The download matched the file already here, which [value] names.
  final bool reused;
}

/// Handles the entry-photo side channel: local files never travel inside
/// the JSON change payload, only a `photoKey` reference does. Kept
/// separate from the storage adapter (which only knows about local file
/// paths) and the orchestrator (which only knows about swapping payload
/// fields), so a failed upload/download can't corrupt the rest of a batch.
class PhotoSyncClient {
  const PhotoSyncClient(this._photoStorage, {this.gardenId});

  final PhotoStorage _photoStorage;

  /// Garden whose photos these are; null for the personal garden.
  final String? gardenId;

  /// The key the photo [localPath] of [entityId] is stored under.
  static String keyFor(String entityId, String localPath) =>
      '$entityId${p.extension(localPath)}';

  /// Uploads [localPath] and returns the photo key. With [skipExisting], a
  /// photo the server already has isn't sent again.
  Future<PhotoTransfer> upload({
    required String serverUrl,
    required String token,
    required String entityId,
    required String localPath,
    bool skipExisting = false,
  }) async {
    final photoKey = keyFor(entityId, localPath);
    final stored = skipExisting
        ? await exists(serverUrl: serverUrl, token: token, photoKey: photoKey)
        : false;
    if (stored == true) return PhotoTransfer.done(photoKey);
    final Uint8List bytes;
    try {
      bytes = await File(localPath).readAsBytes();
    } on FileSystemException {
      // The server may have it all the same, if only it could be asked.
      return PhotoTransfer.failed(stored == null
          ? PhotoTransferStatus.temporaryFailure
          : PhotoTransferStatus.permanentFailure);
    }
    try {
      final response = await http
          .put(
            Uri.parse('$serverUrl/api/v1/photos/$photoKey'),
            headers: {
              ..._headers(token),
              'Content-Type': 'application/octet-stream',
            },
            body: bytes,
          )
          .timeout(const Duration(seconds: 60));
      return response.statusCode == 200
          ? PhotoTransfer.done(photoKey)
          : PhotoTransfer.failed(_failureOf(response.statusCode));
    } catch (_) {
      return const PhotoTransfer.failed(PhotoTransferStatus.temporaryFailure);
    }
  }

  /// Whether the server has [photoKey]; null when it couldn't tell.
  Future<bool?> exists({
    required String serverUrl,
    required String token,
    required String photoKey,
  }) async {
    try {
      final response = await http
          .head(
            Uri.parse('$serverUrl/api/v1/photos/$photoKey'),
            headers: _headers(token),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) return true;
      return _failureOf(response.statusCode) ==
              PhotoTransferStatus.permanentFailure
          ? false
          : null;
    } catch (_) {
      return null;
    }
  }

  /// Downloads [photoKey] and saves it locally, returning the local path:
  /// [currentPath] when that file already holds the same photo.
  Future<PhotoTransfer> download({
    required String serverUrl,
    required String token,
    required String photoKey,
    String? currentPath,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse('$serverUrl/api/v1/photos/$photoKey'),
            headers: _headers(token),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode != 200) {
        return PhotoTransfer.failed(_failureOf(response.statusCode));
      }
      final bytes = response.bodyBytes;
      if (currentPath != null && await _holds(currentPath, bytes)) {
        return PhotoTransfer.done(currentPath, reused: true);
      }
      return PhotoTransfer.done(
          await _photoStorage.savePhotoBytes(bytes, photoKey));
    } catch (_) {
      return const PhotoTransfer.failed(PhotoTransferStatus.temporaryFailure);
    }
  }

  /// Deletes a downloaded file no row ended up using.
  Future<void> discard(String path) async {
    try {
      await _photoStorage.deletePhoto(path);
    } on FileSystemException {
      // Only a stray file.
    }
  }

  Future<bool> _holds(String path, Uint8List bytes) async {
    final file = File(path);
    return file.existsSync() &&
        await file.length() == bytes.length &&
        listEquals(await file.readAsBytes(), bytes);
  }

  Map<String, String> _headers(String token) => {
        'Authorization': 'Bearer $token',
        ...gardenHeaders(gardenId),
      };

  /// 4xx answers are about this photo, except those about the session, the
  /// access to the garden or the pace of the requests.
  static PhotoTransferStatus _failureOf(int statusCode) =>
      statusCode >= 400 &&
              statusCode < 500 &&
              !const {401, 403, 408, 425, 429}.contains(statusCode)
          ? PhotoTransferStatus.permanentFailure
          : PhotoTransferStatus.temporaryFailure;
}
