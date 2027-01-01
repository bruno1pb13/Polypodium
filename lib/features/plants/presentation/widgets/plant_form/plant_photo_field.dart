import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/glass_colors.dart';

/// Optional photo of a new plant.
class PlantPhotoField extends StatelessWidget {
  const PlantPhotoField({
    super.key,
    required this.path,
    required this.onPick,
    required this.onRemove,
  });

  final String? path;
  final ValueChanged<ImageSource> onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final path = this.path;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.square(
            dimension: 64,
            child: path == null
                ? _placeholder(context, Icons.photo_outlined)
                : Image.file(
                    File(path),
                    fit: BoxFit.cover,
                    cacheWidth: 256,
                    semanticLabel: l10n.photoTitle,
                    errorBuilder: (context, _, __) =>
                        _placeholder(context, Icons.broken_image_outlined),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.plantPhotoOptional,
                style: TextStyle(
                    color: context.glass.fg, fontWeight: FontWeight.w600),
              ),
              Text(
                l10n.plantPhotoHint,
                style: TextStyle(color: context.glass.fgMuted, fontSize: 12),
              ),
            ],
          ),
        ),
        if (path != null)
          IconButton(
            onPressed: onRemove,
            tooltip: l10n.removePhoto,
            icon: Icon(Icons.close, color: context.glass.fgMuted),
          )
        else ...[
          // Desktops have no camera picker.
          if (ImagePicker().supportsImageSource(ImageSource.camera))
            IconButton(
              onPressed: () => onPick(ImageSource.camera),
              tooltip: l10n.camera,
              icon: Icon(Icons.photo_camera_outlined, color: context.glass.fg),
            ),
          IconButton(
            onPressed: () => onPick(ImageSource.gallery),
            tooltip: l10n.gallery,
            icon: Icon(Icons.photo_library_outlined, color: context.glass.fg),
          ),
        ],
      ],
    );
  }

  Widget _placeholder(BuildContext context, IconData icon) => ColoredBox(
        color: context.glass.tint(0.1),
        child: Icon(icon, color: context.glass.fgMuted),
      );
}
