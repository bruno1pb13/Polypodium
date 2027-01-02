import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/features/plants/presentation/widgets/plant_detail/plant_entries_header.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final platform in [TargetPlatform.linux, TargetPlatform.android]) {
    testWidgets('the diary filter scrolls on a short screen (${platform.name})',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(700, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      debugDefaultTargetPlatformOverride = platform;

      await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(
          locale: Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: PlantEntriesHeader(plantId: 'p1')),
        ),
      ));
      await tester.tap(find.byIcon(Icons.filter_list));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final last = find.byType(CheckboxListTile, skipOffstage: false).last;
      await tester.scrollUntilVisible(find.textContaining('Floração'), 100,
          scrollable: find
              .descendant(
                  of: find.byType(ListView), matching: find.byType(Scrollable))
              .first);
      expect(last, findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
