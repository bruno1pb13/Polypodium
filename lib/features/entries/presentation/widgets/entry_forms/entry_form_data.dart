import 'package:flutter/material.dart';

import '../../../../../core/enums.dart';
import '../../../../defensivos/domain/defensivo_model.dart';
import '../../../../pots/domain/pot_model.dart';
import '../../../../pots/presentation/widgets/pot_ui.dart';
import '../../../../reminders/domain/reminder_model.dart';
import '../../../../soils/domain/soil_model.dart';
import '../../../domain/entry_details.dart';
import '../../../domain/entry_model.dart';
import 'fertilizer_form.dart';
import 'pesticide_form.dart';

/// The type-specific fields of an entry as typed in the form, shared by the
/// screens that create and edit entries.
class EntryFormData {
  EntryFormData();

  /// The fields filled in with what [entry] has recorded.
  factory EntryFormData.of(EntryModel entry) {
    final data = EntryFormData();
    final value = entry.numericValue;
    switch (entry.type) {
      case EntryType.height:
        data.heightCtrl.text = value == null ? '' : _number(value);
      case EntryType.chlorosis:
        data.chlorosisSeverity = value?.toInt() ?? data.chlorosisSeverity;
      case EntryType.pest:
        data.pestSeverity = value?.toInt() ?? data.pestSeverity;
      case EntryType.irrigation:
        data.irrigationIntensity = value?.toInt() ?? 0;
      case EntryType.observation:
        data.healthScore = value?.toInt() ?? 0;
      default:
        break;
    }
    switch (entry.details) {
      case PestDetails(:final pestType):
        data.pestTypeCtrl.text = pestType ?? '';
      case FertilizerDetails(:final products) when products.isNotEmpty:
        data.fertilizerProducts.single.dispose();
        data.fertilizerProducts
          ..clear()
          ..addAll([
            for (final p in products)
              FertilizerProductEntry()
                ..nameCtrl.text = p.name
                ..doseCtrl.text = p.dose == null ? '' : _number(p.dose!),
          ]);
      case PruningDetails(:final reason):
        data.pruningReason = reason;
      case PesticideDetails(:final products, :final recurrenceDays):
        if (products.isNotEmpty) {
          data.pesticideProducts.single.dispose();
          data.pesticideProducts
            ..clear()
            ..addAll(products.map(PesticideProductEntry.recorded));
        }
        data.pesticideRecurrenceCtrl.text =
            recurrenceDays == null ? '' : '$recurrenceDays';
      case RepottingDetails(:final potDiameterCm, :final potMaterial):
        data._repotting = entry.details as RepottingDetails;
        data.potDiameterCtrl.text =
            potDiameterCm == null ? '' : formatPotDiameter(potDiameterCm);
        data.potMaterial = potMaterial;
      case HarvestDetails(:final quantity, :final unit, :final duringCarencia):
        data.harvestQuantityCtrl.text =
            quantity == null ? '' : _number(quantity);
        data.harvestUnit = unit;
        data._duringCarencia = duringCarencia;
      case BloomDetails(:final stage):
        data.bloomStage = stage;
      default:
        break;
    }
    return data;
  }

  final heightCtrl = TextEditingController();
  final pestTypeCtrl = TextEditingController();

  int chlorosisSeverity = 1;
  int pestSeverity = 1;

  String? pruningReason;

  /// Observation health score, 1–5 (0 = not set).
  int healthScore = 0;

  /// 1=Escassa 2=Moderada 3=Intensa (0 = not set).
  int irrigationIntensity = 0;

  final List<FertilizerProductEntry> fertilizerProducts = [
    FertilizerProductEntry(),
  ];

  // Applied defensivos and the optional recurrence.
  final List<PesticideProductEntry> pesticideProducts = [
    PesticideProductEntry(),
  ];
  final pesticideRecurrenceCtrl = TextEditingController();

  final potDiameterCtrl = TextEditingController();
  PotMaterial? potMaterial;
  SoilModel? newSoil;
  PotModel? repotPot;

  final harvestQuantityCtrl = TextEditingController();
  HarvestUnit? harvestUnit;

  BloomStage? bloomStage;

  /// What a repotting being edited recorded; its moves stay as they were.
  RepottingDetails? _repotting;
  bool _duringCarencia = false;

  /// Notifies as anything is typed in the fields there are now.
  Listenable get typing => Listenable.merge([
        heightCtrl,
        pestTypeCtrl,
        for (final p in fertilizerProducts) ...[p.nameCtrl, p.doseCtrl],
        for (final p in pesticideProducts) p.doseCtrl,
        pesticideRecurrenceCtrl,
        potDiameterCtrl,
        harvestQuantityCtrl,
      ]);

  /// Everything filled in, to tell whether the form changed since it opened.
  /// Blank product rows don't count.
  String snapshot() => [
        heightCtrl.text,
        pestTypeCtrl.text,
        chlorosisSeverity,
        pestSeverity,
        pruningReason,
        healthScore,
        irrigationIntensity,
        for (final p in fertilizerProducts)
          if (p.nameCtrl.text.isNotEmpty || p.doseCtrl.text.isNotEmpty)
            (p.nameCtrl.text, p.doseCtrl.text),
        'pesticides',
        for (final p in pesticideProducts)
          if (p.selected != null || p.doseCtrl.text.isNotEmpty)
            (p.selected?.id, p.selected?.name, p.doseCtrl.text),
        pesticideRecurrenceCtrl.text,
        potDiameterCtrl.text,
        potMaterial,
        newSoil?.id,
        repotPot?.id,
        harvestQuantityCtrl.text,
        harvestUnit,
        bloomStage,
      ].join('\n');

  void dispose() {
    heightCtrl.dispose();
    pestTypeCtrl.dispose();
    for (final p in fertilizerProducts) {
      p.dispose();
    }
    for (final p in pesticideProducts) {
      p.dispose();
    }
    pesticideRecurrenceCtrl.dispose();
    potDiameterCtrl.dispose();
    harvestQuantityCtrl.dispose();
  }

  /// Whether what is typed in [ctrl] isn't a number (e.g. "1,2,3"), which
  /// would be lost when saved.
  static bool _isUnreadable(TextEditingController ctrl) =>
      ctrl.text.trim().isNotEmpty && _parse(ctrl) == null;

  bool get hasRecurrenceError {
    if (pesticideRecurrenceCtrl.text.trim().isEmpty) return false;
    final days = _parse(pesticideRecurrenceCtrl)?.round();
    return days == null || days < 1 || days > maxReminderIntervalDays;
  }

  /// Whether something in the fields of [type] keeps it from being saved.
  bool hasError(EntryType type) => switch (type) {
        EntryType.height => (_parse(heightCtrl) ?? 0) <= 0,
        EntryType.pest => pestTypeCtrl.text.trim().isEmpty,
        EntryType.fertilizer =>
          fertilizerProducts.any((p) => p.isNameMissing || p.isDoseInvalid),
        EntryType.pesticide => hasRecurrenceError ||
            pesticideProducts.any((p) => p.selected == null),
        EntryType.repotting => _isUnreadable(potDiameterCtrl),
        EntryType.harvest => _isUnreadable(harvestQuantityCtrl),
        _ => false,
      };

  double? numericValue(EntryType type) => switch (type) {
        EntryType.height => _parse(heightCtrl),
        EntryType.chlorosis => chlorosisSeverity.toDouble(),
        EntryType.pest => pestSeverity.toDouble(),
        EntryType.irrigation =>
          irrigationIntensity > 0 ? irrigationIntensity.toDouble() : null,
        EntryType.observation =>
          healthScore > 0 ? healthScore.toDouble() : null,
        _ => null,
      };

  EntryDetails? details(EntryType type) {
    switch (type) {
      case EntryType.pest:
        return PestDetails(pestType: pestTypeCtrl.text.trim());
      case EntryType.fertilizer:
        return FertilizerDetails(products: [
          for (final p in fertilizerProducts)
            if (p.nameCtrl.text.trim().isNotEmpty)
              FertilizerProduct(
                  name: p.nameCtrl.text.trim(), dose: _parse(p.doseCtrl)),
        ]);
      case EntryType.pruning:
        return PruningDetails(reason: pruningReason);
      case EntryType.pesticide:
        return PesticideDetails(
          products: [
            for (final p in pesticideProducts)
              if (p.product case final product?) product,
          ],
          recurrenceDays: _parse(pesticideRecurrenceCtrl)?.round(),
        );
      case EntryType.repotting:
        final diameter = _parse(potDiameterCtrl);
        return RepottingDetails(
          potDiameterCm: diameter != null && diameter > 0 ? diameter : null,
          potMaterial: potMaterial,
          newSoilId: newSoil?.id ?? _repotting?.newSoilId,
          newSoilName: newSoil?.name ?? _repotting?.newSoilName,
          fromPotId: _repotting?.fromPotId,
          toPotId: repotPot?.id ?? _repotting?.toPotId,
          toPotName: repotPot?.name ?? _repotting?.toPotName,
        );
      case EntryType.harvest:
        final quantity = _parse(harvestQuantityCtrl);
        return HarvestDetails(
          quantity: quantity != null && quantity > 0 ? quantity : null,
          unit: harvestUnit,
          duringCarencia: _duringCarencia,
        );
      case EntryType.bloom:
        return BloomDetails(stage: bloomStage);
      default:
        return null;
    }
  }

  static double? _parse(TextEditingController ctrl) =>
      double.tryParse(ctrl.text.trim().replaceAll(',', '.'));

  /// [value] as it would be typed: no ".0" on whole numbers.
  static String _number(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';
}

/// What [PesticideProductEntry] shows for a product already recorded, which
/// may no longer be in the catalog.
DefensivoModel recordedDefensivo(PesticideProduct product) => DefensivoModel(
      id: product.defensivoId ?? '',
      name: product.name,
      carenciaDays: product.carenciaDays,
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    );
