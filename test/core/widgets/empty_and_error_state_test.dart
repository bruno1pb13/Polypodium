import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/widgets/empty_state.dart';
import 'package:polypodium/core/widgets/error_state.dart';
import 'package:polypodium/l10n/app_localizations.dart';

import '../../helpers/accessibility.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child,
      {ThemeData? theme}) async {
    tester.view.physicalSize = const Size(360, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: theme,
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('an error is explained and can be tried again', (tester) async {
    var retries = 0;
    await pump(
        tester,
        ErrorState(
            error: const SocketException('errno 7'), onRetry: () => retries++));

    expect(find.textContaining('errno'), findsNothing);
    await tester.tap(find.text('Tentar de novo'));
    expect(retries, 1);
  });

  for (final (name, theme) in appThemes) {
    testWidgets('fit a small screen with large text in the $name theme',
        (tester) async {
      setTextScale(tester, 2);
      for (final state in [
        EmptyState(
          icon: Icons.eco_outlined,
          title: 'Nenhuma planta cadastrada',
          message: 'Cadastre suas plantas para ser lembrado das regas e '
              'guardar a história de cada uma.',
          actionLabel: 'Adicionar planta',
          onAction: () {},
        ),
        ErrorState(error: StateError('disk full'), onRetry: () {}),
      ]) {
        await pump(tester, state, theme: theme);
        expect(tester.takeException(), isNull);
        await expectReadableText(tester);
        await expectTapTargetGuidelines(tester);
      }
    });
  }
}
