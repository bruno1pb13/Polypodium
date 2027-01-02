import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/links/app_link_handler.dart';
import '../../../../core/sync/auto_sync_controller.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/glass_scaffold.dart';
import '../../../../core/widgets/screen_shortcuts.dart';
import '../../../entries/presentation/screens/add_entry_screen.dart';
import '../../../entries/presentation/watering_actions.dart';
import '../../../labels/data/label_scanner.dart';
import '../../../labels/presentation/screens/plant_labels_screen.dart';
import '../../../workspaces/presentation/providers/workspace_providers.dart';
import '../providers/garden_refresh.dart';
import '../providers/plant_search_providers.dart';
import '../providers/plant_selection_provider.dart';
import '../providers/plants_providers.dart';
import '../../../../core/enums.dart';
import '../../../../core/l10n/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../domain/plant_filters.dart';
import '../widgets/plant_filter_bar.dart';
import '../widgets/plant_list_item.dart';
import 'add_edit_plant_screen.dart';
import 'plant_detail_screen.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../pots/presentation/providers/pots_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();

  Future<void> _refresh() async {
    if (ref.read(activeWorkspaceProvider).isLoggedIn) {
      await ref.read(autoSyncControllerProvider.notifier).syncNow();
    }
    ref.invalidate(plantsNotifierProvider);
    try {
      await ref.read(filteredSortedPlantsProvider.future);
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmBulkDelete(
    BuildContext context,
    WidgetRef ref,
    Set<String> plantIds,
  ) async {
    final choice = await showDialog<_DeleteChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.deletePlantsTitle(plantIds.length)),
        content: Text(
            '${ctx.l10n.deletePlantsBody}\n\n${ctx.l10n.deletePlantsArchiveHint}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, _DeleteChoice.archive),
            child: Text(ctx.l10n.plantStatusArchive),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, _DeleteChoice.delete),
            child: Text(ctx.l10n.delete),
          ),
        ],
      ),
    );
    if (choice == null) return;
    final notifier = ref.read(plantsNotifierProvider.notifier);
    for (final id in plantIds) {
      switch (choice) {
        case _DeleteChoice.archive:
          await notifier.setStatus(id, PlantStatus.archived);
        case _DeleteChoice.delete:
          await notifier.delete(id);
      }
    }
    _clearSelection();
  }

  void _clearSelection() =>
      ref.read(plantSelectionProvider.notifier).state = {};

  /// Adds every plant listed (so, with a search or filter, the matches).
  void _selectAll() {
    final listed = ref.read(filteredSortedPlantsProvider).value ?? const [];
    final selection = ref.read(plantSelectionProvider.notifier);
    selection.state = {
      ...selection.state,
      for (final p in listed) p.plant.id,
    };
  }

  void _clearSearchAndFilters() {
    _searchController.clear();
    ref.read(plantSearchQueryProvider.notifier).setQuery('');
    ref
        .read(plantFiltersProvider.notifier)
        .update((_) => const PlantFilters());
  }

  Future<void> _waterSelected(Set<String> plantIds) async {
    final watered = await waterPlants(context, ref, plantIds);
    if (watered && mounted) {
      _clearSelection();
    }
  }

  Future<void> _bulkEntryForSelected(Set<String> plantIds) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEntryScreen.bulk(plantIds: plantIds.toList()),
      ),
    );
    // Backing out of the entry keeps the selection for another try.
    if (saved == true && mounted) _clearSelection();
  }

  /// Labels follow the list's order, not the order of selection.
  Future<void> _labelsForSelected(Set<String> plantIds) async {
    final listed = ref.read(filteredSortedPlantsProvider).value ?? const [];
    final ordered = [
      for (final p in listed)
        if (plantIds.contains(p.plant.id)) p.plant.id,
    ];
    final rest = plantIds.where((id) => !ordered.contains(id));
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlantLabelsScreen(plantIds: [...ordered, ...rest]),
      ),
    );
    if (mounted) _clearSelection();
  }

  Future<void> _scanLabel() async {
    final navigator = Navigator.of(context);
    final code = await ref.read(labelScannerProvider).scan(context);
    if (code == null || !mounted) return;
    await openScannedLabel(
        navigator,
        code,
        ref.read(plantsRepositoryProvider).getById,
        ref.read(potsRepositoryProvider).getById);
  }

  Future<void> _manualSync() async {
    await ref.read(syncNotifierProvider.notifier).sync();
    if (!mounted) return;
    final state = ref.read(syncNotifierProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizedErrorMessage(state.error!, context.l10n)),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: ref.watch(plantSelectionProvider).isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _clearSelection();
        },
        child: _buildScaffold(context),
      );

  Widget _buildScaffold(BuildContext context) {
    final plantsAsync = ref.watch(filteredSortedPlantsProvider);
    final selectedIds = ref.watch(plantSelectionProvider);
    final isSelectionMode = selectedIds.isNotEmpty;
    final workspace = ref.watch(activeWorkspaceProvider);
    final syncState = ref.watch(syncNotifierProvider);
    final showArchived = ref.watch(plantShowArchivedNotifierProvider);
    final sort = ref.watch(plantSortOptionNotifierProvider);
    final hasFilters = ref.watch(plantFiltersProvider).isNotEmpty;
    final hasAnyPlant =
        ref.watch(plantsWithSpeciesProvider).value?.isNotEmpty ?? false;
    final scanner = ref.watch(labelScannerProvider);

    return GlassScaffold(
      title: MediaQuery.sizeOf(context).width >= kWideBreakpoint
          ? null
          : context.l10n.navMyPlants,
      actions: [
        if (scanner.isSupported)
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: context.l10n.labelScan,
            onPressed: _scanLabel,
          ),
        if (workspace.isLoggedIn)
          IconButton(
            icon: syncState.isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.glass.fg,
                    ),
                  )
                : const Icon(Icons.sync),
            tooltip: context.l10n.syncNow,
            onPressed: syncState.isLoading ? null : _manualSync,
          ),
      ],
      appBar: isSelectionMode
          ? AppBar(
              backgroundColor: Colors.black87,
              elevation: 0,
              systemOverlayStyle: AppTheme.overlayLight,
              iconTheme: const IconThemeData(color: Colors.white),
              leading: IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.l10n.cancelSelection,
                onPressed: _clearSelection,
              ),
              title: Text(
                // The actions leave no room for the words on a phone.
                MediaQuery.sizeOf(context).width < 600
                    ? '${selectedIds.length}'
                    : context.l10n.selectedCount(selectedIds.length),
                semanticsLabel: context.l10n.selectedCount(selectedIds.length),
                style: const TextStyle(color: Colors.white),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.select_all),
                  tooltip: context.l10n.selectAllPlants,
                  onPressed: _selectAll,
                ),
                IconButton(
                  icon: const Icon(Icons.water_drop_outlined),
                  tooltip: context.l10n.waterSelected,
                  onPressed: () => _waterSelected(selectedIds),
                ),
                IconButton(
                  icon: const Icon(Icons.playlist_add),
                  tooltip: context.l10n.bulkEntrySelected,
                  onPressed: () => _bulkEntryForSelected(selectedIds),
                ),
                IconButton(
                  icon: const Icon(Icons.qr_code_2),
                  tooltip: context.l10n.labelsGenerate,
                  onPressed: () => _labelsForSelected(selectedIds),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: context.l10n.deleteSelected,
                  onPressed: () =>
                      _confirmBulkDelete(context, ref, selectedIds),
                ),
              ],
            )
          : null,
      // Opened from the dashboard, it goes back there instead.
      drawer: MediaQuery.sizeOf(context).width >= kWideBreakpoint ||
              Navigator.canPop(context)
          ? null
          : const AppDrawer(),
      bottomScrim: 0.2,
      body: ScreenShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape):
              isSelectionMode ? _clearSelection : null,
        },
        child: Column(
          children: [
            AppSearchBar<PlantSortOption>(
              controller: _searchController,
              hintText: context.l10n.searchPlantsHint,
              onChanged: (value) {
                ref.read(plantSearchQueryProvider.notifier).setQuery(value);
              },
              onSortSelected: (option) {
                ref
                    .read(plantSortOptionNotifierProvider.notifier)
                    .setSortOption(option);
              },
              sortOptions: [
                CheckedPopupMenuItem(
                  value: PlantSortOption.wateringNeeds,
                  checked: sort == PlantSortOption.wateringNeeds,
                  child: Text(context.l10n.sortWateringNeeds),
                ),
                CheckedPopupMenuItem(
                  value: PlantSortOption.nameAZ,
                  checked: sort == PlantSortOption.nameAZ,
                  child: Text(context.l10n.sortNameAZ),
                ),
                CheckedPopupMenuItem(
                  value: PlantSortOption.nameZA,
                  checked: sort == PlantSortOption.nameZA,
                  child: Text(context.l10n.sortNameZA),
                ),
                CheckedPopupMenuItem(
                  value: PlantSortOption.lastWatered,
                  checked: sort == PlantSortOption.lastWatered,
                  child: Text(context.l10n.sortLastWatered),
                ),
                CheckedPopupMenuItem(
                  value: PlantSortOption.dateAdded,
                  checked: sort == PlantSortOption.dateAdded,
                  child: Text(context.l10n.sortDateAdded),
                ),
                const PopupMenuDivider(),
                CheckedPopupMenuItem(
                  checked: showArchived,
                  onTap: () => ref
                      .read(plantShowArchivedNotifierProvider.notifier)
                      .toggle(),
                  child: Text(context.l10n.showArchivedPlants),
                ),
              ],
            ),
            if (hasAnyPlant) const PlantFilterBar(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                color: Colors.white,
                backgroundColor: Colors.black54,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: plantsAsync.when(
                    skipLoadingOnReload: true,
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => ErrorState(
                      error: e,
                      onRetry: () => reloadGarden(ref),
                    ),
                    data: (plants) {
                      if (plants.isEmpty) {
                        if (_searchController.text.isNotEmpty || hasFilters) {
                          return EmptyState.noMatches(
                            context,
                            title: hasFilters
                                ? context.l10n.noPlantsMatchFilters
                                : context.l10n.noPlantsFound,
                            clearLabel: hasFilters
                                ? context.l10n.clearSearchAndFilters
                                : null,
                            onClear: _clearSearchAndFilters,
                          );
                        }
                        if (!showArchived && hasAnyPlant) {
                          return EmptyState(
                            icon: Icons.inventory_2_outlined,
                            title: context.l10n.allPlantsArchived,
                            message: context.l10n.allPlantsArchivedHint,
                          );
                        }
                        return EmptyState(
                          icon: Icons.local_florist_outlined,
                          title: context.l10n.noPlantsRegistered,
                          message: context.l10n.emptyPlantsMessage,
                          actionLabel: context.l10n.addPlant,
                          onAction: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AddEditPlantScreen()),
                          ),
                        );
                      }
                      return AdaptiveListView.builder(
                        key: const ValueKey('plants-list'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: plants.length,
                        itemBuilder: (ctx, i) {
                          final plantId = plants[i].plant.id;
                          return PlantListItem(
                            plantWithSpecies: plants[i],
                            isSelectionMode: isSelectionMode,
                            isSelected: selectedIds.contains(plantId),
                            onStartSelection: () => ref
                                .read(plantSelectionProvider.notifier)
                                .state = {plantId},
                            onToggleSelect: () {
                              final current = Set<String>.from(selectedIds);
                              if (!current.remove(plantId)) {
                                current.add(plantId);
                              }
                              ref
                                  .read(plantSelectionProvider.notifier)
                                  .state = current;
                            },
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PlantDetailScreen(plantId: plantId),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: isSelectionMode
          ? null
          : FloatingActionButton(
              tooltip: context.l10n.addPlant,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEditPlantScreen()),
              ),
              child: const Icon(Icons.add),
            ),
    );
  }
}

enum _DeleteChoice { archive, delete }
