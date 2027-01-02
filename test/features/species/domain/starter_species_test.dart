import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:polypodium/core/enums.dart';
import 'package:polypodium/core/utils/string_utils.dart';
import 'package:polypodium/features/species/data/starter_species_loader.dart';
import 'package:polypodium/features/species/domain/starter_species.dart';

void main() {
  group('the starter species asset', () {
    final species =
        parseStarterSpecies(File(starterSpeciesAsset).readAsStringSync());

    test('has unique names', () {
      void expectUnique(Iterable<String> names) {
        final keys = names.map((n) => n.searchKey()).toList();
        final repeated = keys.toSet()
          ..removeWhere((k) => keys.where((other) => other == k).length == 1);
        expect(repeated, isEmpty);
      }

      expect(species.length, greaterThanOrEqualTo(120));
      expectUnique(species.expand((s) => [s.scientificName, ...s.synonyms]));
      expectUnique(species.expand((s) => s.ptNames));
      expectUnique(species.expand((s) => s.enNames));
    });

    test('has names in both languages and sane values', () {
      for (final s in species) {
        expect(s.scientificName, matches(r'^[A-Z][a-z]+ [a-z-]+$'));
        for (final names in [s.ptNames, s.enNames]) {
          expect(names, isNotEmpty, reason: s.scientificName);
          expect(names.every((n) => n.trim() == n && n.isNotEmpty), isTrue,
              reason: s.scientificName);
        }
        expect(s.wateringDays, inInclusiveRange(1, 30),
            reason: s.scientificName);
        expect(s.light, isNotNull, reason: s.scientificName);
      }
    });

    test('writes enum values the app knows', () {
      final json = File(starterSpeciesAsset).readAsStringSync();
      Set<String> valuesOf(String key) => RegExp('"$key": "([^"]+)"')
          .allMatches(json)
          .map((m) => m[1]!)
          .toSet();
      expect(LightRequirement.values.map((v) => v.name),
          containsAll(valuesOf('light')));
      expect(HumidityLevel.values.map((v) => v.name),
          containsAll(valuesOf('humidity')));
      expect(PetToxicity.values.map((v) => v.name),
          containsAll(valuesOf('petToxicity')));
    });

    test('has a source on record for every toxicity it states', () {
      final doc = File('docs/toxicidade-plantas.md').readAsStringSync();
      final recorded = {
        for (final m
            in RegExp(r'^\| ([A-Z][a-z]+ [a-z-]+) \| ([^|]+) \| ([^|]+) \|',
                    multiLine: true)
                .allMatches(doc))
          m[1]!: (m[2], m[3]!.contains('https://')),
      };
      for (final s in species) {
        expect(
            recorded[s.scientificName],
            switch (s.petToxicity) {
              PetToxicity.toxic => ('tóxica', true),
              PetToxicity.nonToxic => ('não tóxica', true),
              PetToxicity.unknown => ('—', false),
            },
            reason: s.scientificName);
      }
      expect(recorded, hasLength(species.length));
    });

    test('flags well-known toxic plants', () {
      for (final name in [
        'Dieffenbachia seguine',
        'Lilium longiflorum',
        'Cycas revoluta',
        'Nerium oleander',
        'Epipremnum aureum',
      ]) {
        expect(species.firstWhere((s) => s.scientificName == name).petToxicity,
            PetToxicity.toxic,
            reason: name);
      }
    });
  });

  test('sameScientificName ignores the author but not the variety', () {
    expect(
        sameScientificName('Epipremnum aureum',
            'Epipremnum aureum (Linden & André) G.S.Bunting'),
        isTrue);
    expect(sameScientificName('Monstera deliciosa', 'Monstera adansonii'),
        isFalse);
    expect(
        sameScientificName('Brassica oleracea',
            'Brassica oleracea var. botrytis L.'),
        isFalse);
    expect(sameScientificName('', ''), isFalse);
  });

  test('searchKey drops accents, case, hyphens and apostrophes', () {
    expect('Espada-de-São-Jorge'.searchKey(), 'espada de sao jorge');
    expect("  Pau-d'água ".searchKey(), 'pau d agua');
  });
}
