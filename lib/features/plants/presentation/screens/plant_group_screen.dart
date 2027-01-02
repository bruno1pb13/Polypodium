import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/glass_scaffold.dart';
import '../../../entries/presentation/screens/add_entry_screen.dart';
import '../../../entries/presentation/watering_actions.dart';
import '../../domain/plant_model.dart';
import '../providers/garden_refresh.dart';
import '../providers/plants_providers.dart';
import '../widgets/plant_list_item.dart';
import 'plant_detail_screen.dart';
import '../../../../core/theme/glass_colors.dart';

/// Lists the active plants of a single location or species, with a
/// bulk-entry action that creates one entry for every plant shown.
class PlantGroupScreen extends ConsumerWidget {
  final String title;
  final String? locationId;
  final String? speciesId;

  const PlantGroupScreen.byLocation({
    super.key,
    required this.title,
    required String this.locationId,
  }) : speciesId = null;

  const PlantGroupScreen.bySpecies({
    super.key,
    required this.title,
    required String this.speciesId,
  }) : locationId = null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plantsAsync = ref.watch(plantsWithSpeciesProvider).whenData(
          (plants) => plants
              .where((p) => p.plant.isActive)
              .where((p) => locationId != null
                  ? p.plant.locationId == locationId
                  : p.plant.speciesId == speciesId)
              .toList(),
        );
    final plants = plantsAsync.value ?? const <PlantWithSpecies>[];

    return GlassScaffold(
      title: title,
      bottom: speciesId == null
          ? null
          : _SurvivalLine(speciesId: speciesId!),
      actions: [
        if (plants.isNotEmpty) _WaterMenu(plants: plants),
      ],
      body: plantsAsync.when(
        skipLoadingOnReload: true,
        loading: () => Center(
          child: CircularProgressIndicator(color: context.glass.fg),
        ),
        error: (e, _) => ErrorState(error: e, onRetry: () => reloadGarden(ref)),
        data: (plants) {
          if (plants.isEmpty) {
            return EmptyState(
              icon: Icons.local_florist_outlined,
              title: locationId != null
                  ? context.l10n.noPlantsAtLocation
                  : context.l10n.noPlantsOfSpecies,
              message: locationId != null
                  ? context.l10n.plantsAtLocationHint
                  : context.l10n.plantsOfSpeciesHint,
            );
          }
          return AdaptiveListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: plants.length,
            itemBuilder: (ctx, i) => PlantListItem(
              plantWithSpecies: plants[i],
              showPot: true,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      PlantDetailScreen(plantId: plants[i].plant.id),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: plants.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEntryScreen.bulk(
                    plantIds: plants.map((p) => p.plant.id).toList(),
                  ),
                ),
              ),
              icon: const Icon(Icons.playlist_add),
              label: Text(context.l10n.bulkEntryButton),
            ),
    );
  }
}

/// Waters the plants of the group that are due, or every one of them.
class _WaterMenu extends ConsumerWidget {
  final List<PlantWithSpecies> plants;

  const _WaterMenu({required this.plants});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final due = [
      for (final p in plants)
        if (p.needsWatering) p.plant.id,
    ];
    final all = [for (final p in plants) p.plant.id];
    return PopupMenuButton<List<String>>(
      icon: const Icon(Icons.water_drop_outlined),
      tooltip: l10n.waterMenuTooltip,
      onSelected: (ids) => waterPlants(context, ref, ids),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: due,
          enabled: due.isNotEmpty,
          child: Text(due.isEmpty
              ? l10n.waterDueNone
              : l10n.waterDueCount(due.length)),
        ),
        PopupMenuItem(
          value: all,
          child: Text(l10n.waterAllCount(all.length)),
        ),
      ],
    );
  }
}

/// One-line survival rate of the species under the app bar title, counting
/// the plants that are no longer active too.
class _SurvivalLine extends ConsumerWidget implements PreferredSizeWidget {
  final String speciesId;

  const _SurvivalLine({required this.speciesId});

  @override
  Size get preferredSize => const Size.fromHeight(24);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final survival = ref.watch(speciesSurvivalProvider(speciesId)).value;
    if (survival == null || survival.total == 0) {
      return const SizedBox.shrink();
    }
    final percent = (survival.alive * 100 / survival.total).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          context.l10n
              .speciesSurvivalRate(survival.total, percent, survival.alive),
          style: TextStyle(fontSize: 13, color: context.glass.fgMuted),
        ),
      ),
    );
  }
}
