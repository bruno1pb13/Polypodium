import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/storage/catalog_image_picker.dart';
import '../../../../core/widgets/form_scroll_view.dart';
import '../../../../core/widgets/save_error.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../domain/soil_model.dart';
import '../providers/soils_providers.dart';
import '../../../../core/theme/glass_colors.dart';

/// Creates or edits a soil. Pops with the saved [SoilModel].
class AddEditSoilScreen extends ConsumerStatefulWidget {
  final SoilModel? soil;

  const AddEditSoilScreen({super.key, this.soil});

  @override
  ConsumerState<AddEditSoilScreen> createState() => _AddEditSoilScreenState();
}

class _AddEditSoilScreenState extends ConsumerState<AddEditSoilScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _compositionCtrl;
  late final TextEditingController _sourceCtrl;
  String? _imagePath;
  bool _saving = false;

  /// One id per form, so trying a failed save again can't duplicate it.
  late final String _id = widget.soil?.id ?? const Uuid().v4();
  late final Object _initial;

  bool get _isEditing => widget.soil != null;

  Object _snapshot() => (
        _nameCtrl.text,
        _compositionCtrl.text,
        _sourceCtrl.text,
        _imagePath,
      );
  bool get _isAssetImage => _imagePath?.startsWith('assets/') ?? false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.soil?.name ?? '');
    _compositionCtrl =
        TextEditingController(text: widget.soil?.composition ?? '');
    _sourceCtrl = TextEditingController(text: widget.soil?.imageSource ?? '');
    _imagePath = widget.soil?.imagePath;
    _initial = _snapshot();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _compositionCtrl.dispose();
    _sourceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final String? picked;
    try {
      picked = await ref.read(catalogImagePickerProvider)();
    } catch (e) {
      if (mounted) showSaveError(context, e);
      return;
    }
    if (picked == null || !mounted) return;
    setState(() {
      _imagePath = picked;
      _sourceCtrl.clear();
    });
  }

  Future<void> _submit() async {
    if (!validateAndReveal(_formKey)) return;

    setState(() => _saving = true);
    File? copiedImage;
    try {
      String? finalImagePath = _imagePath;

      // Se a imagem mudou e não é um asset, salvar no diretório do app
      if (_imagePath != null &&
          !_imagePath!.startsWith('assets/') &&
          _imagePath != widget.soil?.imagePath) {
        final dir = await getApplicationDocumentsDirectory();
        final name = '${const Uuid().v4()}${p.extension(_imagePath!)}';
        final savedFile = await File(_imagePath!).copy(p.join(dir.path, name));
        finalImagePath = savedFile.path;
        copiedImage = savedFile;
      }

      final soil = SoilModel(
        id: _id,
        name: _nameCtrl.text.trim(),
        composition: _compositionCtrl.text.trim().isEmpty
            ? null
            : _compositionCtrl.text.trim(),
        imagePath: finalImagePath,
        imageSource:
            _sourceCtrl.text.trim().isEmpty ? null : _sourceCtrl.text.trim(),
        createdAt: widget.soil?.createdAt ?? DateTime.now(),
      );

      await ref.read(soilsNotifierProvider.notifier).save(soil);
      if (mounted) Navigator.pop(context, soil);
    } catch (e) {
      // Nothing points at the copy; trying again makes a new one.
      copiedImage?.delete().ignore();
      if (mounted) showSaveError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChangesGuard(
      hasChanges: () => _snapshot() != _initial,
      listenable:
          Listenable.merge([_nameCtrl, _compositionCtrl, _sourceCtrl]),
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
          _isEditing ? context.l10n.editSoil : context.l10n.newSoil,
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
                                        color: context.glass.tint(0.2)),
                                    image: _imagePath != null
                                        ? DecorationImage(
                                            image: _imagePath!.startsWith('assets/')
                                                ? AssetImage(_imagePath!)
                                                    as ImageProvider
                                                : FileImage(File(_imagePath!)),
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
                          if (_isAssetImage && _sourceCtrl.text.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              context.l10n.imageSource(_sourceCtrl.text),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: context.glass.fgFaint,
                                  fontStyle: FontStyle.italic),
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
                          _SectionTitle(context.l10n.sectionInformation),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _nameCtrl,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.sentences,
                            style: TextStyle(color: context.glass.fg),
                            decoration: InputDecoration(
                              labelText: '${context.l10n.soilNameLabel} *',
                              hintText: context.l10n.soilNameHint,
                              prefixIcon: const Icon(Icons.terrain_outlined),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? context.l10n.nameRequired
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _compositionCtrl,
                            textCapitalization: TextCapitalization.sentences,
                            style: TextStyle(color: context.glass.fg),
                            decoration: InputDecoration(
                              labelText: context.l10n.compositionLabel,
                              hintText: context.l10n.compositionHint,
                              helperText: context.l10n.compositionHelper,
                              prefixIcon: const Icon(Icons.layers_outlined),
                            ),
                            maxLines: 2,
                          ),
                          if (!_isAssetImage) ...[
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _sourceCtrl,
                              textInputAction: TextInputAction.done,
                              style: TextStyle(color: context.glass.fg),
                              decoration: InputDecoration(
                                labelText: context.l10n.imageSourceLabel,
                                hintText: context.l10n.imageSourceHint,
                                prefixIcon: const Icon(Icons.link_outlined),
                              ),
                            ),
                          ],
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
                                    : context.l10n.createSoil,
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
