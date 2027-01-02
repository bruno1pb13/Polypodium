import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../data/external_species_repository.dart';

/// Shows where the suggested species names come from, and downloads the
/// latest version of them when asked to.
Future<void> showFloraBrasilDialog(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final repository = ref.read(externalSpeciesRepositoryProvider.notifier);
  final download = await showDialog<bool>(
    context: context,
    builder: (_) => _FloraBrasilDialog(
      count: repository.getSpeciesCount(),
      updated: repository.getLastUpdateDate(),
    ),
  );
  if (download != true) return;

  messenger.showSnackBar(SnackBar(content: Text(l10n.datasetDownloadStarted)));
  String outcome;
  try {
    await repository.downloadAndUpdate();
    outcome = l10n.datasetUpdated;
  } catch (e) {
    outcome = l10n.datasetUpdateError(localizedErrorMessage(e, l10n));
  }
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(outcome)));
}

class _FloraBrasilDialog extends StatelessWidget {
  const _FloraBrasilDialog({required this.count, required this.updated});

  final Future<int> count;
  final Future<String> updated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.floraBrasilMenu),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.floraBrasilBanner),
          const SizedBox(height: 16),
          FutureBuilder(
            future: count,
            builder: (_, snapshot) =>
                Text(l10n.totalSpeciesAvailable('${snapshot.data ?? '…'}')),
          ),
          const SizedBox(height: 4),
          FutureBuilder(
            future: updated,
            builder: (_, snapshot) =>
                Text(l10n.lastUpdate(snapshot.data ?? '…')),
          ),
        ],
      ),
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.download),
          label: Text(l10n.downloadUpdatedDataset),
        ),
      ],
    );
  }
}
