import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/domain_exceptions.dart';
import 'package:polypodium/core/l10n/l10n.dart';
import 'package:polypodium/core/widgets/save_error.dart';
import 'package:polypodium/core/widgets/unsaved_changes_guard.dart';

class _Form extends StatefulWidget {
  const _Form({this.saving = false});
  final bool saving;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _ctrl = TextEditingController(text: 'a');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => UnsavedChangesGuard(
        hasChanges: () => _ctrl.text != 'a',
        listenable: _ctrl,
        saving: widget.saving,
        child: Scaffold(
          appBar: AppBar(),
          body: Column(children: [
            TextField(controller: _ctrl),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('save'),
            ),
            TextButton(
              onPressed: () =>
                  showSaveError(context, const SoilInUseException()),
              child: const Text('fail'),
            ),
          ]),
        ),
      );
}

void main() {
  Future<void> open(WidgetTester tester, {bool saving = false}) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => _Form(saving: saving))),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('leaves right away without changes', (tester) async {
    await open(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(_Form), findsNothing);
  });

  testWidgets('asks before discarding changes', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'b');
    await tester.pump();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Descartar alterações?'), findsOneWidget);
    await tester.tap(find.text('Continuar editando'));
    await tester.pumpAndSettle();
    expect(find.text('b'), findsOneWidget);

    // The system back button asks too.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.byType(_Form), findsNothing);
  });

  testWidgets('does not ask when the form closes itself', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'b');
    await tester.pump();
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();
    expect(find.text('Descartar alterações?'), findsNothing);
    expect(find.byType(_Form), findsNothing);
  });

  testWidgets('ignores going back while saving', (tester) async {
    await open(tester, saving: true);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Descartar alterações?'), findsNothing);
    expect(find.byType(_Form), findsOneWidget);
  });

  testWidgets('shows why saving failed', (tester) async {
    await open(tester);
    await tester.tap(find.text('fail'));
    await tester.pump();
    expect(
        find.text('Não foi possível salvar. '
            'Não é possível excluir um solo com plantas vinculadas.'),
        findsOneWidget);
  });
}
