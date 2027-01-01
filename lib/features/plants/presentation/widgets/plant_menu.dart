import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../entries/presentation/screens/add_entry_screen.dart';
import '../../../entries/presentation/watering_actions.dart';
import '../../domain/plant_model.dart';
import '../screens/add_edit_plant_screen.dart';

enum PlantMenuAction { water, addEntry, edit, select }

/// What can be done to [plant] from a list. Care is only offered for plants
/// still in the garden.
List<PopupMenuEntry<PlantMenuAction>> plantMenuItems(
  AppLocalizations l10n,
  PlantModel plant, {
  required bool canSelect,
}) =>
    [
      for (final (action, icon, label) in [
        if (plant.isActive) ...[
          (
            PlantMenuAction.water,
            Icons.water_drop_outlined,
            l10n.plantMenuWater
          ),
          (
            PlantMenuAction.addEntry,
            Icons.post_add_outlined,
            l10n.plantMenuAddEntry
          ),
        ],
        (PlantMenuAction.edit, Icons.edit_outlined, l10n.editPlant),
        if (canSelect)
          (
            PlantMenuAction.select,
            Icons.check_circle_outline,
            l10n.plantMenuSelect
          ),
      ])
        PopupMenuItem(
          value: action,
          child: Row(
            children: [
              Icon(icon),
              const SizedBox(width: 12),
              Flexible(child: Text(label)),
            ],
          ),
        ),
    ];

void runPlantMenuAction(
  BuildContext context,
  WidgetRef ref,
  PlantModel plant,
  PlantMenuAction action, {
  VoidCallback? onSelect,
}) {
  switch (action) {
    case PlantMenuAction.water:
      waterPlants(context, ref, [plant.id]);
    case PlantMenuAction.addEntry:
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AddEntryScreen(plantId: plant.id)),
      );
    case PlantMenuAction.edit:
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AddEditPlantScreen(plant: plant)),
      );
    case PlantMenuAction.select:
      onSelect?.call();
  }
}
