import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/enums.dart';
import '../../../../core/l10n/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/utils/photo_cache_width.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/glass_scaffold.dart';
import '../../../plants/presentation/providers/plants_providers.dart';
import '../../../plants/presentation/widgets/linked_plants_dialog.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/soil_model.dart';
import '../providers/soils_providers.dart';
import '../providers/soils_search_providers.dart';
import 'add_edit_soil_screen.dart';
import '../../../../core/theme/glass_colors.dart';

class SoilsListScreen extends ConsumerStatefulWidget {
  const SoilsListScreen({super.key});

  @override
  ConsumerState<SoilsListScreen> createState() => _SoilsListScreenState();
}

class _SoilsListScreenState extends ConsumerState<SoilsListScreen> {
  final _searchController = TextEditingController();

  Future<void> _refresh() async {
    ref.invalidate(soilsNotifierProvider);
    try {
      await ref.read(filteredSortedSoilsProvider.future);
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final soilsAsync = ref.watch(filteredSortedSoilsProvider);

    return GlassScaffold(
      title: context.l10n.navSoils,
      body: Column(
        children: [
          AppSearchBar<SoilSortOption>(
            controller: _searchController,
            hintText: context.l10n.searchSoilsHint,
            onChanged: (value) {
              ref.read(soilSearchQueryProvider.notifier).setQuery(value);
            },
            onSortSelected: (option) {
              ref
                  .read(soilSortOptionNotifierProvider.notifier)
                  .setSortOption(option);
            },
            sortOptions: [
              PopupMenuItem(
                value: SoilSortOption.nameAZ,
                child: Text(context.l10n.sortNameAZ),
              ),
              PopupMenuItem(
                value: SoilSortOption.nameZA,
                child: Text(context.l10n.sortNameZA),
              ),
              PopupMenuItem(
                value: SoilSortOption.dateAdded,
                child: Text(context.l10n.sortDateAdded),
              ),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              color: Colors.white,
              backgroundColor: Colors.black54,
              child: soilsAsync.when(
                skipLoadingOnReload: true,
                loading: () => Center(
                  child:
                      CircularProgressIndicator(color: context.glass.fg),
                ),
                error: (e, _) => ErrorState(error: e, onRetry: _refresh),
                data: (soils) {
                  if (soils.isEmpty) {
                    return _searchController.text.isNotEmpty
                        ? EmptyState.noMatches(
                            context,
                            title: context.l10n.noSoilsFound,
                            onClear: () {
                              _searchController.clear();
                              ref.read(soilSearchQueryProvider.notifier).setQuery('');
                            },
                          )
                        : EmptyState(
                            icon: Icons.terrain_outlined,
                            title: context.l10n.noSoilsRegistered,
                            message: context.l10n.emptySoilsMessage,
                            actionLabel: context.l10n.addSoil,
                            onAction: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const AddEditSoilScreen()),
                            ),
                          );
                  }
                  return AdaptiveListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    itemCount: soils.length,
                    itemBuilder: (ctx, i) => _SoilListItem(
                      soil: soils[i],
                      onEdit: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddEditSoilScreen(soil: soils[i]),
                        ),
                      ),
                      onDelete: () => _confirmDelete(context, ref, soils[i]),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: context.l10n.addSoil,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditSoilScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    SoilModel soil,
  ) async {
    // Deleting it is refused while any plant uses it, archived ones included.
    final linked = (await ref.read(plantsRepositoryProvider).getAll())
        .where((p) => p.soilId == soil.id)
        .toList();
    if (!context.mounted) return;
    if (linked.isNotEmpty) {
      await showLinkedPlantsDialog(
        context,
        name: soil.name,
        body: context.l10n.soilInUseBody(linked.length),
        plants: linked,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.deleteSoilTitle),
        content: Text(ctx.l10n.deleteUnusedSoilBody),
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
        await ref.read(soilsNotifierProvider.notifier).delete(soil.id);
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

class _SoilListItem extends ConsumerWidget {
  final SoilModel soil;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SoilListItem({
    required this.soil,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transparencyEnabled = ref.watch(transparencyEnabledNotifierProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GlassListCard(
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: transparencyEnabled
                        ? context.glass.tint(0.1)
                        : colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                    image: soil.imagePath != null
                        ? DecorationImage(
                            image: soil.imagePath!.startsWith('assets/')
                                ? AssetImage(soil.imagePath!)
                                    as ImageProvider
                                : ResizeImage(
                                    FileImage(File(soil.imagePath!)),
                                    width: photoCacheWidth(context, 48),
                                  ),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: soil.imagePath == null
                      ? Icon(
                          Icons.terrain_outlined,
                          color: transparencyEnabled
                              ? context.glass.fg
                              : colorScheme.primary,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        soil.name,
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
                      if (soil.composition != null &&
                          soil.composition!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          soil.composition!,
                          style: TextStyle(
                            fontSize: 13,
                            color: transparencyEnabled
                                ? context.glass.fgMuted
                                : colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.7),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (soil.imageSource != null &&
                          soil.imageSource!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          context.l10n.imageSource('${soil.imageSource}'),
                          style: TextStyle(
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                            color: transparencyEnabled
                                ? context.glass.fgSubtle
                                : colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.5),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  color: transparencyEnabled
                      ? context.glass.fgMuted
                      : colorScheme.onSurfaceVariant,
                  tooltip: context.l10n.editSoil,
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
