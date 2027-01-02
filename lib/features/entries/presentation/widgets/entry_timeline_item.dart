import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/utils/photo_cache_width.dart';
import '../../../../core/widgets/emoji_text.dart';
import '../../../../core/widgets/fullscreen_image_viewer.dart';
import '../../../plants/presentation/widgets/plant_status.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entry_details.dart';
import '../../domain/entry_model.dart';
import 'entry_author_label.dart';
import 'entry_summary.dart';
import '../../../../core/theme/glass_colors.dart';

class EntryTimelineItem extends ConsumerWidget {
  final EntryModel entry;
  final VoidCallback? onDelete;

  /// Opens the entry's note and photos for editing.
  final VoidCallback? onEdit;
  final bool isLast;

  const EntryTimelineItem({
    super.key,
    required this.entry,
    this.onDelete,
    this.onEdit,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transparencyEnabled = ref.watch(transparencyEnabledNotifierProvider);
    final canDelete = onDelete != null && entry.type != EntryType.history;
    final canEdit = onEdit != null && entry.type != EntryType.history;
    final actionColor = transparencyEnabled
        ? context.glass.fgSubtle
        : Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeline indicator column
            SliverTimelineIndicator(
              type: entry.type,
              isLast: isLast,
            ),
            const SizedBox(width: 12),
            // Entry content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter.grouped(
                    enabled: transparencyEnabled,
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: transparencyEnabled
                            ? context.glass.scrim(0.25)
                            : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: transparencyEnabled
                              ? context.glass.tint(0.1)
                              : Colors.transparent,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Wraps the date below the type at large text
                          // sizes instead of overflowing.
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                Text(
                                  entry.type.label(context.l10n),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: transparencyEnabled
                                        ? context.glass.fg
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  DateFormat.yMd(context.l10n.localeName)
                                      .add_Hm()
                                      .format(entry.date),
                                  style: TextStyle(
                                    color: transparencyEnabled
                                        ? context.glass.fgMuted
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _EntryDataBadge(
                            entry: entry,
                            transparent: transparencyEnabled,
                          ),
                          if (entry.details
                              case HarvestDetails(duringCarencia: true)) ...[
                            const SizedBox(height: 6),
                            PlantStatusChip(
                              emoji: '⚠️',
                              label: context.l10n.harvestDuringCarencia,
                              tone: StatusTone.warning,
                            ),
                          ],
                          if (entry.note != null && entry.note!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              entry.note!,
                              style: TextStyle(
                                color: transparencyEnabled
                                    ? context.glass.fg
                                    : Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ],
                          EntryAuthorLabel(
                              entryId: entry.id,
                              color: transparencyEnabled
                                  ? context.glass.fgMuted
                                  : null),
                          if (entry.photos.length > 1) ...[
                            const SizedBox(height: 10),
                            _EntryPhotoStrip(entry: entry),
                          ] else if (entry.photoPath != null) ...[
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Semantics(
                                container: true,
                                button: true,
                                image: true,
                                label: context.l10n.entryPhotoLabel(
                                    DateFormat.yMd(context.l10n.localeName)
                                        .format(entry.date)),
                                child: GestureDetector(
                                  onTap: () => showFullscreenImageViewer(
                                      context, entry.photoPath!),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 320,
                                      maxHeight: 220,
                                    ),
                                    child: AspectRatio(
                                      aspectRatio: 4 / 3,
                                      child: Image.file(
                                        File(entry.photoPath!),
                                        fit: BoxFit.cover,
                                        cacheWidth:
                                            photoCacheWidth(context, 320),
                                        excludeFromSemantics: true,
                                        errorBuilder: (_, __, ___) =>
                                            const SizedBox.shrink(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (canEdit || canDelete) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (canEdit)
                                  IconButton(
                                    icon: Icon(Icons.edit_outlined,
                                        color: actionColor, size: 20),
                                    tooltip: context.l10n.editEntry,
                                    onPressed: onEdit,
                                  ),
                                if (canDelete)
                                  IconButton(
                                    icon: Icon(Icons.delete_outline,
                                        color: actionColor, size: 20),
                                    tooltip: context.l10n.delete,
                                    onPressed: onDelete,
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thumbnails of an entry with several photos; each opens the fullscreen
/// viewer, which swipes between them.
class _EntryPhotoStrip extends StatelessWidget {
  final EntryModel entry;

  const _EntryPhotoStrip({required this.entry});

  @override
  Widget build(BuildContext context) {
    final photos = entry.photos;
    final paths = [for (final p in photos) p.path];
    final date = DateFormat.yMd(context.l10n.localeName).format(entry.date);

    // A scroll view that, unlike a ListView, reports its intrinsic height to
    // the IntrinsicHeight around the timeline row.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < photos.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Semantics(
              container: true,
              button: true,
              image: true,
              label: context.l10n
                  .entryPhotoNumberLabel(i + 1, photos.length, date),
              child: GestureDetector(
                onTap: () => showFullscreenImageViewer(context, paths[i],
                    gallery: paths),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 96,
                    child: Image.file(
                      File(paths[i]),
                      fit: BoxFit.cover,
                      cacheWidth: photoCacheWidth(context, 96),
                      excludeFromSemantics: true,
                      errorBuilder: (_, __, ___) => Container(
                        color: context.glass.tint(0.1),
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: context.glass.outline,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shows the structured data saved with an entry as a compact pill row.
class _EntryDataBadge extends StatelessWidget {
  final EntryModel entry;
  final bool transparent;

  const _EntryDataBadge({required this.entry, required this.transparent});

  @override
  Widget build(BuildContext context) {
    final summary = entrySummary(context.l10n, entry);
    if (summary == null) return const SizedBox.shrink();
    final (emoji, text) = summary;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: transparent
              ? context.glass.tint(0.12)
              : Theme.of(context)
                  .colorScheme
                  .secondaryContainer
                  .withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: EmojiText(
          emoji,
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: transparent
                ? context.glass.fgAlpha(0.85)
                : Theme.of(context).colorScheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}

class SliverTimelineIndicator extends ConsumerWidget {
  final EntryType type;
  final bool isLast;

  const SliverTimelineIndicator({
    super.key,
    required this.type,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transparencyEnabled = ref.watch(transparencyEnabledNotifierProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned(
          top: 0,
          bottom: isLast ? null : 0,
          height: isLast ? 20 : null,
          child: Container(
            width: 2,
            color: transparencyEnabled
                ? context.glass.outline
                : colorScheme.outlineVariant,
          ),
        ),
        Column(
          children: [
            const SizedBox(height: 20),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: transparencyEnabled
                    ? context.glass.tint(0.4)
                    : colorScheme.surfaceContainer,
                shape: BoxShape.circle,
                border: Border.all(
                  color: transparencyEnabled
                      ? context.glass.fg
                      : colorScheme.outlineVariant,
                ),
              ),
              alignment: Alignment.center,
            ),
          ],
        ),
      ],
    );
  }
}
