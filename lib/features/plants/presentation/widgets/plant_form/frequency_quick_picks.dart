import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/glass_colors.dart';

/// Shown under an empty watering frequency: what leaving it empty means and
/// starting values by kind of plant.
class FrequencyQuickPicks extends StatelessWidget {
  const FrequencyQuickPicks({
    super.key,
    required this.onPicked,
    this.speciesDays,
  });

  final ValueChanged<int> onPicked;

  /// The chosen species' own interval, which applies while the plant has
  /// none.
  final int? speciesDays;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final speciesDays = this.speciesDays;
    final noteStyle = TextStyle(color: context.glass.fgMuted, fontSize: 13);
    if (speciesDays != null) {
      return Text(
        l10n.frequencyFromSpeciesNote(l10n.daysCount(speciesDays)),
        style: noteStyle,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.notifications_off_outlined,
                size: 18, color: context.glass.fgMuted),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.frequencyMissingNote, style: noteStyle)),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final (type, days) in [
              (l10n.plantTypeSucculent, 14),
              (l10n.plantTypeFoliage, 7),
              (l10n.plantTypeFlower, 4),
              (l10n.plantTypeVegetable, 2),
            ])
              ActionChip(
                label: Text(l10n.frequencyQuickPick(type, l10n.daysCount(days))),
                onPressed: () => onPicked(days),
                backgroundColor: context.glass.scrim(0.2),
                labelStyle: TextStyle(color: context.glass.fg, fontSize: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: context.glass.tint(0.12)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
