import 'package:flutter/material.dart';

import '../../../../../core/theme/glass_colors.dart';

/// Single-choice chip of the entry forms, readable over the glass card in
/// either theme.
class EntryChoiceChip extends StatelessWidget {
  const EntryChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final Widget label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.onPrimary : context.glass.fgMuted;
    return ChoiceChip(
      avatar: icon == null ? null : Icon(icon, size: 18, color: color),
      label: label,
      selected: selected,
      onSelected: (_) => onSelected(),
      backgroundColor: context.glass.scrim(0.2),
      selectedColor: colors.primary,
      showCheckmark: false,
      labelStyle: TextStyle(
        color: color,
        fontSize: 13,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected ? context.glass.tint(0.3) : context.glass.tint(0.12),
        ),
      ),
    );
  }
}
