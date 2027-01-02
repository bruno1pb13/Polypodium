import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_colors.dart';
import '../../domain/plant_filters.dart';
import '../../domain/plant_model.dart';
import '../providers/plant_search_providers.dart';
import '../providers/plants_providers.dart';

/// Button that opens the filters, followed by the active ones, each
/// removable on its own.
class PlantFilterBar extends ConsumerWidget {
  const PlantFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(plantFiltersProvider);
    final notifier = ref.read(plantFiltersProvider.notifier);
    final plants = ref.watch(plantsWithSpeciesProvider).value ?? const [];
    final options = _FilterOptions.of(plants, l10n);

    Widget active(String label, VoidCallback onRemove) => Padding(
          padding: const EdgeInsets.only(left: 8),
          child: _FilterChip(
            label: label,
            selected: true,
            onTap: onRemove,
            tooltip: l10n.plantFilterRemove(label),
            removable: true,
          ),
        );

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(
          children: [
            _FilterChip(
              label: filters.isEmpty
                  ? l10n.plantFilters
                  : l10n.plantFiltersCount(filters.count),
              icon: Icons.filter_list,
              selected: false,
              onTap: () => showPlantFilterSheet(context),
            ),
            for (final c in PlantCondition.values)
              if (filters.conditions.contains(c))
                active(_conditionLabel(c, l10n),
                    () => notifier.update((f) => f.toggleCondition(c))),
            for (final t in PetToxicity.values)
              if (filters.toxicity.contains(t))
                active('${l10n.petToxicityLabel}: ${t.label(l10n)}',
                    () => notifier.update((f) => f.toggleToxicity(t))),
            for (final id in filters.locationIds)
              active(options.locations[id] ?? l10n.plantFilterGone,
                  () => notifier.update((f) => f.toggleLocation(id))),
            for (final id in filters.potIds)
              active(options.pots[id] ?? l10n.plantFilterGone,
                  () => notifier.update((f) => f.togglePot(id))),
          ],
        ),
      ),
    );
  }
}

Future<void> showPlantFilterSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: context.glass.sheet,
      builder: (_) => const _PlantFilterSheet(),
    );

String _conditionLabel(PlantCondition condition, AppLocalizations l10n) =>
    switch (condition) {
      PlantCondition.needsWater => l10n.plantFilterNeedsWater,
      PlantCondition.noSchedule => l10n.plantFilterNoSchedule,
      PlantCondition.pest => l10n.plantFilterPest,
      PlantCondition.chlorosis => l10n.plantFilterChlorosis,
    };

/// The locations and pots the plants are in, by id and in name order, with
/// "none" last when some plant has none.
class _FilterOptions {
  const _FilterOptions(this.locations, this.pots);

  factory _FilterOptions.of(
      List<PlantWithSpecies> plants, AppLocalizations l10n) {
    Map<String, String> named(
        (String, String)? Function(PlantWithSpecies) of, String none) {
      final names = <String, String>{};
      var missing = false;
      for (final p in plants) {
        if (of(p) case (final id, final name)) {
          names[id] = name;
        } else {
          missing = true;
        }
      }
      if (names.isEmpty) return const {};
      final sorted = names.entries.toList()
        ..sort((a, b) =>
            a.value.toLowerCase().compareTo(b.value.toLowerCase()));
      return {
        for (final e in sorted) e.key: e.value,
        if (missing) PlantFilters.none: none,
      };
    }

    return _FilterOptions(
      named((p) => p.location == null ? null : (p.location!.id, p.location!.name),
          l10n.plantFilterNoLocation),
      named((p) => p.pot == null ? null : (p.pot!.id, p.pot!.name),
          l10n.plantFilterNoPot),
    );
  }

  final Map<String, String> locations;
  final Map<String, String> pots;
}

class _PlantFilterSheet extends ConsumerWidget {
  const _PlantFilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(plantFiltersProvider);
    final notifier = ref.read(plantFiltersProvider.notifier);
    final plants = ref.watch(plantsWithSpeciesProvider).value ?? const [];
    final options = _FilterOptions.of(plants, l10n);
    final matches = ref.watch(filteredSortedPlantsProvider).value?.length;

    Widget section(String title, List<Widget> chips) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: TextStyle(
                    color: context.glass.fg,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Wrap(spacing: 8, children: chips),
            ],
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                section(l10n.plantFilterCondition, [
                  for (final c in PlantCondition.values)
                    _FilterChip(
                      label: _conditionLabel(c, l10n),
                      selected: filters.conditions.contains(c),
                      onTap: () =>
                          notifier.update((f) => f.toggleCondition(c)),
                    ),
                ]),
                section(l10n.petToxicityLabel, [
                  for (final t in [
                    PetToxicity.nonToxic,
                    PetToxicity.toxic,
                    PetToxicity.unknown,
                  ])
                    _FilterChip(
                      label: t.label(l10n),
                      selected: filters.toxicity.contains(t),
                      onTap: () => notifier.update((f) => f.toggleToxicity(t)),
                    ),
                ]),
                if (options.locations.isNotEmpty)
                  section(l10n.plantFilterLocation, [
                    for (final MapEntry(key: id, value: name)
                        in options.locations.entries)
                      _FilterChip(
                        label: name,
                        selected: filters.locationIds.contains(id),
                        onTap: () =>
                            notifier.update((f) => f.toggleLocation(id)),
                      ),
                  ]),
                if (options.pots.isNotEmpty)
                  section(l10n.plantFilterPot, [
                    for (final MapEntry(key: id, value: name)
                        in options.pots.entries)
                      _FilterChip(
                        label: name,
                        selected: filters.potIds.contains(id),
                        onTap: () => notifier.update((f) => f.togglePot(id)),
                      ),
                  ]),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            overflowSpacing: 8,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: context.glass.fg,
                    minimumSize: const Size(48, 48)),
                onPressed: filters.isEmpty
                    ? null
                    : () => notifier.update((_) => const PlantFilters()),
                child: Text(l10n.plantFilterClear),
              ),
              FilledButton(
                style:
                    FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => Navigator.pop(context),
                child: Text(matches == null
                    ? l10n.plantFilterDone
                    : l10n.plantFilterShow(matches)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.tooltip,
    this.removable = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? tooltip;
  final bool removable;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.onPrimary : context.glass.fg;
    return RawChip(
      avatar: icon == null ? null : Icon(icon, size: 18, color: color),
      label: Text(label),
      tooltip: tooltip,
      selected: selected,
      onPressed: removable ? null : onTap,
      onDeleted: removable ? onTap : null,
      deleteIcon: Icon(Icons.close, size: 18, color: color),
      deleteButtonTooltipMessage: tooltip,
      showCheckmark: false,
      backgroundColor: context.glass.scrim(0.2),
      selectedColor: colors.primary,
      labelStyle: TextStyle(color: color, fontSize: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: context.glass.outline),
      ),
    );
  }
}
