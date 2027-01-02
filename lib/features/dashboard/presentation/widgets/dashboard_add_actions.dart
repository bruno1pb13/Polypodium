import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_colors.dart';
import '../../../../core/utils/string_utils.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../entries/presentation/screens/add_entry_screen.dart';
import '../../../plants/domain/plant_model.dart';
import '../../../plants/presentation/providers/plants_providers.dart';
import '../../../plants/presentation/screens/add_edit_plant_screen.dart';
import '../../../plants/presentation/widgets/plant_short_code_text.dart';
import '../../../pots/presentation/widgets/plants_for_pot_sheet.dart';
import '../../../pots/presentation/widgets/pot_ui.dart';

enum _AddAction { care, plant }

/// What the dashboard's "+" does: record care for some plants or add a new
/// one. With no plant to care for, it goes straight to the new plant.
Future<void> showDashboardAddActions(
    BuildContext context, WidgetRef ref) async {
  final navigator = Navigator.of(context);
  final plants =
      ref.read(plantsWithSpeciesProvider).value ?? const <PlantWithSpecies>[];
  final action = plants.any((p) => p.plant.isActive)
      ? await _pickAction(context)
      : _AddAction.plant;
  if (!navigator.mounted) return;
  switch (action) {
    case null:
      return;
    case _AddAction.plant:
      await navigator.push(MaterialPageRoute<void>(
          builder: (_) => const AddEditPlantScreen()));
    case _AddAction.care:
      final ids = await showModalBottomSheet<List<String>>(
        context: navigator.context,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const PlantsForCareSheet(),
      );
      if (ids == null || ids.isEmpty || !navigator.mounted) return;
      await navigator.push(MaterialPageRoute<void>(
          builder: (_) => AddEntryScreen.bulk(plantIds: ids)));
  }
}

Future<_AddAction?> _pickAction(BuildContext context) =>
    showModalBottomSheet<_AddAction>(
      context: context,
      useRootNavigator: true,
      backgroundColor: context.glass.sheet,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        Widget option(_AddAction action, IconData icon, String title,
                String subtitle) =>
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
              leading: Icon(icon, color: context.glass.fg),
              title: Text(title, style: TextStyle(color: context.glass.fg)),
              subtitle: Text(subtitle,
                  style: TextStyle(color: context.glass.fgMuted)),
              onTap: () => Navigator.pop(context, action),
            );
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                option(
                    _AddAction.care,
                    Icons.playlist_add,
                    context.l10n.dashboardRecordCare,
                    context.l10n.dashboardRecordCareSubtitle),
                option(
                    _AddAction.plant,
                    Icons.local_florist_outlined,
                    context.l10n.newPlant,
                    context.l10n.dashboardNewPlantSubtitle),
              ],
            ),
          ),
        );
      },
    );

/// Multi-select of the active plants; pops the picked ids.
class PlantsForCareSheet extends ConsumerStatefulWidget {
  const PlantsForCareSheet({super.key});

  @override
  ConsumerState<PlantsForCareSheet> createState() => _PlantsForCareSheetState();
}

class _PlantsForCareSheetState extends ConsumerState<PlantsForCareSheet> {
  final _searchController = TextEditingController();
  final _selected = <String>{};
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggle(String id) => setState(() {
        if (!_selected.remove(id)) _selected.add(id);
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final all =
        ref.watch(plantsWithSpeciesProvider).value ?? const <PlantWithSpecies>[];
    final plants = [
      for (final p in all)
        if (p.plant.isActive && plantMatchesPotQuery(p, _query)) p,
    ]..sort((a, b) => a.plant.nickname
        .normalize()
        .compareTo(b.plant.nickname.normalize()));
    final allSelected =
        plants.isNotEmpty && plants.every((p) => _selected.contains(p.plant.id));

    return PotSheetFrame(
      title: l10n.dashboardPickPlants,
      child: Column(
        children: [
          AppSearchBar<Never>(
            controller: _searchController,
            hintText: l10n.searchPlantsHint,
            onChanged: (v) => setState(() => _query = v.normalize()),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextButton(
                onPressed: plants.isEmpty || allSelected
                    ? null
                    : () => setState(
                        () => _selected.addAll(plants.map((p) => p.plant.id))),
                child: Text(l10n.selectAllPlants),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: plants.length,
              itemBuilder: (context, i) {
                final p = plants[i];
                final id = p.plant.id;
                return PotPickerTile(
                  leading: Icon(Icons.local_florist_outlined,
                      color: context.glass.fgMuted),
                  title: p.plant.nickname,
                  titleSuffix: PlantShortCodeText(p.plant.shortCode),
                  subtitle: [
                    p.species.popularName,
                    if (p.location != null) p.location!.name,
                  ].join(' · '),
                  selected: _selected.contains(id),
                  trailing: Checkbox(
                    value: _selected.contains(id),
                    onChanged: (_) => _toggle(id),
                  ),
                  onTap: () => _toggle(id),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                16, 8, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
                onPressed: _selected.isEmpty
                    ? null
                    : () => Navigator.pop(context, _selected.toList()),
                child: Text(l10n.dashboardContinueWith(_selected.length)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
