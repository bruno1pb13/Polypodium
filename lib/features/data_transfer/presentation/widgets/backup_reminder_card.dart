import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../dashboard/presentation/widgets/dashboard_card.dart';
import '../../../plants/presentation/providers/plants_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../workspaces/domain/workspace_model.dart';
import '../../../workspaces/presentation/providers/workspace_providers.dart';
import '../../data/last_backup_store.dart';
import '../../domain/backup_reminder.dart';
import '../backup_export.dart';
import '../providers/data_transfer_providers.dart';

/// Dashboard card suggesting a backup when the plants are only on this
/// device and the last one is old (see [isBackupReminderDue]). Takes no
/// space otherwise.
class BackupReminderCard extends ConsumerStatefulWidget {
  const BackupReminderCard({super.key});

  @override
  ConsumerState<BackupReminderCard> createState() => _BackupReminderCardState();
}

class _BackupReminderCardState extends ConsumerState<BackupReminderCard> {
  bool _busy = false;

  LastBackupStore get _store =>
      LastBackupStore(ref.read(sharedPreferencesProvider).requireValue);

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      await exportBackup(context, ref);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _putOff(String workspaceId) async {
    await _store.savePutOff(workspaceId, DateTime.now());
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final workspace = ref.watch(activeWorkspaceProvider);
    final plants = ref.watch(plantsWithSpeciesProvider).value ?? const [];
    if (workspace.type != WorkspaceType.local ||
        plants.length < backupReminderMinPlants ||
        !isBackupReminderDue(
          plantsCreatedAt: [for (final p in plants) p.plant.createdAt],
          lastBackup: ref.watch(lastBackupAtProvider),
          putOffAt: _store.loadPutOff(workspace.id),
          now: DateTime.now(),
        )) {
      return const SizedBox.shrink();
    }

    final palette = dashboardPalette(context, ref);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DashboardCard(
        title: l10n.backupReminderTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.backupReminderBody,
              style: TextStyle(fontSize: 13.5, height: 1.4, color: palette.ink),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _putOff(workspace.id),
                  style: TextButton.styleFrom(foregroundColor: palette.inkSoft),
                  child: Text(l10n.backupReminderLater),
                ),
                FilledButton.icon(
                  onPressed: _busy ? null : _export,
                  icon: const Icon(Icons.save_alt),
                  label: Text(l10n.backupReminderAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
