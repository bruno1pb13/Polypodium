import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/features/locations/domain/location_model.dart';
import 'package:polypodium/features/locations/presentation/providers/locations_providers.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/settings/presentation/widgets/temperature_alert_settings.dart';
import 'package:polypodium/features/weather/data/weather_client.dart';
import 'package:polypodium/features/weather/domain/location_weather.dart';
import 'package:polypodium/features/weather/domain/temperature_alert.dart';
import 'package:polypodium/features/weather/presentation/providers/weather_providers.dart';
import 'package:polypodium/features/weather/presentation/widgets/temperature_alert_card.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLocations extends LocationsNotifier {
  _FakeLocations(this.locations);
  final List<LocationModel> locations;

  @override
  Stream<List<LocationModel>> build() => Stream.value(locations);
}

class _RecordingWeatherClient implements WeatherClient {
  _RecordingWeatherClient(this.weather);
  final LocationWeather? weather;
  final asked = <String>[];

  @override
  Future<LocationWeather?> forLocation({
    required String serverUrl,
    required String token,
    required String? gardenId,
    required String locationId,
  }) async {
    asked.add('$serverUrl $locationId');
    return weather;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

LocationModel _location(String name,
        {bool outdoors = true, double? latitude = -23}) =>
    LocationModel(
      id: name,
      name: name,
      latitude: latitude,
      longitude: latitude == null ? null : -46,
      exposedToRain: outdoors,
      createdAt: DateTime(2024),
    );

LocationWeather _weather(DateTime today, List<(double?, double?)> minMax) =>
    LocationWeather(daily: [
      for (final (i, (min, max)) in minMax.indexed)
        DailyWeather(
          date: DailyWeather.dateKey(
              DateTime(today.year, today.month, today.day + i)),
          temperatureMin: min,
          temperatureMax: max,
        ),
    ]);

void main() {
  group('temperatureAlertsFor', () {
    final morning = DateTime(2026, 7, 10, 9);

    List<(TemperatureAlertKind, int, double)> alerts(
      List<(double?, double?)> minMax, {
      DateTime? now,
      TemperatureAlertSettings settings = const TemperatureAlertSettings(),
    }) =>
        [
          for (final a in temperatureAlertsFor(
            forecasts: [
              (_location('Quintal'), _weather(now ?? morning, minMax))
            ],
            settings: settings,
            now: now ?? morning,
          ))
            (a.kind, a.day.day, a.temperature),
        ];

    test('warns at the limits, not before them', () {
      expect(
          alerts([(5.1, 34.9), (5, 20), (10, 35)], now: DateTime(2026, 7, 10, 16)),
          [
            (TemperatureAlertKind.cold, 11, 5.0),
            (TemperatureAlertKind.heat, 12, 35.0),
          ]);
    });

    test('covers 48 hours from now', () {
      final everyDay = [for (var i = 0; i < 5; i++) (0.0, 40.0)];
      expect(
          [for (final (kind, day, _) in alerts(everyDay, now: DateTime(2026, 7, 10, 3))) (kind, day)],
          [
            (TemperatureAlertKind.cold, 10),
            (TemperatureAlertKind.heat, 10),
            (TemperatureAlertKind.cold, 11),
            (TemperatureAlertKind.heat, 11),
          ]);
      expect(
          [for (final (kind, day, _) in alerts(everyDay, now: DateTime(2026, 7, 10, 21))) (kind, day)],
          [
            (TemperatureAlertKind.cold, 10),
            (TemperatureAlertKind.cold, 11),
            (TemperatureAlertKind.heat, 11),
            (TemperatureAlertKind.cold, 12),
            (TemperatureAlertKind.heat, 12),
          ]);
    });

    test('follows the chosen limits and the switch', () {
      const day = [(8.0, 31.0)];
      expect(alerts(day), isEmpty);
      const tighter = TemperatureAlertSettings(coldAt: 10, heatAt: 30);
      expect(alerts(day, settings: tighter), hasLength(2));
      expect(alerts(day, settings: tighter.copyWith(enabled: false)), isEmpty);
    });

    test('groups the locations of a day under its worst value', () {
      final result = temperatureAlertsFor(
        forecasts: [
          (_location('Varanda'), _weather(morning, [(4, null)])),
          (_location('horta'), _weather(morning, [(-1, null)])),
          (_location('Sítio'), _weather(morning, [(12, null)])),
        ],
        settings: const TemperatureAlertSettings(),
        now: morning,
      );
      expect(result.single.temperature, -1);
      expect(result.single.locations.map((l) => l.name), ['horta', 'Varanda']);
    });
  });

  group('temperatureAlertsProvider', () {
    final freezing = _weather(DateTime.now(), [(0, 10), (0, 10), (0, 10)]);
    final remote = Workspace(
      id: 'r',
      name: 'Servidor',
      type: WorkspaceType.remote,
      serverUrl: 'https://example.test',
      token: 't',
      createdAt: DateTime(2026),
    );

    Future<(List<TemperatureAlert>, _RecordingWeatherClient)> read(
      Workspace workspace, {
      bool localWeather = false,
      bool serverWeather = false,
      List<LocationModel>? locations,
    }) async {
      SharedPreferences.setMockInitialValues(
          {'local_weather_enabled': localWeather});
      final client = _RecordingWeatherClient(freezing);
      final c = ProviderContainer(overrides: [
        activeWorkspaceProvider.overrideWithValue(workspace),
        serverWeatherEnabledProvider.overrideWith((ref) async => serverWeather),
        weatherClientProvider.overrideWithValue(client),
        locationsNotifierProvider.overrideWith(
            () => _FakeLocations(locations ?? [_location('Quintal')])),
        if (workspace.type == WorkspaceType.local)
          locationWeatherProvider.overrideWith((ref, id) async => freezing),
      ]);
      addTearDown(c.dispose);
      await c.read(sharedPreferencesProvider.future);
      final subscription = c.listen(temperatureAlertsProvider, (_, __) {});
      addTearDown(subscription.close);
      return (await c.read(temperatureAlertsProvider.future), client);
    }

    test('is silent in the local workspace until the weather is on', () async {
      final local = Workspace.newLocal();
      expect((await read(local)).$1, isEmpty);
      expect((await read(local, localWeather: true)).$1, isNotEmpty);
    });

    test('takes a garden with a server only from that server', () async {
      final (alerts, client) = await read(remote, serverWeather: true);
      expect(alerts, isNotEmpty);
      expect(client.asked, ['https://example.test Quintal']);
    });

    test('shows nothing when the server has the weather off, whatever this '
        'device has on', () async {
      final (alerts, client) = await read(remote, localWeather: true);
      expect(alerts, isEmpty);
      expect(client.asked, isEmpty);
    });

    test('leaves out indoor locations and ones without coordinates', () async {
      final (alerts, client) = await read(remote, serverWeather: true, locations: [
        _location('Sala', outdoors: false),
        _location('Calçada', latitude: null),
      ]);
      expect(alerts, isEmpty);
      expect(client.asked, isEmpty);
    });
  });

  Future<void> pump(WidgetTester tester, Widget child,
      {List<TemperatureAlert> alerts = const [], double scale = 1}) async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer(overrides: [
      temperatureAlertsProvider.overrideWith((ref) async => alerts),
    ]);
    addTearDown(c.dispose);
    await c.read(sharedPreferencesProvider.future);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('the card lists the day, the temperature and the locations',
      (tester) async {
    final now = DateTime.now();
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(
      tester,
      const TemperatureAlertCard(),
      scale: 2,
      alerts: [
        TemperatureAlert(
          kind: TemperatureAlertKind.cold,
          day: DateTime(now.year, now.month, now.day + 1),
          temperature: 2.6,
          locations: [_location('Horta'), _location('Varanda')],
        ),
      ],
    );
    expect(find.text('Amanhã: mínima de 3 °C'), findsOneWidget);
    expect(find.text('Horta, Varanda'), findsOneWidget);
    expect(find.textContaining('expostos à chuva'), findsOneWidget);
  });

  testWidgets('the card takes no space without alerts', (tester) async {
    await pump(tester, const TemperatureAlertCard());
    expect(tester.getSize(find.byType(TemperatureAlertCard)).height, 0);
  });

  testWidgets('the settings persist', (tester) async {
    await pump(tester, const TemperatureAlertSettingsSection());
    final prefs = await SharedPreferences.getInstance();

    final cold = find.descendant(
        of: find.byKey(const ValueKey('temperature-alert-cold')),
        matching: find.byType(Slider));
    await tester.drag(cold, const Offset(1000, 0));
    await tester.pumpAndSettle();
    expect(prefs.getInt('temperature_alert_cold'), 15);

    await tester.tap(find.byKey(const ValueKey('temperature-alerts-switch')));
    await tester.pumpAndSettle();
    expect(prefs.getBool('temperature_alerts_enabled'), isFalse);
    expect(find.byType(Slider), findsNothing);
  });
}
