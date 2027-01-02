import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n.dart';
import '../../domain/soil_model.dart';
import 'soil_picker_sheet.dart';
import '../../../../core/theme/glass_colors.dart';

class SoilSelectionField extends StatelessWidget {
  final SoilModel? selectedSoil;
  final String? errorText;
  final bool isRecommended;
  final ValueChanged<SoilModel?> onSoilSelected;

  /// Field label; defaults to the plant form's "Soil type".
  final String? label;

  /// Shown when no soil is picked. When given, a picked soil can also be
  /// cleared back to it; otherwise the field asks for a soil.
  final String? emptyLabel;

  const SoilSelectionField({
    super.key,
    this.selectedSoil,
    this.errorText,
    this.isRecommended = false,
    required this.onSoilSelected,
    this.label,
    this.emptyLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () async {
            final result = await showModalBottomSheet<SoilModel>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => SoilPickerSheet(
                selectedSoilId: selectedSoil?.id,
              ),
            );
            if (result != null) {
              onSoilSelected(result);
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: context.glass.tint(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: errorText != null
                    ? Theme.of(context).colorScheme.error
                    : context.glass.outline,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.glass.tint(0.1),
                    borderRadius: BorderRadius.circular(8),
                    image: selectedSoil?.imagePath != null
                        ? DecorationImage(
                            image: selectedSoil!.imagePath!.startsWith('assets/')
                                ? AssetImage(selectedSoil!.imagePath!)
                                    as ImageProvider
                                : FileImage(File(selectedSoil!.imagePath!)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: selectedSoil?.imagePath == null
                      ? Icon(Icons.terrain_outlined,
                          color: context.glass.fgMuted, size: 20)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label ??
                            '${context.l10n.soilTypeLabel}${isRecommended ? ' ${context.l10n.recommendedSuffix}' : ''}',
                        style: TextStyle(
                          color: context.glass.fgMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        selectedSoil?.name ??
                            emptyLabel ??
                            context.l10n.selectSoilTitle,
                        style: TextStyle(
                          color: selectedSoil != null
                              ? context.glass.fg
                              : emptyLabel != null
                                  ? context.glass.fgMuted
                                  : context.glass.fgAlpha(0.4),
                          fontSize: 15,
                          fontWeight: selectedSoil != null
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selectedSoil != null && emptyLabel != null)
                  IconButton(
                    onPressed: () => onSoilSelected(null),
                    tooltip: emptyLabel,
                    icon: Icon(Icons.close, color: context.glass.fgFaint),
                  )
                else
                  Icon(Icons.keyboard_arrow_down,
                      color: context.glass.fgFaint),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              errorText!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}
