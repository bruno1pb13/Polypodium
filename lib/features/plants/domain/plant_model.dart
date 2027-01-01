import '../../../core/enums.dart';
import '../../../core/utils/date_utils.dart';
import '../../locations/domain/location_model.dart';
import '../../pots/domain/pot_model.dart';
import '../../species/domain/species_model.dart';
import '../../weather/domain/watering_adjustment.dart';

class PlantModel {
  final String id;
  final String speciesId;
  final String nickname;
  final String soilId;

  /// Null means: use species.defaultIrrigationFrequencyDays
  final int? irrigationFrequencyDays;
  final DateTime acquisitionDate;
  final String? locationId;
  final DateTime? lastIrrigatedAt;

  /// Derived from the most recent 'pesticide' entry — see
  /// PlantsRepository.refreshPesticideStatus.
  final DateTime? lastPesticideAppliedAt;
  final int? pesticideReapplicationDays;
  final PlantStatus status;
  final DateTime? statusChangedAt;

  /// The plant this one is a cutting of. May point at a deleted plant.
  final String? parentPlantId;

  /// Photo chosen as cover (an entry or entry photo id); see
  /// PlantsTable.coverPhotoId.
  final String? coverPhotoId;

  /// The pot the plant is in, if any; see PlantsTable.potId.
  final String? potId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int localRev;

  const PlantModel({
    required this.id,
    required this.speciesId,
    required this.nickname,
    required this.soilId,
    this.irrigationFrequencyDays,
    required this.acquisitionDate,
    this.locationId,
    this.lastIrrigatedAt,
    this.lastPesticideAppliedAt,
    this.pesticideReapplicationDays,
    this.status = PlantStatus.active,
    this.statusChangedAt,
    this.parentPlantId,
    this.coverPhotoId,
    this.potId,
    required this.createdAt,
    DateTime? updatedAt,
    this.deletedAt,
    this.localRev = 0,
  }) : updatedAt = updatedAt ?? createdAt;

  bool get isActive => status == PlantStatus.active;

  /// Printed on the plant's label and shown on its screen, so it can be
  /// searched for without scanning the QR code. See [plantShortCode].
  String get shortCode => plantShortCode(id);

  PlantModel copyWith({
    String? id,
    String? speciesId,
    String? nickname,
    String? soilId,
    Object? irrigationFrequencyDays = _sentinel,
    DateTime? acquisitionDate,
    Object? locationId = _sentinel,
    Object? lastIrrigatedAt = _sentinel,
    Object? lastPesticideAppliedAt = _sentinel,
    Object? pesticideReapplicationDays = _sentinel,
    PlantStatus? status,
    Object? statusChangedAt = _sentinel,
    Object? parentPlantId = _sentinel,
    Object? coverPhotoId = _sentinel,
    Object? potId = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? deletedAt = _sentinel,
    int? localRev,
  }) =>
      PlantModel(
        id: id ?? this.id,
        speciesId: speciesId ?? this.speciesId,
        nickname: nickname ?? this.nickname,
        soilId: soilId ?? this.soilId,
        irrigationFrequencyDays: irrigationFrequencyDays == _sentinel
            ? this.irrigationFrequencyDays
            : irrigationFrequencyDays as int?,
        acquisitionDate: acquisitionDate ?? this.acquisitionDate,
        locationId:
            locationId == _sentinel ? this.locationId : locationId as String?,
        lastIrrigatedAt: lastIrrigatedAt == _sentinel
            ? this.lastIrrigatedAt
            : lastIrrigatedAt as DateTime?,
        lastPesticideAppliedAt: lastPesticideAppliedAt == _sentinel
            ? this.lastPesticideAppliedAt
            : lastPesticideAppliedAt as DateTime?,
        pesticideReapplicationDays: pesticideReapplicationDays == _sentinel
            ? this.pesticideReapplicationDays
            : pesticideReapplicationDays as int?,
        status: status ?? this.status,
        statusChangedAt: statusChangedAt == _sentinel
            ? this.statusChangedAt
            : statusChangedAt as DateTime?,
        parentPlantId: parentPlantId == _sentinel
            ? this.parentPlantId
            : parentPlantId as String?,
        coverPhotoId: coverPhotoId == _sentinel
            ? this.coverPhotoId
            : coverPhotoId as String?,
        potId: potId == _sentinel ? this.potId : potId as String?,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt == _sentinel ? this.deletedAt : deletedAt as DateTime?,
        localRev: localRev ?? this.localRev,
      );
}

// Sentinel for nullable copyWith overrides
const Object _sentinel = Object();

/// Combines a plant with its resolved species for display and irrigation logic.
class PlantWithSpecies {
  final PlantModel plant;
  final SpeciesModel species;
  final LocationModel? location;

  /// The pot the plant is in, when it is in a live one.
  final PotModel? pot;
  final bool isPendingSync;

  /// The server's weather adjustment stored for this plant, if any; it only
  /// counts while it [WateringAdjustment.appliesTo] the current cycle (see
  /// [activeWateringAdjustment]).
  final WateringAdjustment? wateringAdjustment;

  const PlantWithSpecies({
    required this.plant,
    required this.species,
    this.location,
    this.pot,
    this.isPendingSync = false,
    this.wateringAdjustment,
  });

  int? get effectiveFrequencyDays =>
      plant.irrigationFrequencyDays ?? species.defaultIrrigationFrequencyDays;

  /// [wateringAdjustment] when it still moves this cycle's watering.
  WateringAdjustment? get activeWateringAdjustment {
    final adjustment = wateringAdjustment;
    if (adjustment == null || !plant.isActive) return null;
    return adjustment.appliesTo(
      lastIrrigatedAt: plant.lastIrrigatedAt,
      frequencyDays: effectiveFrequencyDays,
    )
        ? adjustment
        : null;
  }

  /// Days the weather adds to (or, negative, takes from) the interval
  /// before the next watering.
  int get wateringShiftDays => activeWateringAdjustment?.shiftDays ?? 0;

  /// The interval until the next watering, weather included. Null without
  /// an interval.
  int? get scheduledFrequencyDays {
    final freq = effectiveFrequencyDays;
    return freq == null ? null : freq + wateringShiftDays;
  }

  bool get needsWatering {
    if (!plant.isActive) return false;
    final freq = scheduledFrequencyDays;
    if (freq == null) return false;
    if (plant.lastIrrigatedAt == null) return true;
    return daysSinceIrrigation >= freq;
  }

  int get daysSinceIrrigation {
    if (plant.lastIrrigatedAt == null) {
      return effectiveFrequencyDays ?? 0;
    }
    return calendarDaysBetween(plant.lastIrrigatedAt!);
  }

  /// Positive = days overdue, negative = days until due, weather included.
  /// Null for plants that are no longer active.
  int? get daysRelativeToSchedule {
    if (!plant.isActive) return null;
    final freq = scheduledFrequencyDays;
    if (freq == null) return null;
    return daysSinceIrrigation - freq;
  }

  /// Whether the most recent pesticide application requested a reapplication
  /// reminder that is now due (or overdue).
  bool get needsPesticideReapplication {
    final freq = plant.pesticideReapplicationDays;
    final lastApplied = plant.lastPesticideAppliedAt;
    if (freq == null || lastApplied == null) return false;
    return pesticideDaysRelative != null && pesticideDaysRelative! >= 0;
  }

  /// Positive = days overdue, negative = days until due, null when there's
  /// no active pesticide reminder (or the plant is no longer active).
  int? get pesticideDaysRelative {
    if (!plant.isActive) return null;
    final freq = plant.pesticideReapplicationDays;
    final lastApplied = plant.lastPesticideAppliedAt;
    // Older versions could save a recurrence of 0 days, due forever.
    if (freq == null || freq < 1 || lastApplied == null) return null;
    final daysSinceApplied = calendarDaysBetween(lastApplied);
    return daysSinceApplied - freq;
  }

  /// Days before the due date that a pesticide reminder starts counting as
  /// "approaching" for the plant detail screen's status card.
  static const pesticideApproachingWindowDays = 3;

  /// Whether the pesticide reapplication is coming up within the next
  /// [pesticideApproachingWindowDays] days, but isn't due yet (see
  /// [needsPesticideReapplication] for that). Drives the plant detail
  /// screen's status card.
  bool get pesticideReapplicationApproaching {
    final rel = pesticideDaysRelative;
    if (rel == null) return false;
    return rel < 0 && rel >= -pesticideApproachingWindowDays;
  }

  /// How many days a pesticide application still counts as an active pest-
  /// control routine for the home list badge, regardless of any
  /// reapplication schedule.
  static const pesticideActiveControlWindowDays = 45;

  /// Whether the plant had a pesticide applied recently enough
  /// ([pesticideActiveControlWindowDays]) to be flagged on the home list as
  /// currently under pest control — independent of [needsPesticideReapplication]
  /// or any reapplication reminder.
  bool get pesticideUnderActiveControl {
    if (!plant.isActive) return false;
    final lastApplied = plant.lastPesticideAppliedAt;
    if (lastApplied == null) return false;
    final daysSince = calendarDaysBetween(lastApplied);
    return daysSince < pesticideActiveControlWindowDays;
  }
}

/// Number of characters in [plantShortCode].
const plantShortCodeLength = 6;

/// A plant's short code: the first [plantShortCodeLength] characters of its
/// id (hex digits, for a UUID), uppercase, e.g. `3F9A1C`. Derived from the
/// id, so it is the same on every device and needs no storage or sync.
String plantShortCode(String id) {
  final compact = id.replaceAll('-', '').toUpperCase();
  return compact.length <= plantShortCodeLength
      ? compact
      : compact.substring(0, plantShortCodeLength);
}

/// Whether [query] (already normalized: lowercase) looks for the plant with
/// [shortCode]. A leading `#` is optional; at least 4 characters are
/// needed, so short queries keep matching names only.
bool matchesPlantShortCode(String query, String shortCode) {
  final code = query.trim().replaceFirst('#', '');
  return code.length >= 4 && shortCode.toLowerCase().startsWith(code);
}
