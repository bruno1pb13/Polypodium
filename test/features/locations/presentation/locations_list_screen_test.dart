import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/location/location_provider.dart';
import 'package:polypodium/core/location/location_service.dart';
import 'package:polypodium/core/sync/sync_providers.dart';
import 'package:polypodium/features/locations/domain/location_model.dart';
import 'package:polypodium/features/locations/presentation/providers/locations_providers.dart';
import 'package:polypodium/features/locations/presentation/screens/add_edit_location_screen.dart';
import 'package:polypodium/features/locations/presentation/screens/locations_list_screen.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/weather/domain/location_weather.dart';
import 'package:polypodium/features/weather/domain/season.dart';
import 'package:polypodium/features/weather/presentation/providers/weather_providers.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:polypodium/l10n/app_localizations.dart';

class _FakeTransparencyNotifier extends TransparencyEnabledNotifier {
  @override
  bool build() => true;
}

class _FakeLocationsNotifier extends LocationsNotifier {
  _FakeLocationsNotifier(this.locations, this.saved, this.deleted);
  final List<LocationModel> locations;
  final List<LocationModel> saved;
  final List<String> deleted;

  @override
  Stream<List<LocationModel>> build() => Stream.value(locations);

  @override
  Future<void> save(LocationModel location) async => saved.add(location);

  @override
  Future<void> delete(String locationId) async => deleted.add(locationId);
}

class _FakeWeatherEnabledNotifier extends LocalWeatherEnabledNotifier {
  _FakeWeatherEnabledNotifier(this.changes);
  final List<bool> changes;

  @override
  bool build() => false;

  @override
  Future<void> setEnabled(bool enabled) async => changes.add(enabled);
}

class _FakeLocationService implements ILocationService {
  @override
  Future<DeviceCoordinates> getCurrentPosition() async =>
      const DeviceCoordinates(latitude: -23.5505, longitude: -46.6333);
}

void main() {
  final locations = [
    LocationModel(
      id: 'l1',
      name: 'Varanda',
      description: 'Sol da manhã',
      createdAt: DateTime(2024, 1, 1),
    ),
    LocationModel(id: 'l2', name: 'Sala', createdAt: DateTime(2024, 1, 2)),
  ];

  late List<LocationModel> saved;
  late List<String> deleted;
  late List<bool> weatherChanges;

  Future<void> pump(WidgetTester tester, List<LocationModel> locations,
      {Map<String, LocationWeather?> weather = const {},
      Workspace? workspace}) async {
    // Phone width: one column, so the order reads top to bottom.
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    saved = [];
    deleted = [];
    weatherChanges = [];
    await tester.pumpWidget(ProviderScope(
      overrides: [
        transparencyEnabledNotifierProvider
            .overrideWith(_FakeTransparencyNotifier.new),
        locationsNotifierProvider.overrideWith(
            () => _FakeLocationsNotifier(locations, saved, deleted)),
        pushCursorToServerProvider.overrideWith((ref) async => null),
        activeWorkspaceProvider
            .overrideWithValue(workspace ?? Workspace.newLocal()),
        localWeatherEnabledNotifierProvider
            .overrideWith(() => _FakeWeatherEnabledNotifier(weatherChanges)),
        locationServiceProvider.overrideWithValue(_FakeLocationService()),
        locationWeatherProvider
            .overrideWith((ref, id) async => weather[id]),
      ],
      child: const MaterialApp(
        locale: Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LocationsListScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    // Past the search debounce.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('lists the locations by name and searches them', (tester) async {
    await pump(tester, locations);

    expect(find.text('Varanda'), findsOneWidget);
    expect(find.text('Sol da manhã'), findsOneWidget);
    expect(find.text('Sala'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Sala')).dy,
        lessThan(tester.getTopLeft(find.text('Varanda')).dy));

    await search(tester, 'varan');
    expect(find.text('Varanda'), findsOneWidget);
    expect(find.text('Sala'), findsNothing);

    await search(tester, 'quintal');
    expect(find.text('Nenhuma localização encontrada'), findsOneWidget);
  });

  testWidgets('shows the empty state without locations', (tester) async {
    await pump(tester, []);
    expect(find.text('Nenhuma localização cadastrada'), findsOneWidget);
  });

  testWidgets('creates a location with the device coordinates', (tester) async {
    await pump(tester, locations);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Nova localização'), findsOneWidget);

    await tester.enterText(field('Latitude'), '91');
    await tester.tap(find.text('Adicionar localização'));
    await tester.pumpAndSettle();
    expect(find.text('Campo obrigatório'), findsOneWidget);
    expect(find.text('Fora do intervalo [-90.0, 90.0]'), findsOneWidget);
    expect(saved, isEmpty);

    await tester.enterText(field('Nome *'), ' Quintal ');
    await tester.enterText(field('Descrição'), 'Meia-sombra');
    await tester.tap(find.text('Usar localização atual'));
    await tester.pumpAndSettle();
    expect(find.text('-23.550500'), findsOneWidget);
    expect(find.text('-46.633300'), findsOneWidget);

    await tester.tap(find.text('Adicionar localização'));
    await tester.pumpAndSettle();

    final location = saved.single;
    expect(location.name, 'Quintal');
    expect(location.description, 'Meia-sombra');
    expect(location.latitude, -23.5505);
    expect(location.longitude, -46.6333);
    expect(find.byType(AddEditLocationScreen), findsNothing);
  });

  testWidgets('offers the weather analysis with the first coordinates',
      (tester) async {
    await pump(tester, []);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(field('Nome *'), 'Varanda');
    expect(find.text('Ajustar a rega pelo clima'), findsNothing);
    await tester.tap(find.text('Usar localização atual'));
    await tester.pumpAndSettle();

    // Says what is sent before agreeing, and waits for the save.
    await tester.tap(find.text('Ajustar a rega pelo clima'));
    await tester.pumpAndSettle();
    expect(find.textContaining('endereço IP'), findsOneWidget);
    await tester.tap(find.text('Ligar e enviar'));
    await tester.pumpAndSettle();
    expect(weatherChanges, isEmpty);

    await tester.tap(find.text('Adicionar localização'));
    await tester.pumpAndSettle();
    expect(saved, hasLength(1));
    expect(weatherChanges, [true]);
  });

  testWidgets('does not offer the weather analysis in a server workspace',
      (tester) async {
    await pump(tester, [],
        workspace: Workspace(
          id: 'w1',
          name: 'Servidor',
          type: WorkspaceType.remote,
          createdAt: DateTime(2024, 1, 1),
        ));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Usar localização atual'));
    await tester.pumpAndSettle();
    expect(find.text('Ajustar a rega pelo clima'), findsNothing);
  });

  testWidgets('the location itself shows its forecast', (tester) async {
    await pump(tester, [
      LocationModel(
        id: 'l3',
        name: 'Quintal',
        latitude: -23.5,
        longitude: -46.6,
        createdAt: DateTime(2024, 1, 3),
      ),
    ], weather: {
      'l3': LocationWeather(daily: [
        DailyWeather(
          date: DailyWeather.dateKey(DateTime.now()),
          weatherCode: 0,
          temperatureMax: 27,
          temperatureMin: 18,
        ),
      ]),
    });
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(AddEditLocationScreen), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(AddEditLocationScreen),
            matching: find.text('Hoje 27°/18°')),
        findsOneWidget);
  });

  testWidgets('leaving an edited location asks first', (tester) async {
    await pump(tester, locations);
    await tester.tap(find.byIcon(Icons.edit_outlined).last);
    await tester.pumpAndSettle();
    await tester.enterText(field('Nome *'), 'Outro');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Descartar alterações?'), findsOneWidget);
  });

  testWidgets('edits a location from its edit button', (tester) async {
    await pump(tester, locations);

    await tester.tap(find.byIcon(Icons.edit_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('Editar localização'), findsOneWidget);

    await tester.enterText(field('Nome *'), 'Varanda dos fundos');
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();

    final location = saved.single;
    expect(location.id, 'l1');
    expect(location.name, 'Varanda dos fundos');
    expect(location.description, 'Sol da manhã');
    expect(location.createdAt, DateTime(2024, 1, 1));
  });

  testWidgets('deletes a location after confirming', (tester) async {
    await pump(tester, locations);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    expect(find.text('Deletar localização?'), findsOneWidget);
    await tester.tap(find.text('Deletar'));
    await tester.pumpAndSettle();
    expect(deleted, ['l2']);
  });

  testWidgets('shows the season and the server forecast for located places',
      (tester) async {
    final today = DateTime.now();
    String day(int offset) =>
        DailyWeather.dateKey(today.add(Duration(days: offset)));
    await pump(tester, [
      ...locations,
      LocationModel(
        id: 'l3',
        name: 'Horta',
        latitude: -23.55,
        longitude: -46.63,
        createdAt: DateTime(2024, 1, 3),
      ),
      LocationModel(
        id: 'l4',
        name: 'Estufa',
        latitude: 48.85,
        longitude: 2.35,
        createdAt: DateTime(2024, 1, 4),
      ),
    ], weather: {
      'l3': LocationWeather(daily: [
        DailyWeather(date: day(-1), temperatureMax: 30, temperatureMin: 20),
        DailyWeather(
          date: day(0),
          weatherCode: 61,
          temperatureMax: 24.4,
          temperatureMin: 16.2,
          precipitationProbabilityMax: 70,
          precipitationSum: 4.25,
        ),
        DailyWeather(date: day(1), weatherCode: 0, temperatureMax: 27),
        DailyWeather(date: day(2), weatherCode: 3),
        DailyWeather(date: day(3), weatherCode: 3),
        DailyWeather(date: day(4), weatherCode: 3),
      ]),
    });

    const names = {
      Season.spring: 'Primavera',
      Season.summer: 'Verão',
      Season.autumn: 'Outono',
      Season.winter: 'Inverno',
    };
    // Opposite hemispheres are in opposite seasons.
    final south = seasonAt(today, -23.55);
    final north = seasonAt(today, 48.85);
    expect(find.textContaining('${names[south.current]} · '), findsOneWidget);
    expect(find.textContaining('${names[north.current]} · '), findsOneWidget);
    expect(find.textContaining(names[south.next]!.toLowerCase()),
        findsOneWidget);

    expect(find.text('Hoje 24°/16°'), findsOneWidget);
    expect(find.text('70% · 4,3 mm'), findsOneWidget);
    expect(find.textContaining('27°/–'), findsOneWidget);
    // Yesterday is not shown, and only three upcoming days are.
    expect(find.textContaining('30°/20°'), findsNothing);
    expect(find.byIcon(Icons.cloud_outlined), findsNWidgets(2));

    // Without coordinates there is neither season nor forecast.
    expect(find.textContaining('Hoje'), findsOneWidget);
  });
}
