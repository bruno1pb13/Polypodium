import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/storage/photo_picker.dart';
import '../../../../core/storage/photo_storage.dart';
import '../../../../core/storage/photo_storage_provider.dart';
import '../../../../core/widgets/form_scroll_view.dart';
import '../../../../core/widgets/save_error.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../../entries/domain/entry_model.dart';
import '../../../entries/presentation/providers/entries_providers.dart';
import '../../../locations/domain/location_model.dart';
import '../../../species/domain/species_model.dart';
import '../../../species/domain/species_option.dart';
import '../../../species/presentation/providers/species_providers.dart';
import '../../../species/presentation/screens/add_species_screen.dart';
import '../../../species/presentation/widgets/species_autocomplete.dart';
import '../../../locations/presentation/providers/locations_providers.dart';
import '../../../locations/presentation/screens/add_edit_location_screen.dart';
import '../../../pots/domain/pot_model.dart';
import '../../../pots/presentation/providers/pots_providers.dart';
import '../../../pots/presentation/widgets/pot_selection_field.dart';
import '../../../soils/domain/soil_model.dart';
import '../../../soils/presentation/providers/soils_providers.dart';
import '../../../soils/presentation/widgets/soil_selection_field.dart';
import '../../../soils/presentation/screens/add_edit_soil_screen.dart';
import '../../domain/plant_lineage.dart';
import '../../domain/plant_model.dart';
import '../providers/plants_providers.dart';
import '../widgets/plant_form/frequency_quick_picks.dart';
import '../widgets/plant_form/last_watering_field.dart';
import '../widgets/plant_form/plant_photo_field.dart';
import '../../../../core/theme/glass_colors.dart';

class AddEditPlantScreen extends ConsumerStatefulWidget {
  final PlantModel? plant;

  /// Creates a cutting of this plant: a new plant prefilled with its
  /// species, soil and location, linked to it as the parent.
  final PlantModel? cuttingOf;

  const AddEditPlantScreen({super.key, this.plant}) : cuttingOf = null;

  const AddEditPlantScreen.cutting({super.key, required PlantModel parent})
      : plant = null,
        cuttingOf = parent;

  @override
  ConsumerState<AddEditPlantScreen> createState() => _AddEditPlantScreenState();
}

class _AddEditPlantScreenState extends ConsumerState<AddEditPlantScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nicknameCtrl;
  late final TextEditingController _speciesSearchCtrl;
  late final TextEditingController _frequencyCtrl;

  String? _selectedSpeciesId;

  /// The chosen species when it isn't in the garden yet; saving the plant
  /// creates it.
  SpeciesOption? _newSpecies;

  /// Field text of the chosen species. Once the field says something else
  /// the choice no longer stands.
  String? _selectedSpeciesText;

  String? _selectedLocationId;
  String? _selectedPotId;
  String? _selectedSoilId;
  String? _parentPlantId;
  DateTime _acquisitionDate = DateTime.now();

  bool _isFrequencyAutoFilled = false;
  bool _isSoilAutoFilled = false;

  /// The soil was picked by hand (or came with the plant).
  late bool _isSoilPicked;
  bool _saving = false;
  bool _nicknameSuggested = false;

  // Just picked or created here, for while the lists don't have them yet.
  SoilModel? _pickedSoil;
  LocationModel? _createdLocation;

  /// New plants only. Each becomes the plant's first entry of its type.
  String? _photoPath;

  /// Where [_photoPath] is, kept to clean up when the screen is disposed.
  PhotoStorage? _photoStorage;
  DateTime? _lastWatering;

  // One id each per form, so trying a failed save again can't duplicate
  // anything that was saved the first time.
  late final String _id = widget.plant?.id ?? const Uuid().v4();
  final _photoEntryId = const Uuid().v4();
  final _wateringEntryId = const Uuid().v4();
  final _createdEntryIds = <String>{};

  /// The plant itself is saved, even if an entry after it failed.
  bool _plantSaved = false;

  Object? _initial;

  Object _snapshot() => (
        _nicknameCtrl.text,
        _selectedSpeciesId,
        _newSpecies,
        // Typed without choosing anything.
        _selectedSpeciesText == null ? _speciesSearchCtrl.text : '',
        _frequencyCtrl.text,
        _selectedSoilId,
        _selectedLocationId,
        _selectedPotId,
        _parentPlantId,
        _acquisitionDate,
        _photoPath,
        _lastWatering,
      );

  bool get _isEditing => widget.plant != null;

  @override
  void initState() {
    super.initState();
    final parent = widget.cuttingOf;
    final p = widget.plant ??
        parent?.copyWith(irrigationFrequencyDays: null, nickname: '');
    _nicknameCtrl = TextEditingController(text: p?.nickname ?? '');
    _speciesSearchCtrl = TextEditingController()
      ..addListener(_dropOutdatedSpecies);
    _frequencyCtrl = TextEditingController(
      text: p?.irrigationFrequencyDays?.toString() ?? '',
    );
    _selectedSpeciesId = p?.speciesId;
    _selectedLocationId = p?.locationId;
    // A cutting doesn't start in its parent's pot.
    _selectedPotId = widget.plant?.potId;
    _selectedSoilId = p?.soilId;
    _isSoilPicked = p != null;
    _parentPlantId = widget.plant?.parentPlantId ?? parent?.id;
    _acquisitionDate = widget.plant?.acquisitionDate ?? DateTime.now();

    if (p != null && _selectedSpeciesId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final speciesList = await ref.read(speciesNotifierProvider.future);
        final match = speciesList.cast<SpeciesModel?>().firstWhere(
              (s) => s?.id == _selectedSpeciesId,
              orElse: () => null,
            );
        if (match != null && mounted) {
          setState(() => _showSpecies(match.label));
        }
      });
    }
  }

  /// Puts the chosen species' name in the field.
  void _showSpecies(String text) {
    _selectedSpeciesText = text;
    _speciesSearchCtrl.text = text;
  }

  /// Editing the field after choosing a species gives the choice up, so a
  /// plant is never saved with a species other than the one shown.
  void _dropOutdatedSpecies() {
    final text = _speciesSearchCtrl.text.trim();
    if (text == (_selectedSpeciesText ?? '')) return;
    if (_selectedSpeciesId == null && _newSpecies == null) return;
    setState(() {
      _selectedSpeciesText = null;
      _selectedSpeciesId = null;
      _newSpecies = null;
      if (_isFrequencyAutoFilled) {
        _frequencyCtrl.text = '';
        _isFrequencyAutoFilled = false;
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Once: it needs the localizations, which initState can't read.
    final parent = widget.cuttingOf;
    if (parent != null && !_nicknameSuggested) {
      _nicknameSuggested = true;
      _nicknameCtrl.text =
          context.l10n.cuttingNicknameSuggestion(parent.nickname);
    }
    _initial ??= _snapshot();
  }

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _speciesSearchCtrl.dispose();
    _frequencyCtrl.dispose();
    final photo = _photoPath;
    if (photo != null) unawaited(_photoStorage?.deletePhoto(photo));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChangesGuard(
      hasChanges: () => _snapshot() != _initial,
      listenable: Listenable.merge(
          [_nicknameCtrl, _speciesSearchCtrl, _frequencyCtrl]),
      saving: _saving,
      child: _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    final speciesAsync = ref.watch(speciesNotifierProvider);
    final locationsAsync = ref.watch(locationsNotifierProvider);
    final soilsAsync = ref.watch(soilsNotifierProvider);
    final locations = [
      ...?locationsAsync.value,
      if (_createdLocation case final created?
          when !(locationsAsync.value ?? const [])
              .any((l) => l.id == created.id))
        created,
    ];
    final plants = ref.watch(plantsNotifierProvider).value ?? const [];
    final pots = ref.watch(potsNotifierProvider).value ?? const [];
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: context.glass.fg),
        title: Text(
          _isEditing ? context.l10n.editPlant : context.l10n.newPlant,
          style: TextStyle(
            color: context.glass.fg,
            fontWeight: FontWeight.w600,
            shadows: [
              Shadow(
                color: context.glass.shadow(Colors.black45),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.glass.scrim(0.5),
                    Colors.transparent,
                    context.glass.scrim(0.3),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: speciesAsync.when(
              loading: () => Center(
                child: CircularProgressIndicator(color: context.glass.fg),
              ),
              error: (e, _) => Center(
                child: Text(
                  context.l10n.errorGeneric('$e'),
                  style: TextStyle(color: context.glass.fg),
                ),
              ),
              data: (species) => locationsAsync.when(
                loading: () => Center(
                  child: CircularProgressIndicator(color: context.glass.fg),
                ),
                error: (e, _) => Center(
                  child: Text(
                    context.l10n.errorGeneric('$e'),
                    style: TextStyle(color: context.glass.fg),
                  ),
                ),
                data: (_) => soilsAsync.when(
                  loading: () => Center(
                    child: CircularProgressIndicator(color: context.glass.fg),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      context.l10n.errorGeneric('$e'),
                      style: TextStyle(color: context.glass.fg),
                    ),
                  ),
                  data: (soils) => Theme(
                    data: _darkFormTheme(context),
                    child: Form(
                      key: _formKey,
                      child: FormScrollView(
                        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
                        children: [
                          _GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionTitle(
                                    context.l10n.sectionIdentification),
                                const SizedBox(height: 12),
                                if (!_isEditing) ...[
                                  PlantPhotoField(
                                    path: _photoPath,
                                    onPick: _pickPhoto,
                                    onRemove: _removePhoto,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                TextFormField(
                                  controller: _nicknameCtrl,
                                  textInputAction: TextInputAction.next,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  style: TextStyle(color: context.glass.fg),
                                  decoration: InputDecoration(
                                    labelText:
                                        '${context.l10n.nicknameLabel} *',
                                    hintText: context.l10n.nicknameHint,
                                    prefixIcon: const Icon(
                                        Icons.local_florist_outlined),
                                  ),
                                  validator: (v) => (v == null || v.trim().isEmpty)
                                      ? context.l10n.nicknameRequired
                                      : null,
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: SpeciesAutocomplete(
                                        localSpecies: species,
                                        controller: _speciesSearchCtrl,
                                        allowCustom: true,
                                        textInputAction: TextInputAction.done,
                                        helperText: context
                                            .l10n.speciesFieldHelper,
                                        onSelected: _onSpeciesSelected,
                                        validator: (v) => v == null ||
                                                v.trim().isEmpty
                                            ? context.l10n.speciesRequired
                                            : _selectedSpeciesId == null &&
                                                    _newSpecies == null
                                                ? context.l10n
                                                    .selectSpeciesFromList
                                                : null,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: IconButton.filled(
                                        icon: const Icon(
                                            Icons.add_circle_outline),
                                        tooltip: context.l10n.newSpecies,
                                        style: IconButton.styleFrom(
                                          backgroundColor:
                                              context.glass.tint(0.1),
                                          foregroundColor: context.glass.fg,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        onPressed: _createCustomSpecies,
                                      ),
                                    ),
                                  ],
                                ),
                                if (_newSpecies is StarterSpeciesOption) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    context.l10n.speciesSuggestionsOnPlant(
                                        _newSpecies!.popularName),
                                    style: TextStyle(
                                        color: context.glass.fgMuted,
                                        fontSize: 13),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionTitle(context.l10n.sectionCare),
                                const SizedBox(height: 12),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: SoilSelectionField(
                                        selectedSoil: [
                                          ...soils,
                                          if (_pickedSoil != null) _pickedSoil!,
                                        ]
                                            .where(
                                                (s) => s.id == _selectedSoilId)
                                            .firstOrNull,
                                        emptyLabel: context.l10n.dontKnow,
                                        isRecommended: _isSoilAutoFilled,
                                        onSoilSelected: _onSoilPicked,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: IconButton.filled(
                                        icon: const Icon(Icons.add_circle_outline),
                                        tooltip: context.l10n.newSoilType,
                                        style: IconButton.styleFrom(
                                          backgroundColor:
                                              context.glass.tint(0.1),
                                          foregroundColor: context.glass.fg,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                        onPressed: _createSoil,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _frequencyCtrl,
                                  textInputAction: TextInputAction.done,
                                  style: TextStyle(color: context.glass.fg),
                                  decoration: InputDecoration(
                                    labelText:
                                        '${context.l10n.irrigationFrequencyLabel}${_isFrequencyAutoFilled ? ' ${context.l10n.recommendedSuffix}' : ''}',
                                    hintText: context.l10n.optional,
                                    helperText:
                                        context.l10n.irrigationFrequencyHelper,
                                    helperMaxLines: 2,
                                    prefixIcon:
                                        const Icon(Icons.opacity_outlined),
                                  ),
                                  onChanged: (_) {
                                    if (_isFrequencyAutoFilled) {
                                      setState(
                                          () => _isFrequencyAutoFilled = false);
                                    }
                                  },
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return null;
                                    }
                                    final n = int.tryParse(v);
                                    if (n == null || n <= 0) {
                                      return context.l10n.positiveNumberRequired;
                                    }
                                    return null;
                                  },
                                ),
                                ValueListenableBuilder(
                                  valueListenable: _frequencyCtrl,
                                  builder: (context, value, _) => value.text
                                          .trim()
                                          .isNotEmpty
                                      ? const SizedBox.shrink()
                                      : Padding(
                                          padding:
                                              const EdgeInsets.only(top: 12),
                                          child: FrequencyQuickPicks(
                                            speciesDays: species
                                                .where((s) =>
                                                    s.id == _selectedSpeciesId)
                                                .firstOrNull
                                                ?.defaultIrrigationFrequencyDays,
                                            onPicked: (days) => _frequencyCtrl
                                                .text = '$days',
                                          ),
                                        ),
                                ),
                                if (!_isEditing) ...[
                                  const SizedBox(height: 16),
                                  LastWateringField(
                                    value: _lastWatering,
                                    onChanged: (date) =>
                                        setState(() => _lastWatering = date),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionTitle(context.l10n.sectionDetails),
                                const SizedBox(height: 12),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        // ignore: deprecated_member_use
                                        value: locations.any((l) =>
                                                l.id == _selectedLocationId)
                                            ? _selectedLocationId
                                            : null,
                                        isExpanded: true,
                                        dropdownColor: context.glass.menu,
                                        iconEnabledColor: context.glass.fgMuted,
                                        style: TextStyle(
                                            color: context.glass.fg),
                                        decoration: InputDecoration(
                                          labelText:
                                              context.l10n.locationLabel,
                                          prefixIcon: const Icon(
                                              Icons.location_on_outlined),
                                        ),
                                        items: locations
                                            .map((l) => DropdownMenuItem(
                                                  value: l.id,
                                                  child: Text(l.name),
                                                ))
                                            .toList(),
                                        onChanged: (v) => setState(
                                            () => _selectedLocationId = v),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton.filled(
                                      icon: const Icon(
                                          Icons.add_location_alt_outlined),
                                      tooltip: context.l10n.newLocation,
                                      style: IconButton.styleFrom(
                                        backgroundColor:
                                            context.glass.tint(0.1),
                                        foregroundColor: context.glass.fg,
                                      ),
                                      onPressed: _createLocation,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                PotSelectionField(
                                  selectedPot: pots
                                      .where((p) => p.id == _selectedPotId)
                                      .firstOrNull,
                                  newPotDefaults: _selectedLocationId == null
                                      ? null
                                      : PotModel(
                                          id: '',
                                          name: '',
                                          locationId: _selectedLocationId,
                                          createdAt: DateTime.now(),
                                        ),
                                  onPotSelected: (pot) => setState(() {
                                    _selectedPotId = pot?.id;
                                    // The plant goes where its pot is; the
                                    // location can still be changed after.
                                    if (pot?.locationId != null) {
                                      _selectedLocationId = pot!.locationId;
                                    }
                                  }),
                                ),
                                const SizedBox(height: 8),
                                _DatePickerTile(
                                  date: _acquisitionDate,
                                  onTap: _pickDate,
                                ),
                                ..._parentField(context, plants),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          SizedBox(
                            height: 56,
                            child: FilledButton(
                              onPressed: _saving ? null : _submit,
                              style: FilledButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: _saving
                                  ? SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: context.glass.fg,
                                      ),
                                    )
                                  : Text(
                                      _isEditing
                                          ? context.l10n.saveChanges
                                          : context.l10n.addPlant,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "Cutting of" picker. Offers every plant but this one and its
  /// descendants, which would make the lineage a cycle.
  List<Widget> _parentField(BuildContext context, List<PlantModel> plants) {
    final l10n = context.l10n;
    final excluded = lineageExclusions(widget.plant?.id, plants);
    final candidates =
        plants.where((p) => !excluded.contains(p.id)).toList();
    final current = _parentPlantId;
    if (candidates.isEmpty && current == null) return const [];

    String nameOf(PlantModel p) => p.isActive
        ? p.nickname
        : '${p.nickname} · ${p.status.label(l10n)}';
    // A removed parent (or one the list can't offer) stays selectable as is,
    // so editing other fields doesn't drop the link.
    final missingCurrent =
        current != null && candidates.every((p) => p.id != current);
    final currentPlant = plants.where((p) => p.id == current).firstOrNull;

    return [
      const SizedBox(height: 16),
      DropdownButtonFormField<String?>(
        // ignore: deprecated_member_use
        value: current,
        isExpanded: true,
        dropdownColor: context.glass.menu,
        iconEnabledColor: context.glass.fgMuted,
        style: TextStyle(color: context.glass.fg),
        decoration: InputDecoration(
          labelText: l10n.parentPlantLabel,
          helperText: l10n.parentPlantHelper,
          helperMaxLines: 2,
          prefixIcon: const Icon(Icons.call_split),
        ),
        items: [
          DropdownMenuItem<String?>(value: null, child: Text(l10n.none)),
          if (missingCurrent)
            DropdownMenuItem<String?>(
              value: current,
              child: Text(currentPlant != null
                  ? nameOf(currentPlant)
                  : l10n.parentPlantRemoved),
            ),
          for (final p in candidates)
            DropdownMenuItem<String?>(value: p.id, child: Text(nameOf(p))),
        ],
        onChanged: (v) => setState(() => _parentPlantId = v),
      ),
    ];
  }

  void _onSpeciesSelected(SpeciesOption option) {
    final saved = option is SavedSpeciesOption ? option.species : null;
    setState(() {
      _selectedSpeciesText = option.label.trim();
      _selectedSpeciesId = saved?.id;
      _newSpecies = saved == null ? option : null;

      // A frequency or soil the user filled in themselves stays.
      if (_frequencyCtrl.text.trim().isEmpty || _isFrequencyAutoFilled) {
        final days = saved?.defaultIrrigationFrequencyDays ??
            (option is StarterSpeciesOption
                ? option.starter.wateringDays
                : null);
        _frequencyCtrl.text = days?.toString() ?? '';
        _isFrequencyAutoFilled = days != null;
      }
      if (!_isSoilPicked) {
        final soils = ref.read(soilsNotifierProvider).value ?? const [];
        // A recommended soil may have been deleted since.
        final soilId = saved?.recommendedSoilIds
            .where((id) => soils.any((s) => s.id == id))
            .firstOrNull;
        if (soilId != null) _selectedSoilId = soilId;
        _isSoilAutoFilled = soilId != null;
      }
    });
  }

  Future<void> _createCustomSpecies() async {
    // What was typed while looking for the species names the new one.
    final typed = _selectedSpeciesText == null ? _speciesSearchCtrl.text : '';
    final created = await Navigator.push<SpeciesModel>(
      context,
      MaterialPageRoute(
        builder: (_) => AddSpeciesScreen(
            initialName: toBeginningOfSentenceCase(typed.trim())),
      ),
    );
    if (created == null || !mounted) return;

    _speciesSearchCtrl.text = created.label;
    _onSpeciesSelected(SavedSpeciesOption(created));
  }

  void _onSoilPicked(SoilModel? soil) {
    setState(() {
      _pickedSoil = soil;
      _selectedSoilId = soil?.id;
      _isSoilAutoFilled = false;
      _isSoilPicked = true;
    });
  }

  Future<void> _createSoil() async {
    final created = await Navigator.push<SoilModel>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditSoilScreen()),
    );
    if (created != null && mounted) _onSoilPicked(created);
  }

  Future<void> _createLocation() async {
    final created = await Navigator.push<LocationModel>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditLocationScreen()),
    );
    if (created == null || !mounted) return;
    setState(() {
      _createdLocation = created;
      _selectedLocationId = created.id;
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await ref.read(photoPickerProvider).pick(source);
      if (picked.isEmpty || !mounted) return;
      final storage = ref.read(photoStorageProvider);
      _photoStorage = storage;
      final stored = await storage.savePhoto(File(picked.first));
      if (!mounted) {
        await storage.deletePhoto(stored);
        return;
      }
      setState(() => _photoPath = stored);
    } on PlatformException {
      // No permission, or no app to take it with.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.photoPickFailed)),
      );
    }
  }

  Future<void> _removePhoto() async {
    final path = _photoPath;
    setState(() => _photoPath = null);
    if (path != null) await _photoStorage?.deletePhoto(path);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _acquisitionDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _acquisitionDate = picked);
  }

  Future<void> _submit() async {
    if (!validateAndReveal(_formKey)) return;

    setState(() => _saving = true);
    try {
      String finalSpeciesId;
      if (_selectedSpeciesId != null) {
        finalSpeciesId = _selectedSpeciesId!;
      } else {
        finalSpeciesId = await ref
            .read(speciesNotifierProvider.notifier)
            .getOrCreateFromExternal(
              popularName: _newSpecies!.popularName,
              scientificName: _newSpecies!.scientificName,
              starter: switch (_newSpecies) {
                StarterSpeciesOption(:final starter) => starter,
                _ => null,
              },
            );
      }

      final frequencyText = _frequencyCtrl.text.trim();
      // A second try after an entry failed: the watering may be in already.
      final stored = _plantSaved
          ? await ref.read(plantsRepositoryProvider).getById(_id)
          : widget.plant;
      final plant = PlantModel(
        id: _id,
        speciesId: finalSpeciesId,
        nickname: _nicknameCtrl.text.trim(),
        soilId: _selectedSoilId ?? SoilModel.notInformedId,
        irrigationFrequencyDays:
            frequencyText.isEmpty ? null : int.parse(frequencyText),
        acquisitionDate: _acquisitionDate,
        locationId: _selectedLocationId,
        potId: _selectedPotId,
        lastIrrigatedAt: stored?.lastIrrigatedAt,
        lastPesticideAppliedAt: widget.plant?.lastPesticideAppliedAt,
        pesticideReapplicationDays: widget.plant?.pesticideReapplicationDays,
        status: widget.plant?.status ?? PlantStatus.active,
        statusChangedAt: widget.plant?.statusChangedAt,
        parentPlantId: _parentPlantId,
        coverPhotoId: widget.plant?.coverPhotoId,
        createdAt: stored?.createdAt ?? DateTime.now(),
      );

      await ref.read(plantsNotifierProvider.notifier).save(plant);
      _plantSaved = true;
      if (!_isEditing) await _saveFirstEntries();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showSaveError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Puts the last watering and the photo in the new plant's diary. The
  /// watering goes as an entry because the plant's last watering is worked
  /// out from them.
  Future<void> _saveFirstEntries() async {
    final now = DateTime.now();
    final lastWatering = _lastWatering;
    if (lastWatering != null) {
      // A past day has no known time: midday stays on it in any timezone
      // nearby.
      final isToday = DateUtils.isSameDay(lastWatering, now);
      await _createOnce(EntryModel(
        id: _wateringEntryId,
        plantId: _id,
        date: isToday ? now : lastWatering.add(const Duration(hours: 12)),
        type: EntryType.irrigation,
        createdAt: now,
      ));
    }
    final photo = _photoPath;
    if (photo != null) {
      await _createOnce(EntryModel(
        id: _photoEntryId,
        plantId: _id,
        date: now,
        photoPath: photo,
        type: EntryType.observation,
        createdAt: now,
      ));
      // The entry's from now on.
      _photoPath = null;
    }
  }

  Future<void> _createOnce(EntryModel entry) async {
    if (_createdEntryIds.contains(entry.id)) return;
    try {
      await ref.read(entryMutationsProvider).create(entry);
    } catch (_) {
      // It may be in, with only a step after it having failed.
      final repository = ref.read(entriesRepositoryProvider);
      if (await repository.getById(entry.id) == null) rethrow;
    }
    _createdEntryIds.add(entry.id);
  }
}

ThemeData _darkFormTheme(BuildContext context) {
  final base = Theme.of(context);
  final primary = base.colorScheme.primary;
  OutlineInputBorder border([Color? color]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color ?? context.glass.outline),
      );

  return base.copyWith(
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: context.glass.tint(0.05),
      labelStyle: TextStyle(color: context.glass.fgMuted),
      floatingLabelStyle: TextStyle(color: primary),
      hintStyle: TextStyle(color: context.glass.fgAlpha(0.4)),
      helperStyle: TextStyle(color: context.glass.fgSubtle),
      prefixIconColor: context.glass.fgMuted,
      suffixIconColor: context.glass.fgMuted,
      iconColor: context.glass.fgMuted,
      border: border(),
      enabledBorder: border(),
      focusedBorder: border(primary),
      errorBorder: border(base.colorScheme.error),
      focusedErrorBorder: border(base.colorScheme.error),
      errorStyle: TextStyle(color: base.colorScheme.error),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: primary,
      selectionColor: primary.withValues(alpha: 0.4),
      selectionHandleColor: primary,
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: context.glass.fg,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;

  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.glass.scrim(0.3),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.glass.tint(0.1)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DatePickerTile({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: context.glass.tint(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.glass.outline),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  color: context.glass.fgMuted, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.acquisitionDateLabel,
                      style:
                          TextStyle(color: context.glass.fgMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat.yMd(context.l10n.localeName).format(date),
                      style: TextStyle(
                        color: context.glass.fg,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: context.glass.fgFaint),
            ],
          ),
        ),
      ),
    );
  }
}
