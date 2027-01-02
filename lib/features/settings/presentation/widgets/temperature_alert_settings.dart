import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../weather/domain/temperature_alert.dart';
import '../../../weather/presentation/providers/weather_providers.dart';

/// The dashboard's cold and heat alerts: on or off, and from which
/// temperatures. Only shown where there is a forecast to compare with.
class TemperatureAlertSettingsSection extends ConsumerWidget {
  const TemperatureAlertSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(temperatureAlertSettingsNotifierProvider);
    final notifier =
        ref.read(temperatureAlertSettingsNotifierProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          key: const ValueKey('temperature-alerts-switch'),
          title: Text(l10n.temperatureAlertSettingTitle),
          subtitle: Text(l10n.temperatureAlertSettingSubtitle),
          secondary: const Icon(Icons.thermostat_outlined),
          value: settings.enabled,
          onChanged: (v) => notifier.save(settings.copyWith(enabled: v)),
        ),
        if (settings.enabled) ...[
          _DegreesSlider(
            key: const ValueKey('temperature-alert-cold'),
            title: l10n.temperatureAlertColdAt,
            value: settings.coldAt,
            limits: TemperatureAlertSettings.coldLimits,
            defaultValue: TemperatureAlertSettings.defaultColdAt,
            onChanged: (v) => notifier.save(settings.copyWith(coldAt: v)),
          ),
          _DegreesSlider(
            key: const ValueKey('temperature-alert-heat'),
            title: l10n.temperatureAlertHeatAt,
            value: settings.heatAt,
            limits: TemperatureAlertSettings.heatLimits,
            defaultValue: TemperatureAlertSettings.defaultHeatAt,
            onChanged: (v) => notifier.save(settings.copyWith(heatAt: v)),
          ),
        ],
      ],
    );
  }
}

class _DegreesSlider extends StatefulWidget {
  const _DegreesSlider({
    super.key,
    required this.title,
    required this.value,
    required this.limits,
    required this.defaultValue,
    required this.onChanged,
  });

  final String title;
  final int value;
  final ({int min, int max}) limits;
  final int defaultValue;

  /// Called once the slider is let go on a new value.
  final Future<void> Function(int value) onChanged;

  @override
  State<_DegreesSlider> createState() => _DegreesSliderState();
}

class _DegreesSliderState extends State<_DegreesSlider> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final value = _dragging ?? widget.value.toDouble();
    String degrees(num v) => l10n.temperatureDegrees(v.round());

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(widget.title, style: text.bodyLarge)),
              Text(degrees(value), style: text.labelLarge),
            ],
          ),
          Text(l10n.wateringRuleDefault(degrees(widget.defaultValue)),
              style: text.bodySmall),
          Slider(
            value: value,
            min: widget.limits.min.toDouble(),
            max: widget.limits.max.toDouble(),
            divisions: widget.limits.max - widget.limits.min,
            label: degrees(value),
            semanticFormatterCallback: degrees,
            onChanged: (v) => setState(() => _dragging = v),
            onChangeEnd: (v) async {
              await widget.onChanged(v.round());
              if (mounted) setState(() => _dragging = null);
            },
          ),
        ],
      ),
    );
  }
}
