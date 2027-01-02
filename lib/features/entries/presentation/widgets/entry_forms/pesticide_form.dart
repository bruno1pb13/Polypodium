import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../defensivos/domain/defensivo_model.dart';
import '../../../../defensivos/presentation/widgets/defensivo_selection_field.dart';
import '../../../domain/entry_details.dart';
import 'entry_form_data.dart';
import 'entry_form_widgets.dart';
import '../../../../../core/theme/glass_colors.dart';

// Holds a selected catalog defensivo + dose controller for one pesticide
// application row.
class PesticideProductEntry {
  PesticideProductEntry();

  /// The row of a [product] already saved in an entry.
  PesticideProductEntry.recorded(PesticideProduct product)
      : _recorded = product,
        selected = recordedDefensivo(product) {
    _recordedAs = selected;
    doseCtrl.text = product.dose ?? '';
  }

  DefensivoModel? selected;
  final TextEditingController doseCtrl = TextEditingController();

  PesticideProduct? _recorded;
  DefensivoModel? _recordedAs;

  /// The product as it goes into the entry; null while none is picked. One
  /// already recorded keeps its data unless another is picked.
  PesticideProduct? get product {
    final selected = this.selected;
    if (selected == null) return null;
    final kept = identical(selected, _recordedAs) ? _recorded : null;
    final dose = doseCtrl.text.trim();
    return PesticideProduct(
      defensivoId: kept == null ? selected.id : kept.defensivoId,
      name: selected.name,
      dose: dose.isEmpty ? null : dose,
      carenciaDays: selected.carenciaDays,
    );
  }

  void dispose() {
    doseCtrl.dispose();
  }
}

// ---------------------------------------------------------------------------
// Pesticide — dynamic list of catalog-picked defensivos + optional
// reapplication recurrence
// ---------------------------------------------------------------------------

/// The rows and the recurrence controller are owned by the screen, which
/// adds/removes rows and stores the picked defensivo through the callbacks.
class PesticideForm extends StatelessWidget {
  final List<PesticideProductEntry> products;
  final TextEditingController recurrenceController;

  /// Whether to flag the rows without a defensivo.
  final bool showErrors;
  final String? recurrenceError;
  final ValueChanged<String>? onRecurrenceChanged;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final void Function(PesticideProductEntry row, DefensivoModel? defensivo)
      onDefensivoSelected;

  const PesticideForm({
    super.key,
    required this.products,
    required this.recurrenceController,
    required this.showErrors,
    this.recurrenceError,
    this.onRecurrenceChanged,
    required this.onAdd,
    required this.onRemove,
    required this.onDefensivoSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EntrySectionTitle(emoji: '🧪', label: context.l10n.entryTypePesticide),
        const SizedBox(height: 4),
        EntryHintText(context.l10n.pesticideProductsHint),
        const SizedBox(height: 12),
        ...List.generate(products.length, (i) {
          final p = products[i];
          final canRemove = products.length > 1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DefensivoSelectionField(
                        selectedDefensivo: p.selected,
                        errorText: showErrors && p.selected == null
                            ? context.l10n.defensivoRequired
                            : null,
                        onDefensivoSelected: (d) => onDefensivoSelected(p, d),
                      ),
                    ),
                    if (canRemove) ...[
                      const SizedBox(width: 4),
                      EntryRemoveRowButton(onPressed: () => onRemove(i)),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                EntryTextField(
                  controller: p.doseCtrl,
                  label: context.l10n.pesticideDoseLabel,
                  hint: context.l10n.pesticideDoseHint,
                ),
                if (i < products.length - 1) ...[
                  const SizedBox(height: 12),
                  Divider(
                      color: context.glass.tint(0.1), height: 1),
                ],
              ],
            ),
          );
        }),
        EntryAddRowButton(label: context.l10n.addDefensivo, onPressed: onAdd),
        const SizedBox(height: 16),
        EntryNumericField(
          controller: recurrenceController,
          label: context.l10n.pesticideRecurrenceLabel,
          suffix: context.l10n.daysSuffix,
          hint: '15',
          hasError: recurrenceError != null,
          errorText: recurrenceError,
          onChanged: onRecurrenceChanged,
        ),
        const SizedBox(height: 4),
        EntryHintText(context.l10n.pesticideRecurrenceHint),
      ],
    );
  }
}
