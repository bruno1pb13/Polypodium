import 'package:flutter/material.dart';

import '../../../../../core/enums.dart';
import '../../../../../core/l10n/l10n.dart';
import 'entry_choice_chip.dart';
import 'entry_form_widgets.dart';

// ---------------------------------------------------------------------------
// Bloom — optional stage
// ---------------------------------------------------------------------------

class BloomForm extends StatelessWidget {
  final BloomStage? stage;
  final ValueChanged<BloomStage?> onStageChanged;

  const BloomForm({
    super.key,
    required this.stage,
    required this.onStageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EntrySectionTitle(
            emoji: EntryType.bloom.emoji, label: l10n.entryTypeBloom),
        const SizedBox(height: 4),
        EntryHintText(l10n.bloomHint),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in BloomStage.values)
              EntryChoiceChip(
                label: Text(s.label(l10n)),
                selected: stage == s,
                onSelected: () => onStageChanged(stage == s ? null : s),
              ),
          ],
        ),
      ],
    );
  }
}
