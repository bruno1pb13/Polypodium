import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/error_state.dart';
import '../../domain/soil_model.dart';
import '../providers/soils_providers.dart';
import '../providers/soils_search_providers.dart';
import '../screens/add_edit_soil_screen.dart';
import '../../../../core/theme/glass_colors.dart';

/// Soil picker. Pops with the picked [SoilModel], which may be one just
/// created from it.
class SoilPickerSheet extends ConsumerStatefulWidget {
  final String? selectedSoilId;

  const SoilPickerSheet({super.key, this.selectedSoilId});

  @override
  ConsumerState<SoilPickerSheet> createState() => _SoilPickerSheetState();
}

class _SoilPickerSheetState extends ConsumerState<SoilPickerSheet> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createSoil() async {
    final created = await Navigator.push<SoilModel>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditSoilScreen()),
    );
    if (created != null && mounted) Navigator.pop(context, created);
  }

  @override
  Widget build(BuildContext context) {
    final soilsAsync = ref.watch(filteredSortedSoilsProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: context.glass.sheet,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: context.glass.tint(0.1)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.glass.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.selectSoilTitle,
                style: TextStyle(
                  color: context.glass.fg,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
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
                child: soilsAsync.when(
                  skipLoadingOnReload: true,
                  loading: () => Center(
                    child: CircularProgressIndicator(color: context.glass.fg),
                  ),
                  error: (e, _) => ErrorState(
                    error: e,
                    onRetry: () => ref.invalidate(soilsNotifierProvider),
                  ),
                  data: (soils) {
                    return ListView.builder(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
                      itemCount: soils.length + 1,
                      itemBuilder: (context, index) {
                        if (index == soils.length) {
                          final button = Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: FilledButton.icon(
                              onPressed: _createSoil,
                              icon: const Icon(Icons.add),
                              label: Text(context.l10n.newSoil),
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    context.glass.tint(0.1),
                                foregroundColor: context.glass.fg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          );
                          if (soils.isNotEmpty) return button;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 24),
                                child: Text(
                                  context.l10n.noSoilsFound,
                                  textAlign: TextAlign.center,
                                  style:
                                      TextStyle(color: context.glass.fgMuted),
                                ),
                              ),
                              button,
                            ],
                          );
                        }

                        final soil = soils[index];
                        final isSelected = soil.id == widget.selectedSoilId;

                        return _SoilListTile(
                          soil: soil,
                          isSelected: isSelected,
                          onTap: () => Navigator.pop(context, soil),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoilListTile extends StatelessWidget {
  final SoilModel soil;
  final bool isSelected;
  final VoidCallback onTap;

  const _SoilListTile({
    required this.soil,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
                : context.glass.tint(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : context.glass.tint(0.1),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: context.glass.tint(0.1),
                  borderRadius: BorderRadius.circular(12),
                  image: soil.imagePath != null
                      ? DecorationImage(
                          image: soil.imagePath!.startsWith('assets/')
                              ? AssetImage(soil.imagePath!) as ImageProvider
                              : FileImage(File(soil.imagePath!)),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: soil.imagePath == null
                    ? Icon(Icons.terrain_outlined, color: context.glass.fgMuted)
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
                        color: context.glass.fg,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (soil.composition != null)
                      Text(
                        soil.composition!,
                        style: TextStyle(
                          color: context.glass.fgMuted,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
