import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/features/data_transfer/domain/backup_reminder.dart';
import 'package:polypodium/features/data_transfer/presentation/widgets/backup_reminder_card.dart';
import 'package:polypodium/features/data_transfer/presentation/widgets/data_transfer_section.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/plants/presentation/providers/plants_providers.dart';
import 'package:polypodium/features/settings/presentation/providers/settings_providers.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
import 'package:polypodium/features/workspaces/domain/workspace_model.dart';
import 'package:polypodium/features/workspaces/presentation/providers/workspace_providers.dart';
import 'package:polypodium/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/accessibility.dart';

List<PlantWithSpecies> _plants(int count) => [
      for (var i = 0; i < count; i++)
        PlantWithSpecies(
          plant: PlantModel(
            id: 'p$i',
            speciesId: 's',
            nickname: 'Planta $i',
            soilId: 'soil',
            acquisitionDate: DateTime(2024),
            createdAt: DateTime(2024),
          ),
          species: SpeciesModel(
            id: 's',
            popularName: 'Samambaia',
            scientificName: 'Nephrolepis exaltata',
            defaultIrrigationFrequencyDays: 3,
            recommendedSoilIds: const [],
            createdAt: DateTime(2024),
          ),
        ),
    ];

void main() {
  group('isBackupReminderDue', () {
    final now = DateTime(2026, 6, 30);
    DateTime daysAgo(int days) => now.subtract(Duration(days: days));
    bool due({int plants = 10, int age = 90, int? backup, int? putOff}) =>
        isBackupReminderDue(
          plantsCreatedAt: [
            daysAgo(age),
            for (var i = 1; i < plants; i++) now,
          ],
          lastBackup: backup == null ? null : daysAgo(backup),
          putOffAt: putOff == null ? null : daysAgo(putOff),
          now: now,
        );

    test('asks a garden of some size without a recent backup', () {
      expect(due(), isTrue);
      expect(due(plants: 9), isFalse);
      expect(due(backup: 30), isTrue);
      expect(due(backup: 29), isFalse);
    });

    test('leaves new gardens alone for a while', () {
      expect(due(age: 5), isFalse);
    });

    test('comes back a month after being put off', () {
      expect(due(putOff: 3), isFalse);
      expect(due(putOff: 31), isTrue);
    });
  });

  late SharedPreferences prefs;

  Future<void> pump(WidgetTester tester, Widget child,
      {int plants = 10, Workspace? workspace, ThemeData? theme}) async {
    prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWith((ref) => prefs),
        plantsWithSpeciesProvider.overrideWith((ref) async => _plants(plants)),
        activeWorkspaceProvider
            .overrideWithValue(workspace ?? Workspace.newLocal()),
      ],
      child: Consumer(
        builder: (context, ref, app) =>
            ref.watch(sharedPreferencesProvider).hasValue
                ? app!
                : const SizedBox(),
        child: MaterialApp(
          theme: theme,
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  const title = 'Faça um backup das suas plantas';

  testWidgets('the card stays away once put off', (tester) async {
    await pump(tester, const BackupReminderCard());
    expect(find.text(title), findsOneWidget);
    expect(find.text('Fazer backup'), findsOneWidget);

    await tester.tap(find.text('Lembrar depois'));
    await tester.pumpAndSettle();
    expect(find.text(title), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, const BackupReminderCard());
    expect(find.text(title), findsNothing);
  });

  testWidgets('a garden on a server needs no reminder', (tester) async {
    await pump(
      tester,
      const BackupReminderCard(),
      workspace: Workspace(
        id: 'remote',
        name: 'Casa',
        type: WorkspaceType.remote,
        serverUrl: 'https://example.com',
        token: 't',
        createdAt: DateTime(2024),
      ),
    );
    expect(find.text(title), findsNothing);
  });

  for (final (name, theme) in appThemes) {
    testWidgets('the card is readable in the $name theme', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, const BackupReminderCard(), theme: theme);
      await paintBackground(tester);
      await expectReadableText(tester);
      await expectTapTargetGuidelines(tester);
      semantics.dispose();
    });
  }

  testWidgets('the settings say when the last backup was', (tester) async {
    await pump(tester, const DataTransferSection());
    expect(find.textContaining('Nenhum backup feito neste aparelho'),
        findsOneWidget);

    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'last_backup_at_local':
          DateTime(now.year, now.month, now.day - 12).millisecondsSinceEpoch,
    });
    await tester.pumpWidget(const SizedBox());
    await pump(tester, const DataTransferSection());
    expect(find.textContaining('Último backup há 12 dias'), findsOneWidget);
  });
}
