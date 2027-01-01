import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/database/app_database.dart';
import 'package:polypodium/core/database/database_provider.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/notifications/notification_provider.dart';
import 'package:polypodium/core/notifications/notification_service.dart';
import 'package:polypodium/core/storage/photo_storage.dart';
import 'package:polypodium/core/storage/photo_storage_provider.dart';
import 'package:polypodium/features/entries/domain/entry_details.dart';
import 'package:polypodium/features/entries/domain/entry_model.dart';
import 'package:polypodium/features/entries/presentation/providers/entries_providers.dart';
import 'package:polypodium/features/entries/presentation/widgets/entry_forms/entry_date_section.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/plants/presentation/providers/plants_providers.dart';
import 'package:polypodium/features/reminders/domain/reminder_model.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
import 'package:polypodium/l10n/app_localizations.dart';

import '../../../helpers/accessibility.dart';

class _CountingNotificationService implements INotificationService {
  int reschedules = 0;

  @override
  Future<void> rescheduleAll(List<PlantWithSpecies> plants,
          {List<PlantReminder> reminders = const []}) async =>
      reschedules++;
}

void main() {
  group('the plant follows the dates of its entries', () {
    late AppDatabase db;
    late ProviderContainer container;
    late _CountingNotificationService notifications;
    final t0 = DateTime(2024, 1, 1);

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      notifications = _CountingNotificationService();
      await db.speciesDao.upsert(SpeciesTableCompanion.insert(
        id: 's1',
        scientificName: 'Polypodium vulgare',
        popularName: 'Samambaia',
        recommendedSoilTypes: const [],
        createdAt: t0,
        updatedAt: t0,
      ));
      container = ProviderContainer(overrides: [
        appDatabaseProvider.overrideWithValue(db),
        notificationServiceProvider.overrideWithValue(notifications),
        photoStorageProvider
            .overrideWithValue(PhotoStorage(baseDirName: 'test_photos')),
      ]);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<void> savePlant({DateTime? lastIrrigatedAt}) =>
        container.read(plantsRepositoryProvider).save(PlantModel(
              id: 'p1',
              speciesId: 's1',
              nickname: 'Samambaia',
              soilId: 'loamy',
              acquisitionDate: t0,
              lastIrrigatedAt: lastIrrigatedAt,
              createdAt: t0,
            ));

    Future<PlantModel> plant() async =>
        (await container.read(plantsRepositoryProvider).getById('p1'))!;

    EntryModel entry(String id, EntryType type, DateTime date,
            {EntryDetails? details}) =>
        EntryModel(
          id: id,
          plantId: 'p1',
          date: date,
          type: type,
          extraData: details?.encode(),
          createdAt: DateTime(2026, 6, 1),
        );

    EntryMutations mutations() => container.read(entryMutationsProvider);

    test('a watering recorded late does not replace a newer one', () async {
      await savePlant();
      await mutations()
          .create(entry('new', EntryType.irrigation, DateTime(2026, 5, 20)));
      await mutations()
          .create(entry('late', EntryType.irrigation, DateTime(2026, 5, 10)));

      expect((await plant()).lastIrrigatedAt, DateTime(2026, 5, 20));
    });

    test('nor one that has no entry', () async {
      await savePlant(lastIrrigatedAt: DateTime(2026, 5, 20));
      await mutations()
          .create(entry('late', EntryType.irrigation, DateTime(2026, 5, 10)));

      expect((await plant()).lastIrrigatedAt, DateTime(2026, 5, 20));
    });

    test('moving a watering moves the last one and the reminders', () async {
      await savePlant();
      await mutations()
          .create(entry('a', EntryType.irrigation, DateTime(2026, 5, 10)));
      await mutations()
          .create(entry('b', EntryType.irrigation, DateTime(2026, 5, 20)));
      final reschedules = notifications.reschedules;

      await mutations().edit('b',
          note: null, photoPaths: const [], date: DateTime(2026, 5, 5));

      expect((await plant()).lastIrrigatedAt, DateTime(2026, 5, 10));
      expect(notifications.reschedules, reschedules + 1);
      final entries =
          await container.read(entriesRepositoryProvider).getByPlant('p1');
      expect(entries.map((e) => e.id), ['a', 'b']);
      // The day it was recorded stays.
      expect(entries.last.createdAt, DateTime(2026, 6, 1));
    });

    test('the latest application by date sets the pesticide reminder',
        () async {
      await savePlant();
      EntryModel application(String id, DateTime date, int? days) =>
          entry(id, EntryType.pesticide, date,
              details: PesticideDetails(
                products: const [PesticideProduct(name: 'Neem')],
                recurrenceDays: days,
              ));
      await mutations().create(application('new', DateTime(2026, 5, 20), 15));
      await mutations().create(application('late', DateTime(2026, 5, 1), 7));
      expect((await plant()).lastPesticideAppliedAt, DateTime(2026, 5, 20));
      expect((await plant()).pesticideReapplicationDays, 15);

      await mutations().edit('late',
          note: null, photoPaths: const [], date: DateTime(2026, 5, 25));
      expect((await plant()).lastPesticideAppliedAt, DateTime(2026, 5, 25));
      expect((await plant()).pesticideReapplicationDays, 7);

      await mutations().edit('late', note: null, photoPaths: const [], data: (
        numericValue: null,
        extraData: const PesticideDetails(
            products: [PesticideProduct(name: 'Neem')]).encode(),
      ));
      expect((await plant()).pesticideReapplicationDays, isNull);
    });

    test('editing only the note leaves the plant and the reminders alone',
        () async {
      await savePlant(lastIrrigatedAt: DateTime(2026, 5, 20));
      await mutations()
          .create(entry('a', EntryType.irrigation, DateTime(2026, 5, 10)));
      final reschedules = notifications.reschedules;
      await mutations().edit('a', note: 'de manhã', photoPaths: const []);
      expect(notifications.reschedules, reschedules);
      expect((await plant()).lastIrrigatedAt, DateTime(2026, 5, 20));
    });
  });

  group('EntryDateSection', () {
    late DateTime? date;

    Future<void> pump(WidgetTester tester,
        {DateTime? initial, bool quickChoices = true, ThemeData? theme}) async {
      date = initial;
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => EntryDateSection(
              date: date,
              quickChoices: quickChoices,
              onChanged: (d) => setState(() => date = d),
            ),
          ),
        ),
      ));
    }

    testWidgets('offers now, yesterday and the calendar', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Ontem'));
      await tester.pumpAndSettle();
      final now = DateTime.now();
      expect(DateUtils.dateOnly(date!),
          DateTime(now.year, now.month, now.day - 1));

      await tester.tap(find.text('Agora'));
      await tester.pumpAndSettle();
      expect(date, isNull);

      await tester.tap(find.text('Escolher data'));
      await tester.pumpAndSettle();
      final picker =
          tester.widget<DatePickerDialog>(find.byType(DatePickerDialog));
      expect(picker.lastDate.isAfter(DateTime.now()), isFalse);
    });

    testWidgets('picks a day and a time, and refuses the future',
        (tester) async {
      await pump(tester, initial: DateTime(2026, 3, 4, 10, 30));
      await tester.tap(find.text('Escolher data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(date, DateTime(2026, 3, 2, 10, 30));

      // Today, at a minute still to come.
      final now = DateTime.now();
      if (now.hour == 23 && now.minute >= 58) return;
      await pump(tester, initial: now);
      await tester.tap(find.text('Escolher data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      Navigator.pop(tester.element(find.byType(TimePickerDialog)),
          const TimeOfDay(hour: 23, minute: 59));
      await tester.pumpAndSettle();
      expect(date, now);
      expect(find.textContaining('ainda não chegou'), findsOneWidget);
    });

    for (final (name, theme) in appThemes) {
      testWidgets('is readable and tappable in the $name theme',
          (tester) async {
        await pump(tester, initial: DateTime(2026, 3, 4), theme: theme);
        await expectReadableText(tester);
        await expectTapTargetGuidelines(tester);
      });
    }
  });

  test('a recurrence of zero days saved before is not due forever', () {
    final plant = PlantWithSpecies(
      plant: PlantModel(
        id: 'p1',
        speciesId: 's1',
        nickname: 'Samambaia',
        soilId: 'loamy',
        acquisitionDate: DateTime(2024),
        lastPesticideAppliedAt: DateTime(2025),
        pesticideReapplicationDays: 0,
        createdAt: DateTime(2024),
      ),
      species: SpeciesModel(
        id: 's1',
        scientificName: 'Polypodium vulgare',
        popularName: 'Samambaia',
        defaultIrrigationFrequencyDays: 3,
        recommendedSoilIds: const [],
        createdAt: DateTime(2024),
      ),
    );
    expect(plant.needsPesticideReapplication, isFalse);
    expect(plant.pesticideDaysRelative, isNull);
  });
}
