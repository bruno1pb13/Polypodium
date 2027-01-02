import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/database/database_provider.dart';
import 'package:polypodium/core/links/app_link_handler.dart';
import 'package:polypodium/core/theme/app_theme.dart';
import 'package:polypodium/core/updates/update_controller.dart';
import 'package:polypodium/core/widgets/app_shell.dart';
import 'package:polypodium/core/widgets/more_screen.dart';
import 'package:polypodium/core/widgets/root_navigator.dart';
import 'package:polypodium/core/widgets/unsaved_changes_guard.dart';
import 'package:polypodium/features/activity/presentation/screens/activity_screen.dart';
import 'package:polypodium/features/agenda/presentation/screens/agenda_screen.dart';
import 'package:polypodium/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:polypodium/features/plants/presentation/screens/add_edit_plant_screen.dart';
import 'package:polypodium/features/plants/presentation/screens/home_screen.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/settings/presentation/screens/settings_screen.dart';
import 'package:polypodium/features/soils/presentation/screens/soils_list_screen.dart';
import 'package:polypodium/features/species/presentation/screens/species_list_screen.dart';
import 'package:polypodium/features/workspaces/data/workspace_repository.dart';
import 'package:polypodium/features/workspaces/presentation/screens/workspaces_screen.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/accessibility.dart';

const _phone = Size(400, 800);
const _desktop = Size(1100, 800);

class _Form extends StatefulWidget {
  const _Form();

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) => UnsavedChangesGuard(
        hasChanges: () => _ctrl.text.isNotEmpty,
        listenable: _ctrl,
        child: Scaffold(
          appBar: AppBar(title: const Text('formulário')),
          body: TextField(controller: _ctrl),
        ),
      );
}

void main() {
  late GlobalKey<NavigatorState> root;

  void resize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
  }

  Future<void> pump(WidgetTester tester, {Size size = _phone}) async {
    resize(tester, size);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'auto_sync_enabled': false});
    final prefs = await SharedPreferences.getInstance();
    await WorkspaceRepository(prefs).ensureBootstrapped();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      appVersionProvider.overrideWith((ref) async => '1.2.3'),
    ]);
    addTearDown(container.dispose);
    await container.read(sharedPreferencesProvider.future);
    root = container.read(rootNavigatorKeyProvider);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('pt'),
        navigatorKey: root,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AppShell(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Finder tab(String label) => find.descendant(
      of: find.byType(NavigationBar), matching: find.text(label));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The system's Back; false when it would leave the app.
  Future<bool> back(WidgetTester tester) async {
    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    return handled;
  }

  Future<void> openForm(WidgetTester tester, [String text = 'rascunho']) async {
    AppShell.contentNavigator(root.currentState!)
        .push(MaterialPageRoute<void>(builder: (_) => const _Form()));
    await tester.pumpAndSettle();
    if (text.isNotEmpty) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle();
    }
  }

  group('phone', () {
    testWidgets('each tab opens its screen and "Mais" the rest',
        (tester) async {
      await pump(tester);
      expect(find.byType(DashboardScreen), findsOneWidget);
      await tap(tester, tab('Plantas'));
      expect(find.byType(HomeScreen), findsOneWidget);
      await tap(tester, tab('Agenda'));
      expect(find.byType(AgendaScreen), findsOneWidget);
      await tap(tester, tab('Mais'));
      expect(find.byType(MoreScreen), findsOneWidget);
      expect(find.text('Cadastros'), findsOneWidget);
      expect(find.text('Polypodium v1.2.3'), findsOneWidget);

      await tap(tester, find.text('Solos'));
      expect(find.byType(SoilsListScreen), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      // A floating button stays above the bar.
      expect(
          tester.getBottomLeft(find.byType(FloatingActionButton)).dy,
          lessThanOrEqualTo(
              tester.getTopLeft(find.byType(NavigationBar)).dy));
    });

    testWidgets('a tab keeps what was open; tapping it again goes to its root',
        (tester) async {
      await pump(tester);
      await tap(tester, tab('Plantas'));
      await openForm(tester);
      await tap(tester, tab('Agenda'));
      expect(find.byType(_Form), findsNothing);
      await tap(tester, tab('Plantas'));
      expect(find.text('rascunho'), findsOneWidget);

      await tap(tester, tab('Plantas'));
      expect(find.byType(AlertDialog), findsOneWidget);
      await tap(tester, find.text('Continuar editando'));
      expect(find.text('rascunho'), findsOneWidget);
      await tap(tester, tab('Plantas'));
      await tap(tester, find.text('Descartar'));
      expect(find.byType(_Form, skipOffstage: false), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Back: inner screen, tab root, home, out', (tester) async {
      await pump(tester);
      await tap(tester, tab('Mais'));
      await tap(tester, find.text('Atividade'));
      expect(find.byType(ActivityScreen), findsOneWidget);

      expect(await back(tester), isTrue);
      expect(find.byType(MoreScreen), findsOneWidget);
      expect(await back(tester), isTrue);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(await back(tester), isFalse);
    });

    testWidgets('the bar makes room for the keyboard', (tester) async {
      await pump(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('is accessible, also with large text', (tester) async {
      setTextScale(tester, 2);
      await pump(tester);
      await tap(tester, tab('Mais'));
      await expectTapTargetGuidelines(tester);
      await paintBackground(tester);
      await expectReadableText(tester);
    });
  });

  testWidgets('"+" goes straight to the new plant in an empty garden',
      (tester) async {
    await pump(tester);
    await tap(tester, find.byType(FloatingActionButton));
    expect(find.byType(AddEditPlantScreen), findsOneWidget);
  });

  group('from outside', () {
    void link(String uri) =>
        AppLinkHandler(root, (_) async => null, (_) async => null)
            .handle(Uri.parse(uri));

    testWidgets('the agenda link selects the agenda tab', (tester) async {
      await pump(tester);
      link('polypodium://agenda');
      await tester.pumpAndSettle();
      expect(find.byType(AgendaScreen), findsOneWidget);
      expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          2);
    });

    testWidgets('with something over the shell it opens above it',
        (tester) async {
      await pump(tester);
      root.currentState!.push(MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('por cima'))));
      await tester.pumpAndSettle();
      link('polypodium://agenda');
      await tester.pumpAndSettle();
      expect(find.byType(AgendaScreen), findsOneWidget);
      await back(tester);
      expect(find.text('por cima'), findsOneWidget);
    });
  });

  group('wide', () {
    testWidgets('the sidebar lists every section, without arrows back',
        (tester) async {
      await pump(tester, size: _desktop);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Cadastros'), findsOneWidget);
      await tap(tester, find.text('Espécies'));
      expect(find.byType(SpeciesListScreen), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      await tap(tester, find.text('Configurações'));
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(SpeciesListScreen, skipOffstage: false), findsNothing);

      expect(await back(tester), isTrue);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(await back(tester), isFalse);
    });

    testWidgets('Back closes a screen open inside a section', (tester) async {
      await pump(tester, size: _desktop);
      await tap(tester, find.text('Solos'));
      await openForm(tester, '');
      expect(await back(tester), isTrue);
      expect(find.byType(SoilsListScreen), findsOneWidget);
    });

    testWidgets('changing section asks about an unsaved form', (tester) async {
      await pump(tester, size: _desktop);
      await tap(tester, find.text('Solos'));
      await openForm(tester);
      await tap(tester, find.text('Agenda'));
      await tap(tester, find.text('Continuar editando'));
      expect(find.text('rascunho'), findsOneWidget);

      await tap(tester, find.text('Agenda'));
      await tap(tester, find.text('Descartar'));
      expect(find.byType(AgendaScreen), findsOneWidget);
      await tap(tester, find.text('Solos'));
      expect(find.byType(SoilsListScreen), findsOneWidget);
      expect(find.byType(_Form), findsNothing);
    });

    testWidgets('"Gerenciar" opens beside the sidebar, once', (tester) async {
      await pump(tester, size: _desktop);
      WorkspacesScreen.open(root.currentState!);
      await tester.pumpAndSettle();
      WorkspacesScreen.open(root.currentState!);
      await tester.pumpAndSettle();
      expect(find.byType(WorkspacesScreen), findsOneWidget);
      expect(find.text('Cadastros'), findsOneWidget);
      await back(tester);
      expect(find.byType(DashboardScreen), findsOneWidget);
    });
  });

  testWidgets('crossing the breakpoint keeps the screen and its form',
      (tester) async {
    await pump(tester);
    await tap(tester, tab('Mais'));
    await tap(tester, find.text('Solos'));
    await openForm(tester);

    resize(tester, _desktop);
    await tester.pumpAndSettle();
    expect(find.text('rascunho'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    resize(tester, _phone);
    await tester.pumpAndSettle();
    expect(find.text('rascunho'), findsOneWidget);

    await back(tester);
    await tap(tester, find.text('Descartar'));
    expect(find.byType(SoilsListScreen), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    resize(tester, _desktop);
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsNothing);
  });
}
