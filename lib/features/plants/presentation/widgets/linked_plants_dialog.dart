import 'package:flutter/material.dart';

import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../domain/plant_model.dart';

/// Tells that something can't be deleted because of [plants], listing them
/// (archived ones too, which aren't on the Home list).
Future<void> showLinkedPlantsDialog(
  BuildContext context, {
  required String name,
  required String body,
  required List<PlantModel> plants,
}) =>
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final l10n = ctx.l10n;
        return AlertDialog(
          title: Text(l10n.linkedPlantsTitle(name)),
          scrollable: true,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(body),
              const SizedBox(height: 12),
              for (final plant in plants)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '• ${plant.nickname}'
                    '${plant.isActive ? '' : ' · ${plant.status.label(l10n)}'}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
            ),
          ],
        );
      },
    );
