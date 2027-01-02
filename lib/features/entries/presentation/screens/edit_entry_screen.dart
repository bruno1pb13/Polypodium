import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/storage/photo_picker.dart';
import '../../../../core/storage/photo_storage.dart';
import '../../../../core/storage/photo_storage_provider.dart';
import '../../../../core/theme/glass_colors.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../data/entries_repository.dart';
import '../../domain/entry_details.dart';
import '../../domain/entry_model.dart';
import '../providers/carencia_providers.dart';
import '../providers/entries_providers.dart';
import '../widgets/entry_forms/entry_date_section.dart';
import '../widgets/entry_forms/entry_form_data.dart';
import '../widgets/entry_forms/entry_form_widgets.dart';
import '../widgets/entry_forms/entry_note_section.dart';
import '../widgets/entry_forms/entry_photo_picking.dart';
import '../widgets/entry_forms/entry_photo_section.dart';
import '../widgets/entry_forms/entry_type_fields.dart';
import '../widgets/harvest_carencia_dialog.dart';

/// Edits the date, data, note and photos of an existing entry. Its type
/// stays as recorded, and so does what it moved when it was created (the
/// soil and pot of a repotting): undoing that is a new repotting.
class EditEntryScreen extends ConsumerStatefulWidget {
  final EntryModel entry;

  const EditEntryScreen({super.key, required this.entry});

  @override
  ConsumerState<EditEntryScreen> createState() => _EditEntryScreenState();
}

class _EditEntryScreenState extends ConsumerState<EditEntryScreen> {
  late final _noteCtrl = TextEditingController(text: widget.entry.note);

  late DateTime _date = widget.entry.date;
  late final _data = EntryFormData.of(widget.entry);

  // The fields as they were opened: untouched ones aren't written back.
  late final _initialDetails = _data.details(widget.entry.type);
  late final _initialValue = _data.numericValue(widget.entry.type);
  late final String _initialData = _data.snapshot();
  bool _showFieldErrors = false;

  // The entry's photos as edited, in order: kept ones by their current
  // path, picked ones by their saved copy.
  late final List<String> _photoPaths = [
    for (final p in widget.entry.photos) p.path,
  ];

  // Saved copies of the photos picked here, deleted unless saved.
  final Set<String> _newPhotoPaths = {};

  bool _saving = false;
  bool _submitted = false;
  late final PhotoStorage _photoStorage;

  @override
  void initState() {
    super.initState();
    _photoStorage = ref.read(photoStorageProvider);
    _initialDetails;
    _initialValue;
    _initialData;
  }

  bool get _hasChanges =>
      _date != widget.entry.date ||
      _noteCtrl.text != (widget.entry.note ?? '') ||
      !listEquals(
          _photoPaths, [for (final p in widget.entry.photos) p.path]) ||
      _data.snapshot() != _initialData;

  @override
  void dispose() {
    _noteCtrl.dispose();
    _data.dispose();
    if (!_submitted) {
      for (final path in _newPhotoPaths) {
        _photoStorage.deletePhoto(path);
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => UnsavedChangesGuard(
        hasChanges: () => _hasChanges,
        listenable:
            Listenable.merge([_noteCtrl, _data.typing]),
        saving: _saving,
        child: _buildScreen(context),
      );

  Widget _buildScreen(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final entry = widget.entry;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: context.glass.fg),
        title: Text(
          context.l10n.editEntry,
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
                if (!hasEntryTypeFields(entry.type)) ...[
                  EntryGlassCard(
                    child: EntrySectionTitle(
                      emoji: entry.type.emoji,
                      label: entry.type.label(context.l10n),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                EntryGlassCard(
                  child: EntryDateSection(
                    date: _date,
                    quickChoices: false,
                    onChanged: (d) => setState(() => _date = d ?? _date),
                  ),
                ),
                if (hasEntryTypeFields(entry.type)) ...[
                  const SizedBox(height: 16),
                  EntryGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EntryTypeFields(
                          type: entry.type,
                          data: _data,
                          showErrors: _showFieldErrors,
                          onChanged: () => setState(() {}),
                          recorded: true,
                        ),
                        if (entry.type == EntryType.repotting) ...[
                          const SizedBox(height: 16),
                          _RecordedMoves(
                              details: entry.details as RepottingDetails?),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                EntryGlassCard(
                  child:
                      EntryNoteSection(controller: _noteCtrl, type: entry.type),
                ),
                const SizedBox(height: 16),
                EntryGlassCard(
                  child: EntryPhotoSection(
                    photoPaths: _photoPaths,
                    onRemove: (i) {
                      final path = _photoPaths[i];
                      setState(() => _photoPaths.removeAt(i));
                      // A kept photo goes only once the edit is saved.
                      if (_newPhotoPaths.remove(path)) {
                        _photoStorage.deletePhoto(path);
                      }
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
                            context.l10n.saveChanges,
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
    setState(() {
      _photoPaths.addAll(saved);
      _newPhotoPaths.addAll(saved);
    });
  }

  /// The type-specific columns to write, or null when left as they were.
  EntryData? _editedData({bool? duringCarencia}) {
    final type = widget.entry.type;
    var details = _data.details(type);
    if (details is HarvestDetails && duringCarencia != null) {
      details = details.copyWith(duringCarencia: duringCarencia);
    }
    final value = _data.numericValue(type);
    if (details == _initialDetails && value == _initialValue) return null;
    return (
      numericValue: value,
      extraData:
          EntryDetails.rewrite(widget.entry.extraData, _initialDetails, details),
    );
  }

  Future<void> _submit() async {
    final entry = widget.entry;
    if (_data.hasError(entry.type)) {
      setState(() => _showFieldErrors = true);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final errorColor = Theme.of(context).colorScheme.error;
    setState(() => _saving = true);
    try {
      final moved = _date != entry.date;
      // On another day, the harvest may be in or out of a carência.
      bool? duringCarencia;
      if (moved && entry.type == EntryType.harvest) {
        final affected = await ref
            .read(carenciaCheckerProvider)
            .plantsInCarencia([entry.plantId], _date);
        duringCarencia = affected.isNotEmpty;
        if (duringCarencia) {
          if (!mounted) return;
          setState(() => _saving = false);
          final confirmed = await confirmHarvestDuringCarencia(
              context, affected,
              bulk: false);
          if (!confirmed || !mounted) return;
          setState(() => _saving = true);
        }
      }
      final note = _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim();
      await ref.read(entryMutationsProvider).edit(
            widget.entry.id,
            note: note,
            photoPaths: _photoPaths,
            newPhotoPaths: _newPhotoPaths,
            date: moved ? _date : null,
            data: _editedData(duringCarencia: duringCarencia),
          );
      _submitted = true;
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('[EditEntryScreen] $e');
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
}

/// What a repotting moved, read-only, and why it can't be edited.
class _RecordedMoves extends StatelessWidget {
  const _RecordedMoves({required this.details});

  final RepottingDetails? details;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final soil = details?.newSoilName;
    final pot = details?.toPotName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (icon, label, value) in [
          (Icons.terrain_outlined, l10n.newSoilLabel, soil),
          (Icons.move_down_outlined, l10n.potLabel, pot),
        ])
          if (value != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: context.glass.fgMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$label: $value',
                      style: TextStyle(color: context.glass.fg),
                    ),
                  ),
                  Icon(Icons.lock_outline,
                      size: 18, color: context.glass.fgMuted),
                ],
              ),
            ),
        EntryHintText(l10n.repottingMovesLocked),
      ],
    );
  }
}
