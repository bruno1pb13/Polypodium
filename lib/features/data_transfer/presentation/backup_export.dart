import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/l10n/l10n.dart';
import '../../workspaces/presentation/providers/workspace_providers.dart';
import '../data/data_export_service.dart';
import 'providers/data_transfer_providers.dart';

/// Exports the active workspace to a backup file: the share sheet on
/// phones, "save as" on computers. Says in a snack bar how it went.
Future<void> exportBackup(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final box = context.findRenderObject() as RenderBox?;
  final workspaceId = ref.read(activeWorkspaceIdNotifierProvider);
  final lastBackup = ref.read(lastBackupAtProvider.notifier);
  final exporter = ref.read(dataExportServiceProvider);
  try {
    final fileName = DataExportService.suggestedFileName();
    final startedAt = DateTime.now();

    if (Platform.isAndroid || Platform.isIOS) {
      // Whatever app receives the file may still be reading it when the
      // share sheet closes, so it is the next export that clears it.
      final dir = Directory(
          p.join((await getTemporaryDirectory()).path, 'backup_export'));
      if (dir.existsSync()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
      final file = File(p.join(dir.path, fileName));
      await exporter.writeArchive(file.path);
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/zip')],
          sharePositionOrigin: box != null
              ? (box.localToGlobal(Offset.zero) & box.size)
              : null,
        ),
      );
      if (result.status != ShareResultStatus.dismissed) {
        await lastBackup.record(workspaceId, startedAt);
      }
    } else {
      final location = await getSaveLocation(
        suggestedName: fileName,
        acceptedTypeGroups: const [
          XTypeGroup(label: 'Backup Polypodium', extensions: ['zip']),
        ],
      );
      if (location == null) return;
      // Written aside first: a failure halfway must not ruin an older
      // backup chosen to be replaced.
      final dir = await Directory.systemTemp.createTemp('polypodium-export');
      try {
        final file = File(p.join(dir.path, fileName));
        await exporter.writeArchive(file.path);
        await file.copy(location.path);
      } finally {
        await dir.delete(recursive: true);
      }
      await lastBackup.record(workspaceId, startedAt);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.dataExportedTo(location.path))),
      );
    }
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.exportError('$e'))),
    );
  }
}
