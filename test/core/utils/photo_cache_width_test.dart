import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/widgets/glass_card.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';
import 'package:polypodium/features/entries/presentation/widgets/entry_timeline_item.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/l10n/app_localizations.dart';

class _Transparency extends TransparencyEnabledNotifier {
  _Transparency(this.enabled);
  final bool enabled;

  @override
  bool build() => enabled;
}

void main() {
  Future<void> pump(WidgetTester tester, Widget child,
      {bool transparent = true}) async {
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        transparencyEnabledNotifierProvider
            .overrideWith(() => _Transparency(transparent)),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    ));
  }

  testWidgets('diary photos are decoded at the size shown', (tester) async {
    await pump(
      tester,
      EntryTimelineItem(
        entry: EntryModel(
          id: 'e1',
          plantId: 'p1',
          date: DateTime(2026),
          type: EntryType.observation,
          photoPath: '/a.jpg',
          createdAt: DateTime(2026),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image)).image;
    expect(image, isA<ResizeImage>().having((i) => i.width, 'width', 960));
  });

  for (final transparent in [true, false]) {
    testWidgets('list cards blur only with transparency ($transparent)',
        (tester) async {
      await pump(tester, const GlassListCard(child: Text('a')),
          transparent: transparent);
      expect(
          tester.widget<BackdropFilter>(find.byType(BackdropFilter)).enabled,
          transparent);
    });
  }
}
