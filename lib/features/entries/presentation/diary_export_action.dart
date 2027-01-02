import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/enums.dart';
import '../../../core/l10n/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/storage/file_output.dart';
import '../../../core/utils/string_utils.dart';
import '../../plants/domain/plant_model.dart';
import '../../species/presentation/providers/species_providers.dart';
import '../data/diary_export.dart';
import '../domain/entry_details.dart';
import '../domain/entry_model.dart';
import 'providers/entries_providers.dart';
import 'widgets/entry_summary.dart';

/// [entries] in words, oldest first.
List<DiaryRow> diaryRows(AppLocalizations l10n, List<EntryModel> entries) => [
      for (final entry in [...entries]
        ..sort((a, b) => a.date.compareTo(b.date)))
        (
          date: entry.date.toLocal(),
          type: entry.type.label(l10n),
          details: [
            if (entrySummary(l10n, entry, full: true) case (_, final text))
              text,
            if (entry.details case HarvestDetails(duringCarencia: true))
              l10n.harvestDuringCarencia,
          ].join(' · '),
          note: entry.note ?? '',
          photos: entry.photos.length,
        ),
    ];

/// "samambaia-da-sala": the plant's name as part of a file name.
String diaryFileName(AppLocalizations l10n, PlantModel plant, String extension) {
  final name = plant.nickname
      .normalize()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final slug = name.length > 60 ? name.substring(0, 60) : name;
  final parts = [
    l10n.diaryFilePrefix,
    if (slug.isNotEmpty) slug,
    plant.shortCode.toLowerCase(),
  ];
  return '${parts.join('-')}.$extension';
}

/// Exports the whole diary of [plant], whatever the filters on screen: the
/// share sheet on phones, "save as" on computers.
Future<void> exportDiary(BuildContext context, WidgetRef ref, PlantModel plant,
    OutputFileType type) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final output = ref.read(fileOutputProvider);
  final species = ref
      .read(speciesNotifierProvider)
      .value
      ?.where((s) => s.id == plant.speciesId)
      .firstOrNull;
  final box = context.findRenderObject() as RenderBox?;
  final origin =
      box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  // Kept alive until read: the diary may not be on screen anymore.
  final subscription = ref.listenManual(
      entriesNotifierProvider(plant.id).future, (_, __) {});
  try {
    final entries = await subscription.read();
    final rows = diaryRows(l10n, entries);
    final bytes = switch (type) {
      OutputFileType.csv => buildDiaryCsv(
          rows,
          header: [
            l10n.diaryColumnDate,
            l10n.diaryColumnType,
            l10n.diaryColumnDetails,
            l10n.diaryColumnNote,
            l10n.diaryColumnPhotos,
          ],
          separator: l10n.localeName.startsWith('pt') ? ';' : ',',
        ),
      OutputFileType.pdf => await buildDiaryPdf(
          rows,
          title: plant.nickname,
          subtitle: [
            if (species != null)
              [species.popularName, species.scientificName]
                  .where((name) => name.isNotEmpty)
                  .join(' · '),
            '#${plant.shortCode}',
          ],
          formatDate: DateFormat.yMd(l10n.localeName).add_Hm().format,
        ),
    };
    final path = await output.export(bytes,
        fileName: diaryFileName(l10n, plant, type.extension),
        type: type,
        origin: origin);
    if (path != null) {
      messenger
          .showSnackBar(SnackBar(content: Text(l10n.diarySavedTo(path))));
    }
  } catch (e) {
    messenger.showSnackBar(
        SnackBar(content: Text(localizedErrorMessage(e, l10n))));
  } finally {
    subscription.close();
  }
}
