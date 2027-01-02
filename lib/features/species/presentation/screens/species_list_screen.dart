
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/enums.dart';
import '../../../../core/l10n/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/glass_scaffold.dart';
import '../../../plants/presentation/providers/plants_providers.dart';
import '../../../plants/presentation/screens/plant_group_screen.dart';
import '../../../plants/presentation/widgets/linked_plants_dialog.dart';
import '../../../plants/presentation/widgets/plant_status.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/species_model.dart';
import '../providers/species_providers.dart';
import '../providers/species_search_providers.dart';
import '../widgets/flora_brasil_dialog.dart';
import 'add_species_screen.dart';
import '../../../../core/theme/glass_colors.dart';

class SpeciesListScreen extends ConsumerStatefulWidget {
  const SpeciesListScreen({super.key});

  @override
  ConsumerState<SpeciesListScreen> createState() => _SpeciesListScreenState();
}

class _SpeciesListScreenState extends ConsumerState<SpeciesListScreen> {
  final _searchController = TextEditingController();

  Future<void> _refresh() async {
    ref.invalidate(speciesNotifierProvider);
    try {
      await ref.read(filteredSortedSpeciesProvider.future);
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speciesAsync = ref.watch(filteredSortedSpeciesProvider);

    return GlassScaffold(
      title: context.l10n.navSpecies,
      actions: [
        PopupMenuButton<VoidCallback>(
          tooltip: context.l10n.moreOptions,
          onSelected: (run) => run(),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: () => showFloraBrasilDialog(context, ref),
              child: Text(context.l10n.floraBrasilMenu),
            ),
          ],
        ),
      ],
      body: Column(
        children: [
          AppSearchBar<SpeciesSortOption>(
            controller: _searchController,
            hintText: context.l10n.searchSpeciesHint,
            onChanged: (value) {
              ref.read(speciesSearchQueryProvider.notifier).setQuery(value);
            },
            onSortSelected: (option) {
              ref
                  .read(speciesSortOptionNotifierProvider.notifier)
                  .setSortOption(option);
            },
            sortOptions: [
              PopupMenuItem(
                value: SpeciesSortOption.popularAZ,
                child: Text(context.l10n.sortPopularNameAZ),
              ),
              PopupMenuItem(
                value: SpeciesSortOption.popularZA,
                child: Text(context.l10n.sortPopularNameZA),
              ),
              PopupMenuItem(
                value: SpeciesSortOption.scientificAZ,
                child: Text(context.l10n.sortScientificNameAZ),
              ),
              PopupMenuItem(
                value: SpeciesSortOption.scientificZA,
                child: Text(context.l10n.sortScientificNameZA),
              ),
              PopupMenuItem(
                value: SpeciesSortOption.dateAdded,
                child: Text(context.l10n.sortDateAdded),
              ),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              color: Colors.white,
              backgroundColor: Colors.black54,
              child: speciesAsync.when(
                skipLoadingOnReload: true,
                loading: () => Center(
                  child:
                      CircularProgressIndicator(color: context.glass.fg),
                ),
                error: (e, _) => ErrorState(error: e, onRetry: _refresh),
                data: (species) {
                  if (species.isEmpty) {
                    return _searchController.text.isNotEmpty
                        ? EmptyState.noMatches(
                            context,
                            title: context.l10n.noSpeciesFound,
                            onClear: () {
                              _searchController.clear();
                              ref.read(speciesSearchQueryProvider.notifier).setQuery('');
                            },
                          )
                        : EmptyState(
                            icon: Icons.eco_outlined,
                            title: context.l10n.noSpeciesRegistered,
                            message: context.l10n.emptySpeciesMessage,
                            actionLabel: context.l10n.addSpecies,
                            onAction: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const AddSpeciesScreen()),
                            ),
                          );
                  }
                  return AdaptiveListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    itemCount: species.length,
                    itemBuilder: (ctx, i) => _SpeciesListItem(
                      species: species[i],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlantGroupScreen.bySpecies(
                            title: species[i].popularName,
                            speciesId: species[i].id,
                          ),
                        ),
                      ),
                      onEdit: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AddSpeciesScreen(species: species[i]),
                        ),
                      ),
                      onDelete: () =>
                          _confirmDelete(context, ref, species[i]),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: context.l10n.addSpecies,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddSpeciesScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    SpeciesModel species,
  ) async {
    // Deleting it is refused while any plant uses it, archived ones included.
    final linked = (await ref.read(plantsRepositoryProvider).getAll())
        .where((p) => p.speciesId == species.id)
        .toList();
    if (!context.mounted) return;
    if (linked.isNotEmpty) {
      await showLinkedPlantsDialog(
        context,
        name: species.popularName,
        body: context.l10n.speciesInUseBody(linked.length),
        plants: linked,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.deleteSpeciesTitle),
        content: Text(ctx.l10n.deleteUnusedSpeciesBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref.read(speciesNotifierProvider.notifier).delete(species.id);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizedErrorMessage(e, context.l10n))),
          );
        }
      }
    }
  }
}

class _SpeciesListItem extends ConsumerWidget {
  final SpeciesModel species;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SpeciesListItem({
    required this.species,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transparencyEnabled = ref.watch(transparencyEnabledNotifierProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final pushCursor = ref.watch(pushCursorToServerProvider).value;
    final isPendingSync = pushCursor != null && species.localRev > pushCursor;
    final light = species.light;
    final isToxic = species.petToxicity == PetToxicity.toxic;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GlassListCard(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: transparencyEnabled
                        ? context.glass.tint(0.1)
                        : colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.eco_outlined,
                    color: transparencyEnabled
                        ? context.glass.fg
                        : colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        species.popularName,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: transparencyEnabled
                              ? context.glass.fg
                              : colorScheme.onSurfaceVariant,
                          shadows: transparencyEnabled
                              ? [
                                  Shadow(
                                    color: context.glass.shadow(Colors.black26),
                                    offset: Offset(0, 1),
                                    blurRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                      if (species.scientificName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          species.scientificName,
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: transparencyEnabled
                                ? context.glass.fgMuted
                                : colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                      if (light != null || isToxic) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (light != null)
                              PlantStatusChip(
                                emoji: light.emoji,
                                label: light.label(context.l10n),
                                tone: StatusTone.neutral,
                              ),
                            if (isToxic)
                              PlantStatusChip(
                                emoji: PetToxicity.toxic.emoji,
                                label: context.l10n.toxicToPetsBadge,
                                tone: StatusTone.danger,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (isPendingSync)
                  Tooltip(
                    message: context.l10n.pendingSync,
                    child: Icon(
                      Icons.cloud_upload_outlined,
                      size: 16,
                      color: transparencyEnabled
                          ? context.glass.warning
                          : Colors.orange,
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  color: transparencyEnabled
                      ? context.glass.fgMuted
                      : colorScheme.onSurfaceVariant,
                  tooltip: context.l10n.editSpecies,
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: transparencyEnabled
                      ? context.glass.fgMuted
                      : colorScheme.onSurfaceVariant,
                  tooltip: context.l10n.delete,
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
