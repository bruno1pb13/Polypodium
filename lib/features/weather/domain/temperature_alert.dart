import '../../locations/domain/location_model.dart';
import 'location_weather.dart';

/// When the dashboard warns about cold and heat outdoors: a preference of
/// this device, in °C.
class TemperatureAlertSettings {
  const TemperatureAlertSettings({
    this.enabled = true,
    this.coldAt = defaultColdAt,
    this.heatAt = defaultHeatAt,
  });

  static const defaultColdAt = 5;
  static const defaultHeatAt = 35;
  static const coldLimits = (min: -5, max: 15);
  static const heatLimits = (min: 25, max: 45);

  /// Only has effect while there is a forecast at all, so nothing is shown
  /// until the weather analysis is on.
  final bool enabled;

  /// Warns when the day's minimum is this or lower.
  final int coldAt;

  /// Warns when the day's maximum is this or higher.
  final int heatAt;

  TemperatureAlertSettings copyWith({bool? enabled, int? coldAt, int? heatAt}) =>
      TemperatureAlertSettings(
        enabled: enabled ?? this.enabled,
        coldAt: coldAt ?? this.coldAt,
        heatAt: heatAt ?? this.heatAt,
      );
}

enum TemperatureAlertKind { cold, heat }

/// Cold or heat expected on [day] at [locations].
class TemperatureAlert {
  const TemperatureAlert({
    required this.kind,
    required this.day,
    required this.temperature,
    required this.locations,
  });

  final TemperatureAlertKind kind;
  final DateTime day;

  /// The most extreme value among [locations].
  final double temperature;
  final List<LocationModel> locations;
}

/// Locations the alerts cover: the ones marked as exposed to rain, which is
/// how the app knows a place is outdoors, with coordinates for a forecast.
bool isCoveredByTemperatureAlerts(LocationModel location) =>
    location.exposedToRain &&
    location.latitude != null &&
    location.longitude != null;

/// The cold and heat of the next 48 hours, by day and then cold first.
///
/// The forecast only has each day's extremes, not their times: the minimum
/// is taken to come around dawn and the maximum in mid-afternoon. That
/// decides whether the day after tomorrow is still within 48 hours, and
/// drops today's maximum in the evening. Today's minimum always counts,
/// since a cold front can bring it at night.
List<TemperatureAlert> temperatureAlertsFor({
  required Iterable<(LocationModel, LocationWeather)> forecasts,
  required TemperatureAlertSettings settings,
  required DateTime now,
}) {
  if (!settings.enabled) return const [];
  final alerts = <TemperatureAlert>[];
  for (var offset = 0; offset <= 2; offset++) {
    final day = DateTime(now.year, now.month, now.day + offset);
    final key = DailyWeather.dateKey(day);
    for (final kind in TemperatureAlertKind.values) {
      final cold = kind == TemperatureAlertKind.cold;
      if (offset == 2 && now.hour < (cold ? _dawnHour : _hottestHour)) continue;
      if (offset == 0 && !cold && now.hour >= _eveningHour) continue;

      double? worst;
      final locations = <LocationModel>[];
      for (final (location, weather) in forecasts) {
        for (final d in weather.daily) {
          if (d.date != key) continue;
          final value = cold ? d.temperatureMin : d.temperatureMax;
          if (value == null) continue;
          if (cold ? value > settings.coldAt : value < settings.heatAt) {
            continue;
          }
          locations.add(location);
          if (worst == null || (cold ? value < worst : value > worst)) {
            worst = value;
          }
        }
      }
      if (worst == null) continue;
      alerts.add(TemperatureAlert(
        kind: kind,
        day: day,
        temperature: worst,
        locations: locations
          ..sort((a, b) =>
              a.name.toLowerCase().compareTo(b.name.toLowerCase())),
      ));
    }
  }
  return alerts;
}

const _dawnHour = 6;
const _hottestHour = 15;
const _eveningHour = 18;
