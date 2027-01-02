import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/links/app_link_handler.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/pots/domain/pot_model.dart';
import 'package:polypodium/l10n/app_localizations.dart';

PlantModel _plant(String id, {DateTime? deletedAt}) => PlantModel(
      id: id,
      speciesId: 's',
      nickname: 'Samambaia',
      soilId: 'soil',
      acquisitionDate: DateTime(2024),
      createdAt: DateTime(2024),
      deletedAt: deletedAt,
    );

void main() {
  final plants = {
    'p1': _plant('p1'),
    'gone': _plant('gone', deletedAt: DateTime(2025)),
  };
  Future<PlantModel?> findPlant(String id) async => plants[id];
  Widget plantScreen(String id) => Scaffold(body: Text('plant $id'));

  final pots = {
    'v1': PotModel(id: 'v1', name: 'Jardineira', createdAt: DateTime(2024)),
    'gone': PotModel(
        id: 'gone',
        name: 'Quebrado',
        createdAt: DateTime(2024),
        deletedAt: DateTime(2025)),
  };
  Future<PotModel?> findPot(String id) async => pots[id];
  Widget potScreen(String id) => Scaffold(body: Text('pot $id'));

  late GlobalKey<NavigatorState> navigatorKey;

  Future<void> pump(WidgetTester tester) async {
    navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigatorKey,
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: Text('home')),
    ));
  }

  group('openScannedLabel', () {
    Future<void> scan(WidgetTester tester, String code) async {
      await openScannedLabel(navigatorKey.currentState!, code, findPlant, findPot,
          plantScreen: plantScreen, potScreen: potScreen);
      await tester.pumpAndSettle();
    }

    testWidgets('opens a plant of the active workspace', (tester) async {
      await pump(tester);
      await scan(tester, 'polypodium://plant/p1');
      expect(find.text('plant p1'), findsOneWidget);
    });

    testWidgets('also reads the widget form of the link', (tester) async {
      await pump(tester);
      await scan(tester, 'polypodium://plant?id=p1');
      expect(find.text('plant p1'), findsOneWidget);
    });

    testWidgets('opens a pot, or says it is not here', (tester) async {
      await pump(tester);
      for (final id in ['elsewhere', 'gone']) {
        await scan(tester, 'polypodium://pot/$id');
        expect(find.text('Vaso não encontrado neste espaço'), findsOneWidget);
      }
      await scan(tester, 'polypodium://pot/v1');
      expect(find.text('pot v1'), findsOneWidget);
    });

    testWidgets('says when the plant is not in this workspace', (tester) async {
      await pump(tester);
      await scan(tester, 'polypodium://plant/elsewhere');
      expect(find.text('home'), findsOneWidget);
      expect(find.text('Planta não encontrada neste espaço'), findsOneWidget);

      await scan(tester, 'polypodium://plant/gone');
      expect(find.text('Planta não encontrada neste espaço'), findsOneWidget);
      expect(find.textContaining('plant '), findsNothing);
    });

    testWidgets('rejects codes that are not plant labels', (tester) async {
      await pump(tester);
      for (final code in [
        'https://example.com',
        'polypodium://agenda',
        'polypodium://water?id=p1',
        'just text',
      ]) {
        await scan(tester, code);
        expect(find.text('Este código não é uma etiqueta do Polypodium'),
            findsOneWidget,
            reason: code);
      }
      expect(find.textContaining('plant '), findsNothing);
    });
  });

  group('AppLinkHandler', () {
    testWidgets('opens the plant of an incoming link', (tester) async {
      await pump(tester);
      AppLinkHandler(navigatorKey, findPlant, findPot,
              plantScreen: plantScreen, potScreen: potScreen)
          .handle(Uri.parse('polypodium://plant/p1'));
      await tester.pumpAndSettle();
      expect(find.text('plant p1'), findsOneWidget);
    });

    testWidgets('opens the pot of an incoming link', (tester) async {
      await pump(tester);
      AppLinkHandler(navigatorKey, findPlant, findPot,
              plantScreen: plantScreen, potScreen: potScreen)
          .handle(Uri.parse('polypodium://pot/v1'));
      await tester.pumpAndSettle();
      expect(find.text('pot v1'), findsOneWidget);
    });

    testWidgets('reports a plant that is not here', (tester) async {
      await pump(tester);
      AppLinkHandler(navigatorKey, findPlant, findPot,
              plantScreen: plantScreen, potScreen: potScreen)
          .handle(Uri.parse('polypodium://plant/elsewhere'));
      await tester.pumpAndSettle();
      expect(find.text('Planta não encontrada neste espaço'), findsOneWidget);
    });

    testWidgets('ignores background and foreign links', (tester) async {
      await pump(tester);
      final handler =
          AppLinkHandler(navigatorKey, findPlant, findPot,
              plantScreen: plantScreen, potScreen: potScreen);
      handler.handle(Uri.parse('polypodium://water?id=p1'));
      handler.handle(Uri.parse('polypodium://refresh'));
      handler.handle(Uri.parse('https://example.com/plant/p1'));
      handler.handle(null);
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('waits for the navigator when the link launched the app',
        (tester) async {
      navigatorKey = GlobalKey<NavigatorState>();
      AppLinkHandler(navigatorKey, findPlant, findPot,
              plantScreen: plantScreen, potScreen: potScreen)
          .handle(Uri.parse('polypodium://plant/p1'));
      await tester.pumpWidget(MaterialApp(
        navigatorKey: navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Text('home')),
      ));
      await tester.pumpAndSettle();
      expect(find.text('plant p1'), findsOneWidget);
    });
  });
}
