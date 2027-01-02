import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/widgets/app_search_bar.dart';
import 'package:polypodium/core/widgets/unsaved_changes_guard.dart';
import 'package:polypodium/l10n/app_localizations.dart';

void main() {
  late int saves;

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
  }

  Future<void> pump(WidgetTester tester, Widget body) async {
    saves = 0;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: body),
    ));
  }

  Widget form({bool saving = false}) => UnsavedChangesGuard(
        hasChanges: () => false,
        saving: saving,
        onSave: () => saves++,
        child: const TextField(),
      );

  testWidgets('Ctrl+S saves the form, also while typing', (tester) async {
    await pump(tester, form());
    await press(tester, LogicalKeyboardKey.keyS);
    expect(saves, 1);

    await tester.tap(find.byType(TextField));
    await press(tester, LogicalKeyboardKey.keyS);
    expect(saves, 2);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    expect(saves, 2);
  });

  testWidgets('Ctrl+S waits for a save and for what is on top', (tester) async {
    await pump(tester, form(saving: true));
    await press(tester, LogicalKeyboardKey.keyS);
    expect(saves, 0);

    await pump(tester, form());
    showDialog<void>(
      context: tester.element(find.byType(TextField)),
      builder: (_) => const AlertDialog(title: Text('dialog')),
    );
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyS);
    expect(saves, 0);
  });

  testWidgets('a dialog over a nested navigator also holds Ctrl+S',
      (tester) async {
    await pump(
      tester,
      Navigator(
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => Material(child: form())),
      ),
    );
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyS);
    expect(saves, 1);

    showDialog<void>(
      context: tester.element(find.byType(TextField)),
      builder: (_) => const AlertDialog(title: Text('dialog')),
    );
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyS);
    expect(saves, 1);
  });

  testWidgets('Ctrl+F goes to the search field', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      AppSearchBar<int>(
          controller: controller, onChanged: (_) {}, hintText: 'Search'),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isFalse);
    await press(tester, LogicalKeyboardKey.keyF);
    expect(field.focusNode!.hasFocus, isTrue);
  });
}
