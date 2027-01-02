import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Longest side of a picked photo, in pixels: plenty for a full screen view
/// and a fraction of what a phone camera takes.
const maxPhotoSide = 2048.0;

/// Whether image_picker can take a photo here: its desktop implementations
/// only open files and throw when asked for the camera.
bool get isCameraPickerSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Picks photos from the camera or the gallery. Behind a provider so tests
/// can stand in for the platform picker.
class PhotoPicker {
  const PhotoPicker();

  /// Paths of up to [limit] picked photos (the camera takes one); empty when
  /// the user cancels.
  Future<List<String>> pick(ImageSource source, {int limit = 1}) async {
    final picker = ImagePicker();
    // The multi-picker refuses a limit below 2.
    if (source == ImageSource.gallery && limit > 1) {
      final files = await picker.pickMultiImage(
          maxWidth: maxPhotoSide,
          maxHeight: maxPhotoSide,
          imageQuality: 85,
          limit: limit);
      return [for (final f in files.take(limit)) f.path];
    }
    final file = await picker.pickImage(
        source: source,
        maxWidth: maxPhotoSide,
        maxHeight: maxPhotoSide,
        imageQuality: 85);
    return file == null ? const [] : [file.path];
  }
}

final photoPickerProvider = Provider<PhotoPicker>((ref) => const PhotoPicker());
