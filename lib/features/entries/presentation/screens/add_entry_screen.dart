import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/storage/photo_picker.dart';
import '../../../../core/storage/photo_storage.dart';
import '../../../../core/storage/photo_storage_provider.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../../entries/domain/entry_details.dart';
import '../../../entries/domain/entry_model.dart';
import '../../../entries/presentation/providers/carencia_providers.dart';
import '../../../entries/presentation/providers/entries_providers.dart';
import '../../../reminders/domain/reminder_model.dart';
import '../../../reminders/presentation/providers/reminders_providers.dart';
import '../widgets/entry_forms/entry_date_section.dart';
import '../widgets/entry_forms/entry_form_data.dart';
import '../widgets/entry_forms/entry_form_widgets.dart';
import '../widgets/entry_forms/entry_note_section.dart';
import '../widgets/entry_forms/entry_photo_picking.dart';
import '../widgets/entry_forms/entry_photo_section.dart';
import '../widgets/entry_forms/entry_type_fields.dart';
import '../widgets/entry_forms/entry_type_selector.dart';
import '../widgets/harvest_carencia_dialog.dart';
import '../../../../core/theme/glass_colors.dart';

class AddEntryScreen extends ConsumerStatefulWidget {
  /// One entry is created per plant; with a single id this is the regular
  /// "new entry" flow, with several it acts as a bulk entry for all of them.
  final List<String> plantIds;

  /// Entry type preselected when the screen opens (defaults to observation).
  final EntryType? initialType;

  /// When set, only these types can be picked (e.g. potCompatibleEntryTypes
  /// for an entry recorded for a whole pot).
  final Set<EntryType>? allowedTypes;

  /// Replaces the default title.
  final String? title;

  /// When set, gives the plants at save time instead of [plantIds] (which
  /// then only sizes the button), e.g. the plants in a pot right then.
  final Future<List<String>> Function()? resolvePlantIds;

  AddEntryScreen({super.key, required String plantId, this.initialType})
      : plantIds = [plantId],
        allowedTypes = null,
        title = null,
        resolvePlantIds = null;

  const AddEntryScreen.bulk({
    super.key,
    required this.plantIds,
    this.initialType,
    this.allowedTypes,
    this.title,
    this.resolvePlantIds,
  });

  @override
  ConsumerState<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends ConsumerState<AddEntryScreen> {
  final _noteCtrl = TextEditingController();
  final _data = EntryFormData();
  late final String _initialData = _data.snapshot();

  late EntryType _type = _initialType;

  EntryType get _initialType {
    final type = widget.initialType ?? EntryType.observation;
    final allowed = widget.allowedTypes;
    if (allowed == null || allowed.contains(type)) return type;
    return allowed.contains(EntryType.observation)
        ? EntryType.observation
        : allowed.first;
  }

  /// When the care was done; null for now.
  DateTime? _date;

  // Saved copies of the picked photos, in order; the first one is the
  // entry's own photo.
  final List<String> _photoPaths = [];

  // Recurring reminder of the care being recorded (reminderEntryTypes only).
  // Prefilled with the plant's current enabled reminder of that type; a
  // single plant only, since bulk plants may each have a different one.
  final _reminderCtrl = TextEditingController();
  Map<EntryType, ReminderModel>? _existingReminders;

  bool _saving = false;
  bool _submitted = false;
  bool _showFieldErrors = false;
  late final PhotoStorage _photoStorage;

  @override
  void initState() {
    super.initState();
    _photoStorage = ref.read(photoStorageProvider);
    _initialData;
    if (widget.plantIds.length == 1) {
      ref.listenManual(plantRemindersProvider(widget.plantIds.single),
          (_, next) {
        final statuses = next.value;
        if (statuses == null) return;
        final firstLoad = _existingReminders == null;
        _existingReminders = {
          for (final s in statuses)
            if (s.reminder.enabled) s.reminder.entryType: s.reminder,
        };
        if (firstLoad && _reminderCtrl.text.isEmpty) _prefillReminder();
      }, fireImmediately: true);
    }
  }

  void _prefillReminder() => _reminderCtrl.text = _prefilledReminder;

  String get _prefilledReminder =>
      '${_existingReminders?[_type]?.intervalDays ?? ''}';

  /// The type alone is no work to lose.
  bool get _hasChanges =>
      _photoPaths.isNotEmpty ||
      _date != null ||
      _noteCtrl.text.trim().isNotEmpty ||
      (_hasReminderField && _reminderCtrl.text != _prefilledReminder) ||
      _data.snapshot() != _initialData;

  bool get _hasReminderField => reminderEntryTypes.contains(_type);

  /// The typed reminder interval, rounded; null when blank.
  int? get _reminderIntervalDays => _hasReminderField
      ? double.tryParse(_reminderCtrl.text.replaceAll(',', '.'))?.round()
      : null;

  bool get _hasReminderError {
    final days = _reminderIntervalDays;
    return _reminderCtrl.text.trim().isNotEmpty &&
        _hasReminderField &&
        (days == null || days < 1 || days > maxReminderIntervalDays);
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    _data.dispose();
    _reminderCtrl.dispose();
    if (!_submitted) {
      for (final path in _photoPaths) {
        _photoStorage.deletePhoto(path);
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => UnsavedChangesGuard(
        hasChanges: () => _hasChanges,
        listenable:
            Listenable.merge([_noteCtrl, _reminderCtrl, _data.typing]),
        saving: _saving,
        child: _buildScreen(context),
      );

  Widget _buildScreen(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: context.glass.fg),
        title: Text(
          widget.title ??
              (widget.plantIds.length > 1
                  ? context.l10n.newBulkEntryTitle(widget.plantIds.length)
                  : context.l10n.newEntryTitle),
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
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
              children: [
                EntryGlassCard(
                  child: EntryTypeSelector(
                    allowedTypes: widget.allowedTypes,
                    selectedType: _type,
                    onSelected: (t) => setState(() {
                      _type = t;
                      _showFieldErrors = false;
                      _prefillReminder();
                    }),
                  ),
                ),
                if (hasEntryTypeFields(_type)) ...[
                  const SizedBox(height: 16),
                  EntryGlassCard(
                    child: _hasReminderField
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildTypeFields(),
                              const SizedBox(height: 16),
                              _buildReminderField(),
                            ],
                          )
                        : _buildTypeFields(),
                  ),
                ],
                const SizedBox(height: 16),
                EntryGlassCard(
                  child: EntryDateSection(
                    date: _date,
                    onChanged: (d) => setState(() => _date = d),
                  ),
                ),
                const SizedBox(height: 16),
                EntryGlassCard(
                  child: EntryNoteSection(controller: _noteCtrl, type: _type),
                ),
                const SizedBox(height: 16),
                EntryGlassCard(
                  child: EntryPhotoSection(
                    photoPaths: _photoPaths,
                    onRemove: (i) {
                      final path = _photoPaths[i];
                      setState(() => _photoPaths.removeAt(i));
                      _photoStorage.deletePhoto(path);
                    },
                    onPick: _pickPhotos,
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
                            widget.plantIds.length > 1
                                ? context.l10n
                                    .saveEntryForPlants(widget.plantIds.length)
                                : context.l10n.saveEntry,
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
        ],
      ),
    );
  }

  Widget _buildTypeFields() => EntryTypeFields(
        type: _type,
        data: _data,
        showErrors: _showFieldErrors,
        onChanged: () => setState(() {}),
      );

  Widget _buildReminderField() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EntryNumericField(
          controller: _reminderCtrl,
          label: l10n.entryReminderLabel,
          suffix: l10n.daysSuffix,
          hint: '30',
          hasError: _showFieldErrors && _hasReminderError,
          errorText: _showFieldErrors && _hasReminderError
              ? l10n.reminderIntervalInvalid
              : null,
          onChanged: _refreshFieldErrors,
        ),
        const SizedBox(height: 4),
        EntryHintText(l10n.entryReminderHint),
      ],
    );
  }

  // Re-validates a required field as it is typed, once errors are shown.
  void _refreshFieldErrors(String _) {
    if (_showFieldErrors) setState(() {});
  }

  Future<void> _pickPhotos(ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    final (paths: saved, :error) = await pickEntryPhotos(
      picker: ref.read(photoPickerProvider),
      storage: _photoStorage,
      source: source,
      room: maxEntryPhotos - _photoPaths.length,
      l10n: context.l10n,
    );
    if (error != null && messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
    if (!mounted) {
      // The screen is gone, along with the chance to save them.
      for (final path in saved) {
        await _photoStorage.deletePhoto(path);
      }
      return;
    }
    setState(() => _photoPaths.addAll(saved));
  }

  Future<void> _submit() async {
    if (_data.hasError(_type) || _hasReminderError) {
      setState(() => _showFieldErrors = true);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final errorColor = Theme.of(context).colorScheme.error;
    // Copies made for the extra plants of a bulk entry, dropped if it fails.
    final extraCopies = <String>[];
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final date = _date ?? now;
      final details = _data.details(_type);
      final plantIds =
          await widget.resolvePlantIds?.call() ?? widget.plantIds;
      if (plantIds.isEmpty) {
        if (mounted) Navigator.pop(context);
        return;
      }

      // Harvesting a plant still in carência needs a confirmation, and the
      // entry keeps a mark of it.
      var inCarencia = const <String>{};
      if (_type == EntryType.harvest) {
        final affected = await ref
            .read(carenciaCheckerProvider)
            .plantsInCarencia(plantIds, date);
        if (affected.isNotEmpty) {
          if (!mounted) return;
          // The dialog is modal; no spinner behind it.
          setState(() => _saving = false);
          final confirmed = await confirmHarvestDuringCarencia(
            context,
            affected,
            bulk: plantIds.length > 1,
          );
          if (!confirmed || !mounted) return;
          setState(() => _saving = true);
          inCarencia = {for (final p in affected) p.plantId};
        }
      }

      final note =
          _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim();
      final mutations = ref.read(entryMutationsProvider);
      final entries = <EntryModel>[];
      for (var i = 0; i < plantIds.length; i++) {
        final plantId = plantIds[i];
        final entryDetails = details is HarvestDetails
            ? details.copyWith(duringCarencia: inCarencia.contains(plantId))
            : details;
        // Each entry owns its photo files (deleting an entry deletes them),
        // so extra plants get their own copies of the picked photos.
        final photoPaths = i == 0
            ? _photoPaths
            : [
                for (final path in _photoPaths)
                  await _copyPhoto(path, extraCopies),
              ];
        final entry = EntryModel(
          id: const Uuid().v4(),
          plantId: plantId,
          date: date,
          photoPath: photoPaths.firstOrNull,
          extraPhotos: [
            for (final path in photoPaths.skip(1))
              EntryPhoto(id: const Uuid().v4(), path: path),
          ],
          note: note,
          type: _type,
          numericValue: _data.numericValue(_type),
          extraData: entryDetails?.encode(),
          createdAt: now,
        );
        entries.add(entry);
      }
      await mutations.createMany(entries,
          reminderIntervalDays: _reminderIntervalDays);
      _submitted = true;
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('[AddEntryScreen] $e');
      for (final path in extraCopies) {
        await _photoStorage.deletePhoto(path);
      }
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(
          content: Text(l10n.entrySaveFailed),
          backgroundColor: errorColor,
        ));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<String> _copyPhoto(String path, List<String> copies) async {
    final copy = await _photoStorage.savePhoto(File(path));
    copies.add(copy);
    return copy;
  }
}
