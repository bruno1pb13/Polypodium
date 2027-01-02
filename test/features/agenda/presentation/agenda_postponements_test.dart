import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/features/agenda/data/agenda_postponements_store.dart';
import 'package:polypodium/features/agenda/domain/agenda_task.dart';
import 'package:polypodium/features/agenda/presentation/providers/agenda_providers.dart';
import 'package:polypodium/features/plants/domain/plant_model.dart';
import 'package:polypodium/features/species/domain/species_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('putting a task off reschedules the notifications once saved',
      () async {
    SharedPreferences.setMockInitialValues({});
    final savedAtReschedule = <int>[];
    final container = ProviderContainer(overrides: [
      agendaRescheduleProvider.overrideWithValue(() async {
        final prefs = await SharedPreferences.getInstance();
        savedAtReschedule
            .add(AgendaPostponementsStore(prefs).load().byTask.length);
      }),
    ]);
    addTearDown(container.dispose);

    final created = DateTime(2024);
    final task = AgendaTask(
      plant: PlantWithSpecies(
        plant: PlantModel(
          id: 'p1',
          speciesId: 's1',
          nickname: 'Hera',
          soilId: 'x',
          acquisitionDate: created,
          createdAt: created,
        ),
        species: SpeciesModel(
          id: 's1',
          popularName: 'Hera',
          scientificName: 'Hedera',
          recommendedSoilIds: const [],
          defaultIrrigationFrequencyDays: 3,
          createdAt: created,
        ),
      ),
      kind: AgendaTaskKind.irrigation,
      entryType: EntryType.irrigation,
      dueDate: created,
      daysRelative: 0,
    );
    final notifier = container.read(agendaPostponementsProvider.notifier);
    notifier.postpone([task], 1);
    await pumpEventQueue();
    notifier.restore([task]);
    await pumpEventQueue();

    expect(savedAtReschedule, [1, 0]);
  });
}
