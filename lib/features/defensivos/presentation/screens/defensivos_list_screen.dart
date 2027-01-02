import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/utils/photo_cache_width.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/glass_scaffold.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/defensivo_model.dart';
import '../providers/defensivos_providers.dart';
import '../providers/defensivos_search_providers.dart';
import 'add_edit_defensivo_screen.dart';
import '../../../../core/theme/glass_colors.dart';

class DefensivosListScreen extends ConsumerStatefulWidget {
  const DefensivosListScreen({super.key});

  @override
  ConsumerState<DefensivosListScreen> createState() =>
      _DefensivosListScreenState();
}

class _DefensivosListScreenState extends ConsumerState<DefensivosListScreen> {
  final _searchController = TextEditingController();

  Future<void> _refresh() async {
    ref.invalidate(defensivosNotifierProvider);
    try {
      await ref.read(filteredSortedDefensivosProvider.future);
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defensivosAsync = ref.watch(filteredSortedDefensivosProvider);

    return GlassScaffold(
      title: context.l10n.navDefensivos,
      body: Column(
        children: [
          AppSearchBar<DefensivoSortOption>(
            controller: _searchController,
            hintText: context.l10n.searchDefensivosHint,
            onChanged: (value) {
              ref
                  .read(defensivoSearchQueryProvider.notifier)
                  .setQuery(value);
            },
            onSortSelected: (option) {
              ref
                  .read(defensivoSortOptionNotifierProvider.notifier)
                  .setSortOption(option);
            },
            sortOptions: [
              PopupMenuItem(
                value: DefensivoSortOption.nameAZ,
                child: Text(context.l10n.sortNameAZ),
              ),
              PopupMenuItem(
                value: DefensivoSortOption.nameZA,
                child: Text(context.l10n.sortNameZA),
              ),
              PopupMenuItem(
                value: DefensivoSortOption.dateAdded,
                child: Text(context.l10n.sortDateAdded),
              ),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              color: Colors.white,
              backgroundColor: Colors.black54,
              child: defensivosAsync.when(
                skipLoadingOnReload: true,
                loading: () => Center(
                  child:
                      CircularProgressIndicator(color: context.glass.fg),
                ),
                error: (e, _) => ErrorState(error: e, onRetry: _refresh),
                data: (defensivos) {
                  if (defensivos.isEmpty) {
                    return _searchController.text.isNotEmpty
                        ? EmptyState.noMatches(
                            context,
                            title: context.l10n.noDefensivosFound,
                            onClear: () {
                              _searchController.clear();
                              ref.read(defensivoSearchQueryProvider.notifier).setQuery('');
                            },
                          )
                        : EmptyState(
                            icon: Icons.science_outlined,
                            title: context.l10n.noDefensivosRegistered,
                            message: context.l10n.emptyDefensivosMessage,
                            actionLabel: context.l10n.addDefensivo,
                            onAction: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const AddEditDefensivoScreen()),
                            ),
                          );
                  }
                  return AdaptiveListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    itemCount: defensivos.length,
                    itemBuilder: (ctx, i) => _DefensivoListItem(
                      defensivo: defensivos[i],
                      onEdit: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddEditDefensivoScreen(
                              defensivo: defensivos[i]),
                        ),
                      ),
                      onDelete: () =>
                          _confirmDelete(context, ref, defensivos[i].id),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: context.l10n.addDefensivo,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditDefensivoScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.deleteDefensivoTitle),
        content: Text(ctx.l10n.deleteDefensivoBody),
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
      await ref.read(defensivosNotifierProvider.notifier).delete(id);
    }
  }
}

class _DefensivoListItem extends ConsumerWidget {
  final DefensivoModel defensivo;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DefensivoListItem({
    required this.defensivo,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transparencyEnabled = ref.watch(transparencyEnabledNotifierProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final categoryLabel = defensivo.displayCategoryLabel(
        (c) => c.label(context.l10n));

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
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: transparencyEnabled
                        ? context.glass.tint(0.1)
                        : colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                    image: defensivo.imagePath != null
                        ? DecorationImage(
                            image: defensivo.imagePath!
                                    .startsWith('assets/')
                                ? AssetImage(defensivo.imagePath!)
                                    as ImageProvider
                                : ResizeImage(
                                    FileImage(File(defensivo.imagePath!)),
                                    width: photoCacheWidth(context, 48),
                                  ),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: defensivo.imagePath == null
                      ? Icon(
                          Icons.science_outlined,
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
                        defensivo.name,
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
                      if (categoryLabel != null &&
                          categoryLabel.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          categoryLabel,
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
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  color: transparencyEnabled
                      ? context.glass.fgMuted
                      : colorScheme.onSurfaceVariant,
                  tooltip: context.l10n.editDefensivo,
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
