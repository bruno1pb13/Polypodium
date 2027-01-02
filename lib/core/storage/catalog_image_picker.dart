import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Picks the picture of a catalog item (soil, defensivo) from the gallery and
/// returns its path, or null when the user cancels. These are only shown
/// small, so the picture is scaled down and recompressed where the platform
/// picker supports it (Android and iOS; desktops return the file as is).
///
/// Behind a provider so tests can stand in for the platform picker.
final catalogImagePickerProvider =
    Provider<Future<String?> Function()>((ref) => () async {
          final image = await ImagePicker().pickImage(
            source: ImageSource.gallery,
            maxWidth: 1024,
            maxHeight: 1024,
            imageQuality: 85,
          );
          return image?.path;
        });
