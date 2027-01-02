import '../l10n/app_localizations.dart';

enum SoilType {
  sandy,
  clay,
  loamy,
  peaty,
  chalky,
  silty,
  latosol,
  argisol,
  terraRoxa,
  massape,
  alluvial,
  terraVegetal,
  pottingMix,
  wormCastings,
  succulentMix,
  coconutFiber,
  manure,
}

enum EntryType {
  irrigation,
  fertilizer,
  pruning,
  observation,
  height,
  chlorosis,
  pest,
  pesticide,
  other,
  history,
  repotting,
  harvest,
  // New types go last: notification ids use the index.
  bloom;

  /// Unknown or missing names (rows written by a newer client) yield null;
  /// callers skip such rows instead of failing.
  static EntryType? fromName(String? name) =>
      EntryType.values.asNameMap()[name];

  /// Whether an entry of this type can be recorded for a whole pot at once
  /// (one entry per plant in it): care given to the pot as a whole. Per-plant
  /// measurements and events (height, harvest, bloom, repotting, history) are not.
  bool get isPotCompatible => potCompatibleEntryTypes.contains(this);
}

/// Entry types offered when recording an entry for every plant of a pot.
/// Repotting a whole pot is moving its plants (PotsRepository.moveAllPlants).
const potCompatibleEntryTypes = {
  EntryType.irrigation,
  EntryType.fertilizer,
  EntryType.pesticide,
  EntryType.pest,
  EntryType.chlorosis,
  EntryType.pruning,
  EntryType.observation,
  EntryType.other,
};

/// How far along a flowering is (see BloomDetails). Persisted by name.
enum BloomStage {
  buds,
  open,
  fading;

  /// Missing or unknown names (a newer client's stage) yield null.
  static BloomStage? fromName(String? name) =>
      BloomStage.values.asNameMap()[name];
}

/// Unit of a harvested quantity (see HarvestDetails). Persisted by name.
enum HarvestUnit {
  g,
  kg,
  units,
  bunches;

  /// Missing or unknown names (a newer client's unit) yield null: the
  /// quantity is then shown without a unit.
  static HarvestUnit? fromName(String? name) =>
      HarvestUnit.values.asNameMap()[name];
}

/// Material of the pot a plant was moved to (see RepottingDetails).
enum PotMaterial {
  plastic,
  clay,
  ceramic,
  fabric,
  other;

  /// Missing values mean "not informed"; unknown ones (a newer client's
  /// material) are shown as [other].
  static PotMaterial? fromName(String? name) => name == null
      ? null
      : PotMaterial.values.asNameMap()[name] ?? PotMaterial.other;
}

/// What kind of container a pot row is (see PotsTable). Persisted by name.
enum PotKind {
  pot,
  planter,
  bed,
  other;

  /// Missing or unknown names (a newer client's kind) are shown as [other].
  static PotKind fromName(String? name) =>
      PotKind.values.asNameMap()[name] ?? PotKind.other;
}

enum DefensivoCategory {
  insecticide,
  fungicide,
  herbicide,
  acaricide,
  bactericide,
  nematicide,
  custom,
}

enum PlantStatus {
  active,
  dead,
  donated,
  archived;

  /// Unknown or missing values (rows from older clients, backups or servers)
  /// fall back to [active].
  static PlantStatus fromName(String? name) =>
      PlantStatus.values.asNameMap()[name] ?? PlantStatus.active;
}

enum LightRequirement {
  fullSun,
  partialShade,
  indirectBright,
  shade;

  /// Missing or unknown values (older clients, newer servers) mean "not
  /// informed".
  static LightRequirement? fromName(String? name) =>
      LightRequirement.values.asNameMap()[name];
}

enum HumidityLevel {
  low,
  medium,
  high;

  static HumidityLevel? fromName(String? name) =>
      HumidityLevel.values.asNameMap()[name];
}

enum PetToxicity {
  unknown,
  nonToxic,
  toxic;

  static PetToxicity fromName(String? name) =>
      PetToxicity.values.asNameMap()[name] ?? PetToxicity.unknown;
}

enum PlantSortOption {
  wateringNeeds,
  nameAZ,
  nameZA,
  lastWatered,
  dateAdded,
}

enum SpeciesSortOption {
  popularAZ,
  popularZA,
  scientificAZ,
  scientificZA,
  dateAdded,
}

enum SoilSortOption {
  nameAZ,
  nameZA,
  dateAdded,
}

enum DefensivoSortOption {
  nameAZ,
  nameZA,
  dateAdded,
}

enum LocationSortOption {
  nameAZ,
  nameZA,
  dateAdded,
}

enum PotSortOption {
  nameAZ,
  mostPlants,
  dateAdded,
}

enum EntrySortOption {
  dateDesc,
  dateAsc,
  typeAZ,
}

enum PlantDetailView {
  diary,
  charts,
  photos,
}

extension PlantDetailViewX on PlantDetailView {
  String label(AppLocalizations l10n) => switch (this) {
        PlantDetailView.diary => l10n.viewDiary,
        PlantDetailView.charts => l10n.viewCharts,
        PlantDetailView.photos => l10n.viewPhotos,
      };
}

extension PlantStatusX on PlantStatus {
  String label(AppLocalizations l10n) => switch (this) {
        PlantStatus.active => l10n.plantStatusActive,
        PlantStatus.dead => l10n.plantStatusDead,
        PlantStatus.donated => l10n.plantStatusDonated,
        PlantStatus.archived => l10n.plantStatusArchived,
      };

  String get emoji => switch (this) {
        PlantStatus.active => '🌿',
        PlantStatus.dead => '🥀',
        PlantStatus.donated => '🎁',
        PlantStatus.archived => '📦',
      };
}

extension LightRequirementX on LightRequirement {
  String label(AppLocalizations l10n) => switch (this) {
        LightRequirement.fullSun => l10n.lightFullSun,
        LightRequirement.partialShade => l10n.lightPartialShade,
        LightRequirement.indirectBright => l10n.lightIndirectBright,
        LightRequirement.shade => l10n.lightShade,
      };

  String get emoji => switch (this) {
        LightRequirement.fullSun => '☀️',
        LightRequirement.partialShade => '⛅',
        LightRequirement.indirectBright => '🌤️',
        LightRequirement.shade => '☁️',
      };
}

extension HumidityLevelX on HumidityLevel {
  String label(AppLocalizations l10n) => switch (this) {
        HumidityLevel.low => l10n.humidityLow,
        HumidityLevel.medium => l10n.humidityMedium,
        HumidityLevel.high => l10n.humidityHigh,
      };

  String get emoji => switch (this) {
        HumidityLevel.low => '🏜️',
        HumidityLevel.medium => '💧',
        HumidityLevel.high => '🌧️',
      };
}

extension PetToxicityX on PetToxicity {
  String label(AppLocalizations l10n) => switch (this) {
        PetToxicity.unknown => l10n.petToxicityUnknown,
        PetToxicity.nonToxic => l10n.petToxicityNonToxic,
        PetToxicity.toxic => l10n.petToxicityToxic,
      };

  String get emoji => switch (this) {
        PetToxicity.unknown => '❔',
        PetToxicity.nonToxic => '🐾',
        PetToxicity.toxic => '⚠️',
      };
}

extension EntrySortOptionX on EntrySortOption {
  String label(AppLocalizations l10n) => switch (this) {
        EntrySortOption.dateDesc => l10n.sortNewestFirst,
        EntrySortOption.dateAsc => l10n.sortOldestFirst,
        EntrySortOption.typeAZ => l10n.sortByType,
      };
}

extension SoilTypeX on SoilType {
  String label(AppLocalizations l10n) => switch (this) {
        SoilType.sandy => l10n.soilSandy,
        SoilType.clay => l10n.soilClay,
        SoilType.loamy => l10n.soilLoamy,
        SoilType.peaty => l10n.soilPeaty,
        SoilType.chalky => l10n.soilChalky,
        SoilType.silty => l10n.soilSilty,
        SoilType.latosol => l10n.soilLatosol,
        SoilType.argisol => l10n.soilArgisol,
        SoilType.terraRoxa => l10n.soilTerraRoxa,
        SoilType.massape => l10n.soilMassape,
        SoilType.alluvial => l10n.soilAlluvial,
        SoilType.terraVegetal => l10n.soilTerraVegetal,
        SoilType.pottingMix => l10n.soilPottingMix,
        SoilType.wormCastings => l10n.soilWormCastings,
        SoilType.succulentMix => l10n.soilSucculentMix,
        SoilType.coconutFiber => l10n.soilCoconutFiber,
        SoilType.manure => l10n.soilManure,
      };

  String description(AppLocalizations l10n) => switch (this) {
        SoilType.sandy => l10n.soilSandyDesc,
        SoilType.clay => l10n.soilClayDesc,
        SoilType.loamy => l10n.soilLoamyDesc,
        SoilType.peaty => l10n.soilPeatyDesc,
        SoilType.chalky => l10n.soilChalkyDesc,
        SoilType.silty => l10n.soilSiltyDesc,
        SoilType.latosol => l10n.soilLatosolDesc,
        SoilType.argisol => l10n.soilArgisolDesc,
        SoilType.terraRoxa => l10n.soilTerraRoxaDesc,
        SoilType.massape => l10n.soilMassapeDesc,
        SoilType.alluvial => l10n.soilAlluvialDesc,
        SoilType.terraVegetal => l10n.soilTerraVegetalDesc,
        SoilType.pottingMix => l10n.soilPottingMixDesc,
        SoilType.wormCastings => l10n.soilWormCastingsDesc,
        SoilType.succulentMix => l10n.soilSucculentMixDesc,
        SoilType.coconutFiber => l10n.soilCoconutFiberDesc,
        SoilType.manure => l10n.soilManureDesc,
      };

  String? get imagePath => switch (this) {
        SoilType.sandy => 'assets/soils/sandy.jpg',
        SoilType.clay => 'assets/soils/clay.jpg',
        SoilType.loamy => 'assets/soils/loamy.jpg',
        SoilType.peaty => 'assets/soils/peaty.jpg',
        SoilType.chalky => 'assets/soils/chalky.jpg',
        SoilType.silty => 'assets/soils/silty.jpg',
        SoilType.latosol => 'assets/soils/latosol.jpg',
        SoilType.argisol => 'assets/soils/argisol.jpg',
        SoilType.terraRoxa => 'assets/soils/terra_roxa.jpg',
        SoilType.massape => 'assets/soils/massape.jpg',
        SoilType.alluvial => 'assets/soils/alluvial.jpg',
        SoilType.wormCastings => 'assets/soils/worm_castings.jpg',
        SoilType.manure => 'assets/soils/manure.jpg',
        SoilType.terraVegetal => null,
        SoilType.pottingMix => null,
        SoilType.succulentMix => null,
        SoilType.coconutFiber => null,
      };

  String? get imageSource => switch (this) {
        SoilType.sandy =>
          'Wikimedia Commons — File:Arenosol.JPG (CC BY-SA)',
        SoilType.clay =>
          'Wikimedia Commons — File:Blue glacial clay IMG 5670 ersvika.JPG (CC BY-SA)',
        SoilType.loamy =>
          'Wikimedia Commons — File:Soil Texture Samples including loam, sand and clay.jpg (CC BY-SA)',
        SoilType.peaty =>
          'Wikimedia Commons — File:Histosol2.JPG (CC BY-SA)',
        SoilType.chalky =>
          'Wikimedia Commons — File:Haplic Calcisol.JPG (CC BY-SA)',
        SoilType.silty =>
          'Wikimedia Commons — File:Soil profile with silt, loam, and clay.jpg (CC BY-SA)',
        SoilType.latosol =>
          'Wikimedia Commons — File:Ferralsol.JPG (CC BY-SA) · ref. EMBRAPA SiBCS',
        SoilType.argisol =>
          'EMBRAPA — Agência de Informação Tecnológica, Argissolos',
        SoilType.terraRoxa =>
          'Wikimedia Commons — File:Tierra-misionera.JPG (CC BY-SA) · ref. pt.wikipedia.org/wiki/Terra_roxa',
        SoilType.massape =>
          'Wikimedia Commons — File:Calcari-eutric Vertisol.JPG (CC BY-SA) · ref. en.wikipedia.org/wiki/Massapê',
        SoilType.alluvial =>
          'Wikimedia Commons — File:Amazon alluvium deposit - autazes.jpg (CC BY-SA)',
        SoilType.wormCastings =>
          'Wikimedia Commons — File:A Vermi compost.JPG (CC BY-SA)',
        SoilType.manure =>
          'Wikimedia Commons — File:Compost pile.JPG (CC BY-SA)',
        SoilType.terraVegetal => null,
        SoilType.pottingMix => null,
        SoilType.succulentMix => null,
        SoilType.coconutFiber => null,
      };
}

extension EntryTypeX on EntryType {
  String label(AppLocalizations l10n) => switch (this) {
        EntryType.irrigation => l10n.entryTypeIrrigation,
        EntryType.fertilizer => l10n.entryTypeFertilizer,
        EntryType.pruning => l10n.entryTypePruning,
        EntryType.observation => l10n.entryTypeObservation,
        EntryType.height => l10n.entryTypeHeight,
        EntryType.chlorosis => l10n.entryTypeChlorosis,
        EntryType.pest => l10n.entryTypePest,
        EntryType.pesticide => l10n.entryTypePesticide,
        EntryType.other => l10n.entryTypeOther,
        EntryType.history => l10n.entryTypeHistory,
        EntryType.repotting => l10n.entryTypeRepotting,
        EntryType.harvest => l10n.entryTypeHarvest,
        EntryType.bloom => l10n.entryTypeBloom,
      };

  String get emoji => switch (this) {
        EntryType.irrigation => '💧',
        EntryType.fertilizer => '🌱',
        EntryType.pruning => '✂️',
        EntryType.observation => '👁',
        EntryType.height => '📏',
        EntryType.chlorosis => '🟡',
        EntryType.pest => '🐛',
        EntryType.pesticide => '🧪',
        EntryType.other => '📝',
        EntryType.history => '📜',
        EntryType.repotting => '🪴',
        EntryType.harvest => '🧺',
        EntryType.bloom => '🌸',
      };
}

extension BloomStageX on BloomStage {
  String label(AppLocalizations l10n) => switch (this) {
        BloomStage.buds => l10n.bloomStageBuds,
        BloomStage.open => l10n.bloomStageOpen,
        BloomStage.fading => l10n.bloomStageFading,
      };
}

extension HarvestUnitX on HarvestUnit {
  String label(AppLocalizations l10n) => switch (this) {
        HarvestUnit.g => l10n.harvestUnitG,
        HarvestUnit.kg => l10n.harvestUnitKg,
        HarvestUnit.units => l10n.harvestUnitUnits,
        HarvestUnit.bunches => l10n.harvestUnitBunches,
      };

  /// [quantity] already formatted for display, followed by the unit.
  String amount(AppLocalizations l10n, double quantity, String formatted) =>
      switch (this) {
        HarvestUnit.g => l10n.harvestAmountG(formatted),
        HarvestUnit.kg => l10n.harvestAmountKg(formatted),
        HarvestUnit.units => l10n.harvestAmountUnits(quantity, formatted),
        HarvestUnit.bunches => l10n.harvestAmountBunches(quantity, formatted),
      };
}

extension PotMaterialX on PotMaterial {
  String label(AppLocalizations l10n) => switch (this) {
        PotMaterial.plastic => l10n.potMaterialPlastic,
        PotMaterial.clay => l10n.potMaterialClay,
        PotMaterial.ceramic => l10n.potMaterialCeramic,
        PotMaterial.fabric => l10n.potMaterialFabric,
        PotMaterial.other => l10n.potMaterialOther,
      };
}

extension PotKindX on PotKind {
  String label(AppLocalizations l10n) => switch (this) {
        PotKind.pot => l10n.potKindPot,
        PotKind.planter => l10n.potKindPlanter,
        PotKind.bed => l10n.potKindBed,
        PotKind.other => l10n.potKindOther,
      };

  String get emoji => switch (this) {
        PotKind.pot => '🪴',
        PotKind.planter => '🌿',
        PotKind.bed => '🟫',
        PotKind.other => '📦',
      };
}

extension DefensivoCategoryX on DefensivoCategory {
  String label(AppLocalizations l10n) => switch (this) {
        DefensivoCategory.insecticide => l10n.defensivoCategoryInsecticide,
        DefensivoCategory.fungicide => l10n.defensivoCategoryFungicide,
        DefensivoCategory.herbicide => l10n.defensivoCategoryHerbicide,
        DefensivoCategory.acaricide => l10n.defensivoCategoryAcaricide,
        DefensivoCategory.bactericide => l10n.defensivoCategoryBactericide,
        DefensivoCategory.nematicide => l10n.defensivoCategoryNematicide,
        DefensivoCategory.custom => l10n.defensivoCategoryCustom,
      };
}
