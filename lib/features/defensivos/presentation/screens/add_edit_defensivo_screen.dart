import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/storage/catalog_image_picker.dart';
import '../../../../core/storage/photo_storage.dart';
import '../../../../core/storage/photo_storage_provider.dart';
import '../../../../core/widgets/form_scroll_view.dart';
import '../../../../core/widgets/save_error.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../domain/defensivo_model.dart';
import '../providers/defensivos_providers.dart';
import '../../../../core/theme/glass_colors.dart';

class AddEditDefensivoScreen extends ConsumerStatefulWidget {
  final DefensivoModel? defensivo;

  const AddEditDefensivoScreen({super.key, this.defensivo});

  @override
  ConsumerState<AddEditDefensivoScreen> createState() =>
      _AddEditDefensivoScreenState();
}

class _AddEditDefensivoScreenState
    extends ConsumerState<AddEditDefensivoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _compositionCtrl;
  late final TextEditingController _carenciaCtrl;
  late final TextEditingController _customCategoryCtrl;
  DefensivoCategory? _category;
  String? _imagePath;
  bool _saving = false;
  bool _submitted = false;
  late final PhotoStorage _photoStorage;

  /// One id per form, so trying a failed save again can't duplicate it.
  late final String _id = widget.defensivo?.id ?? const Uuid().v4();
  late final Object _initial;

  bool get _isEditing => widget.defensivo != null;

  Object _snapshot() => (
        _nameCtrl.text,
        _compositionCtrl.text,
        _carenciaCtrl.text,
        _customCategoryCtrl.text,
        _category,
        _imagePath,
      );

  @override
  void initState() {
    super.initState();
    _photoStorage = ref.read(photoStorageProvider);
    _nameCtrl = TextEditingController(text: widget.defensivo?.name ?? '');
    _compositionCtrl =
        TextEditingController(text: widget.defensivo?.composition ?? '');
    _carenciaCtrl = TextEditingController(
        text: widget.defensivo?.carenciaDays?.toString() ?? '');
    _customCategoryCtrl = TextEditingController(
        text: widget.defensivo?.customCategoryLabel ?? '');
    _category = widget.defensivo?.category;
    _imagePath = widget.defensivo?.imagePath;
    _initial = _snapshot();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _compositionCtrl.dispose();
    _carenciaCtrl.dispose();
    _customCategoryCtrl.dispose();
    // A save still running may yet store the new image's path.
    if (!_submitted && !_saving) _deleteUnsavedImage(_imagePath);
    super.dispose();
  }

  /// Deletes [path] if it was picked on this form. The image the defensivo
  /// was opened with stays until a save replaces it.
  Future<void> _deleteUnsavedImage(String? path) async {
    if (path == null || path == widget.defensivo?.imagePath) return;
    await _photoStorage.deletePhoto(path);
  }

  Future<void> _pickImage() async {
    final String savedPath;
    try {
      final picked = await ref.read(catalogImagePickerProvider)();
      if (picked == null) return;
      savedPath = await _photoStorage.savePhoto(File(picked));
    } catch (e) {
      if (mounted) showSaveError(context, e);
      return;
    }
    if (!mounted) {
      await _photoStorage.deletePhoto(savedPath);
      return;
    }
    final oldPath = _imagePath;
    setState(() => _imagePath = savedPath);
    await _deleteUnsavedImage(oldPath);
  }

  Future<void> _submit() async {
    if (!validateAndReveal(_formKey)) return;

    setState(() => _saving = true);
    try {
      final defensivo = DefensivoModel(
        id: _id,
        name: _nameCtrl.text.trim(),
        category: _category,
        customCategoryLabel: _category == DefensivoCategory.custom
            ? (_customCategoryCtrl.text.trim().isEmpty
                ? null
                : _customCategoryCtrl.text.trim())
            : null,
        composition: _compositionCtrl.text.trim().isEmpty
            ? null
            : _compositionCtrl.text.trim(),
        carenciaDays: int.tryParse(_carenciaCtrl.text.trim()),
        imagePath: _imagePath,
        createdAt: widget.defensivo?.createdAt ?? DateTime.now(),
      );

      await ref.read(defensivosNotifierProvider.notifier).save(defensivo);
      _submitted = true;
      await _deleteReplacedImage();
      if (mounted) Navigator.pop(context, defensivo);
    } catch (e) {
      if (mounted) showSaveError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Only once the record points at the new image. A leftover file is no
  /// reason to report the save as failed.
  Future<void> _deleteReplacedImage() async {
    final original = widget.defensivo?.imagePath;
    if (original == null || original == _imagePath) return;
    try {
      await _photoStorage.deletePhoto(original);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChangesGuard(
      hasChanges: () => _snapshot() != _initial,
      listenable: Listenable.merge([
        _nameCtrl,
        _compositionCtrl,
        _carenciaCtrl,
        _customCategoryCtrl,
      ]),
      saving: _saving,
      child: _buildScreen(context),
    );
  }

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
          _isEditing ? context.l10n.editDefensivo : context.l10n.newDefensivo,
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
            child: Theme(
              data: _darkFormTheme(context),
              child: Form(
                key: _formKey,
                child: FormScrollView(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
                  children: [
                    _GlassCard(
                      child: Column(
                        children: [
                          Center(
                            child: Semantics(
                              container: true,
                              button: true,
                              label: context.l10n.changeImage,
                              child: GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  width: 160,
                                  height: 160,
                                  decoration: BoxDecoration(
                                    color: context.glass.tint(0.1),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                        color:
                                            context.glass.tint(0.2)),
                                    image: _imagePath != null
                                        ? DecorationImage(
                                            image: FileImage(File(_imagePath!)),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: _imagePath == null
                                      ? Icon(
                                          Icons.add_a_photo_outlined,
                                          size: 48,
                                          color: context.glass.fgMuted,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            context.l10n.tapToChangeImage,
                            style: TextStyle(
                                fontSize: 12, color: context.glass.fgMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTitle(context.l10n.sectionInformation),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _nameCtrl,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.sentences,
                            style: TextStyle(color: context.glass.fg),
                            decoration: InputDecoration(
                              labelText: '${context.l10n.defensivoNameLabel} *',
                              hintText: context.l10n.defensivoNameHint,
                              prefixIcon: const Icon(Icons.science_outlined),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? context.l10n.nameRequired
                                : null,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            context.l10n.defensivoCategoryLabel,
                            style: TextStyle(
                                color: context.glass.fgMuted, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: DefensivoCategory.values.map((c) {
                              final selected = _category == c;
                              return ChoiceChip(
                                label: Text(c.label(context.l10n)),
                                selected: selected,
                                onSelected: (_) => setState(
                                    () => _category = selected ? null : c),
                                backgroundColor:
                                    context.glass.scrim(0.2),
                                selectedColor:
                                    Theme.of(context).colorScheme.primary,
                                showCheckmark: false,
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : context.glass.fgMuted,
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: selected
                                        ? context.glass.tint(0.3)
                                        : context.glass.tint(0.12),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          if (_category == DefensivoCategory.custom) ...[
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _customCategoryCtrl,
                              textInputAction: TextInputAction.next,
                              style: TextStyle(color: context.glass.fg),
                              decoration: InputDecoration(
                                labelText:
                                    context.l10n.defensivoCustomCategoryLabel,
                                hintText:
                                    context.l10n.defensivoCustomCategoryHint,
                                prefixIcon: const Icon(Icons.label_outline),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _compositionCtrl,
                            style: TextStyle(color: context.glass.fg),
                            decoration: InputDecoration(
                              labelText: context.l10n.defensivoCompositionLabel,
                              hintText: context.l10n.defensivoCompositionHint,
                              prefixIcon: const Icon(Icons.layers_outlined),
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _carenciaCtrl,
                            textInputAction: TextInputAction.done,
                            style: TextStyle(color: context.glass.fg),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              labelText: context.l10n.defensivoCarenciaLabel,
                              hintText: context.l10n.defensivoCarenciaHint,
                              suffixText: context.l10n.daysSuffix,
                              prefixIcon: const Icon(Icons.event_repeat),
                            ),
                          ),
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
                                    : context.l10n.createDefensivo,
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
        ],
      ),
    );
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
