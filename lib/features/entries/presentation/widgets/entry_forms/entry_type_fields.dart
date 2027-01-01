import 'package:flutter/material.dart';

import '../../../../../core/enums.dart';
import '../../../../../core/l10n/l10n.dart';
import '../../../../pots/presentation/widgets/pot_ui.dart';
import 'bloom_form.dart';
import 'chlorosis_form.dart';
import 'entry_form_data.dart';
import 'fertilizer_form.dart';
import 'harvest_form.dart';
import 'height_form.dart';
import 'irrigation_form.dart';
import 'observation_form.dart';
import 'pest_form.dart';
import 'pesticide_form.dart';
import 'pruning_form.dart';
import 'repotting_form.dart';

/// Whether [type] has fields of its own besides the note and photos.
bool hasEntryTypeFields(EntryType type) =>
    type != EntryType.other && type != EntryType.history;

/// The fields of an entry of [type], bound to [data].
class EntryTypeFields extends StatelessWidget {
  const EntryTypeFields({
    super.key,
    required this.type,
    required this.data,
    required this.showErrors,
    required this.onChanged,
    this.recorded = false,
  });

  final EntryType type;
  final EntryFormData data;

  /// Whether to point out the missing and invalid fields.
  final bool showErrors;

  /// Called after [data] changed.
  final VoidCallback onChanged;

  /// Whether the entry is already recorded: what it moved when it was
  /// created (a repotting's soil and pot) can't be picked again.
  final bool recorded;

  void _set(VoidCallback change) {
    change();
    onChanged();
  }

  // Typing only matters to the screen once errors are shown.
  void _typed(String _) {
    if (showErrors) onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = showErrors && data.hasError(type);
    return switch (type) {
      EntryType.irrigation => IrrigationForm(
          intensity: data.irrigationIntensity,
          onIntensityChanged: (v) =>
              _set(() => data.irrigationIntensity = v),
        ),
      EntryType.fertilizer => FertilizerForm(
          products: data.fertilizerProducts,
          showErrors: showErrors,
          onAdd: () =>
              _set(() => data.fertilizerProducts.add(FertilizerProductEntry())),
          onRemove: (i) => _set(
              () => data.fertilizerProducts.removeAt(i).dispose()),
          onChanged: _typed,
        ),
      EntryType.pruning => PruningForm(
          reason: data.pruningReason,
          onReasonChanged: (r) => _set(() => data.pruningReason = r),
        ),
      EntryType.observation => ObservationForm(
          healthScore: data.healthScore,
          onHealthScoreChanged: (s) => _set(() => data.healthScore = s),
        ),
      EntryType.height => HeightForm(
          controller: data.heightCtrl,
          hasError: hasError,
          onChanged: _typed,
        ),
      EntryType.chlorosis => ChlorosisForm(
          severity: data.chlorosisSeverity,
          onSeverityChanged: (s) => _set(() => data.chlorosisSeverity = s),
        ),
      EntryType.pest => PestForm(
          pestTypeController: data.pestTypeCtrl,
          severity: data.pestSeverity,
          hasError: hasError,
          onPestTypeChanged: _typed,
          onSeverityChanged: (s) => _set(() => data.pestSeverity = s),
        ),
      EntryType.pesticide => PesticideForm(
          products: data.pesticideProducts,
          recurrenceController: data.pesticideRecurrenceCtrl,
          showErrors: showErrors,
          recurrenceError: showErrors && data.hasRecurrenceError
              ? context.l10n.reminderIntervalInvalid
              : null,
          onRecurrenceChanged: _typed,
          onAdd: () =>
              _set(() => data.pesticideProducts.add(PesticideProductEntry())),
          onRemove: (i) =>
              _set(() => data.pesticideProducts.removeAt(i).dispose()),
          onDefensivoSelected: (p, d) => _set(() => p.selected = d),
        ),
      EntryType.repotting => RepottingForm(
          diameterController: data.potDiameterCtrl,
          diameterError: hasError ? context.l10n.numberInvalid : null,
          onDiameterChanged: _typed,
          material: data.potMaterial,
          onMaterialChanged: (m) => _set(() => data.potMaterial = m),
          newSoil: data.newSoil,
          onSoilChanged:
              recorded ? null : (soil) => _set(() => data.newSoil = soil),
          pot: data.repotPot,
          onPotChanged: recorded
              ? null
              : (pot) => _set(() {
                    data.repotPot = pot;
                    // The pot's measures fill the fields left blank.
                    if (pot?.diameterCm != null &&
                        data.potDiameterCtrl.text.trim().isEmpty) {
                      data.potDiameterCtrl.text =
                          formatPotDiameter(pot!.diameterCm!);
                    }
                    data.potMaterial ??= pot?.material;
                  }),
        ),
      EntryType.harvest => HarvestForm(
          quantityController: data.harvestQuantityCtrl,
          quantityError: hasError ? context.l10n.numberInvalid : null,
          onQuantityChanged: _typed,
          unit: data.harvestUnit,
          onUnitChanged: (u) => _set(() => data.harvestUnit = u),
        ),
      EntryType.bloom => BloomForm(
          stage: data.bloomStage,
          onStageChanged: (s) => _set(() => data.bloomStage = s),
        ),
      _ => const SizedBox.shrink(),
    };
  }
}
