import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/glass_colors.dart';

/// When a new plant was last watered: unknown (null), today, yesterday or a
/// picked day.
class LastWateringField extends StatelessWidget {
  const LastWateringField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final value = this.value;
    final isOther = value != null && value != today && value != yesterday;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.lastWateringLabel,
          style: TextStyle(color: context.glass.fgMuted, fontSize: 13),
        ),
        Wrap(
          spacing: 8,
          children: [
            _chip(context, l10n.dontKnow, value == null, () => onChanged(null)),
            _chip(context, l10n.dayToday, value == today,
                () => onChanged(today)),
            _chip(context, l10n.dayYesterday, value == yesterday,
                () => onChanged(yesterday)),
            _chip(
              context,
              // In UTC, where every day has 24 hours.
              isOther
                  ? l10n.daysAgoCount(
                      DateTime.utc(today.year, today.month, today.day)
                          .difference(DateTime.utc(
                              value.year, value.month, value.day))
                          .inDays)
                  : l10n.otherDay,
              isOther,
              () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: value ?? today,
                  firstDate: DateTime(2000),
                  lastDate: today,
                );
                if (picked != null) onChanged(picked);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, String label, bool selected,
      VoidCallback onSelected) {
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      backgroundColor: context.glass.scrim(0.2),
      selectedColor: colors.primary,
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected ? colors.onPrimary : context.glass.fgMuted,
        fontSize: 13,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: context.glass.tint(selected ? 0.3 : 0.12)),
      ),
    );
  }
}
