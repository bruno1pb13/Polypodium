import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../dashboard/presentation/widgets/dashboard_card.dart';
import '../../domain/temperature_alert.dart';
import '../providers/weather_providers.dart';

/// Dashboard card with the cold and heat expected outdoors in the next 48
/// hours. Takes no space, its bottom gap included, when there is none.
class TemperatureAlertCard extends ConsumerWidget {
  const TemperatureAlertCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(temperatureAlertsProvider).value ?? const [];
    if (alerts.isEmpty) return const SizedBox.shrink();
    final palette = dashboardPalette(context, ref);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DashboardCard(
        title: l10n.temperatureAlertTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final alert in alerts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        alert.kind == TemperatureAlertKind.cold
                            ? Icons.ac_unit
                            : Icons.thermostat,
                        size: 20,
                        color: alert.kind == TemperatureAlertKind.cold
                            ? palette.water
                            : const Color(0xFFE0701F),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _headline(l10n, alert),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: palette.ink,
                              ),
                            ),
                            Text(
                              alert.locations.map((l) => l.name).join(', '),
                              style: TextStyle(
                                  fontSize: 13, color: palette.inkSoft),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Text(
              l10n.temperatureAlertScope,
              style: TextStyle(fontSize: 12, color: palette.inkSoft),
            ),
          ],
        ),
      ),
    );
  }

  static String _headline(AppLocalizations l10n, TemperatureAlert alert) {
    final day = _dayLabel(l10n, alert.day);
    final degrees = alert.temperature.round();
    return alert.kind == TemperatureAlertKind.cold
        ? l10n.temperatureAlertCold(day, degrees)
        : l10n.temperatureAlertHeat(day, degrees);
  }

  static String _dayLabel(AppLocalizations l10n, DateTime day) {
    final now = DateTime.now();
    if (day == DateTime(now.year, now.month, now.day)) return l10n.agendaToday;
    if (day == DateTime(now.year, now.month, now.day + 1)) {
      return l10n.agendaTomorrow;
    }
    return toBeginningOfSentenceCase(
        DateFormat.EEEE(l10n.localeName).format(day));
  }
}
