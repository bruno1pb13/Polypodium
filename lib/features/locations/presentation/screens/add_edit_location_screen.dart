import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/l10n/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/location/location_provider.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/widgets/form_scroll_view.dart';
import '../../../../core/widgets/save_error.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../../settings/presentation/widgets/weather_settings.dart';
import '../../../weather/presentation/providers/weather_providers.dart';
import '../../../weather/presentation/widgets/location_weather_summary.dart';
import '../../../workspaces/domain/workspace_model.dart';
import '../../../workspaces/presentation/providers/workspace_providers.dart';
import '../../domain/location_model.dart';
import '../providers/locations_providers.dart';
import '../../../../core/theme/glass_colors.dart';

/// Creates or edits a location. Pops with the saved [LocationModel].
class AddEditLocationScreen extends ConsumerStatefulWidget {
  final LocationModel? location;

  const AddEditLocationScreen({super.key, this.location});

  @override
  ConsumerState<AddEditLocationScreen> createState() =>
      _AddEditLocationScreenState();
}

class _AddEditLocationScreenState extends ConsumerState<AddEditLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descriptionCtrl;
  late final TextEditingController _latitudeCtrl;
  late final TextEditingController _longitudeCtrl;
  bool _saving = false;
  bool _fetchingLocation = false;
  late bool _exposedToRain;

  /// The user agreed here to turn the weather analysis on, which happens
  /// once the location is saved.
  bool _enableWeather = false;

  /// One id per form, so trying a failed save again can't duplicate it.
  late final String _id = widget.location?.id ?? const Uuid().v4();
  late final Object _initial;

  bool get _isEditing => widget.location != null;

  Object _snapshot() => (
        _nameCtrl.text,
        _descriptionCtrl.text,
        _latitudeCtrl.text,
        _longitudeCtrl.text,
        _exposedToRain,
        _enableWeather,
      );

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.location?.name ?? '');
    _descriptionCtrl =
        TextEditingController(text: widget.location?.description ?? '');
    _latitudeCtrl = TextEditingController(
        text: widget.location?.latitude?.toString() ?? '');
    _longitudeCtrl = TextEditingController(
        text: widget.location?.longitude?.toString() ?? '');
    _exposedToRain = widget.location?.exposedToRain ?? false;
    _initial = _snapshot();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descriptionCtrl.dispose();
    _latitudeCtrl.dispose();
    _longitudeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChangesGuard(
      hasChanges: () => _snapshot() != _initial,
      listenable: Listenable.merge([
        _nameCtrl,
        _descriptionCtrl,
        _latitudeCtrl,
        _longitudeCtrl,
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
          _isEditing ? context.l10n.editLocation : context.l10n.newLocation,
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTitle(context.l10n.sectionIdentification),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _nameCtrl,
                            textInputAction: TextInputAction.next,
                            style: TextStyle(color: context.glass.fg),
                            decoration: InputDecoration(
                              labelText: '${context.l10n.nameLabel} *',
                              hintText: context.l10n.locationNameHint,
                              prefixIcon:
                                  const Icon(Icons.location_on_outlined),
                            ),
                            textCapitalization: TextCapitalization.sentences,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? context.l10n.requiredField
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _descriptionCtrl,
                            textCapitalization: TextCapitalization.sentences,
                            style: TextStyle(color: context.glass.fg),
                            decoration: InputDecoration(
                              labelText: context.l10n.descriptionLabel,
                              hintText: context.l10n.optional,
                              prefixIcon: const Icon(Icons.notes_outlined),
                            ),
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTitle(context.l10n.sectionCoordinates),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _latitudeCtrl,
                                  textInputAction: TextInputAction.next,
                                  style: TextStyle(color: context.glass.fg),
                                  decoration: InputDecoration(
                                    labelText: context.l10n.latitudeLabel,
                                    hintText: context.l10n.optional,
                                    prefixIcon:
                                        const Icon(Icons.explore_outlined),
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          signed: true, decimal: true),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9eE\.\-+]')),
                                  ],
                                  validator: (v) =>
                                      _validateCoordinate(v, -90, 90),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _longitudeCtrl,
                                  textInputAction: TextInputAction.done,
                                  style: TextStyle(color: context.glass.fg),
                                  decoration: InputDecoration(
                                    labelText: context.l10n.longitudeLabel,
                                    hintText: context.l10n.optional,
                                    prefixIcon:
                                        const Icon(Icons.explore_outlined),
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          signed: true, decimal: true),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9eE\.\-+]')),
                                  ],
                                  validator: (v) =>
                                      _validateCoordinate(v, -180, 180),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: (_fetchingLocation || _saving)
                                  ? null
                                  : _useDeviceLocation,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: context.glass.fg,
                                side: BorderSide(color: context.glass.outline),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14, horizontal: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: _fetchingLocation
                                  ? SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: context.glass.fg,
                                      ),
                                    )
                                  : const Icon(Icons.my_location),
                              label: Text(
                                _fetchingLocation
                                    ? context.l10n.gettingLocation
                                    : context.l10n.useCurrentLocation,
                              ),
                            ),
                          ),
                          // For the saved coordinates: new ones only get a
                          // forecast once saved.
                          if (widget.location case final saved?)
                            LocationWeatherSummary(
                              location: saved,
                              color: context.glass.fgMuted,
                            ),
                          const SizedBox(height: 8),
                          // The glass card's fill would hide the tile's
                          // ink otherwise.
                          Material(
                            type: MaterialType.transparency,
                            child: SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              value: _exposedToRain,
                              onChanged: _saving
                                  ? null
                                  : (v) => setState(() => _exposedToRain = v),
                              secondary: Icon(Icons.umbrella_outlined,
                                  color: context.glass.fg),
                              title: Text(
                                context.l10n.locationExposedToRain,
                                style: TextStyle(color: context.glass.fg),
                              ),
                              subtitle: Text(
                                context.l10n.locationExposedToRainHint,
                                style: TextStyle(color: context.glass.fgMuted),
                              ),
                            ),
                          ),
                          ListenableBuilder(
                            listenable:
                                Listenable.merge([_latitudeCtrl, _longitudeCtrl]),
                            builder: (context, _) => _offersWeather
                                ? _weatherTile(context)
                                : const SizedBox.shrink(),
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
                                    : context.l10n.addLocation,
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

  bool get _hasCoordinates {
    final latitude = _parseCoordinate(_latitudeCtrl);
    final longitude = _parseCoordinate(_longitudeCtrl);
    return latitude != null &&
        longitude != null &&
        latitude.abs() <= 90 &&
        longitude.abs() <= 180;
  }

  /// The weather analysis is introduced when the first location gets
  /// coordinates, which it needs. Only where this device does the analysis:
  /// with a server, the server does.
  bool get _offersWeather {
    if (!_hasCoordinates) return false;
    final others = ref.read(locationsNotifierProvider).value ?? const [];
    if (others.any((l) => l.id != _id && l.latitude != null)) return false;
    return ref.read(activeWorkspaceProvider).type == WorkspaceType.local &&
        !ref.read(localWeatherEnabledNotifierProvider);
  }

  Widget _weatherTile(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _enableWeather,
          onChanged: _saving
              ? null
              : (value) async {
                  if (value && !await confirmLocalWeather(context)) return;
                  if (mounted) setState(() => _enableWeather = value);
                },
          secondary: Icon(Icons.wb_cloudy_outlined, color: context.glass.fg),
          title: Text(
            context.l10n.locationWeatherHintTitle,
            style: TextStyle(color: context.glass.fg),
          ),
          subtitle: Text(
            context.l10n.locationWeatherHintBody,
            style: TextStyle(color: context.glass.fgMuted),
          ),
        ),
      );

  String? _validateCoordinate(String? v, double min, double max) {
    if (v == null || v.trim().isEmpty) return null;
    final parsed = double.tryParse(v.trim());
    if (parsed == null) return context.l10n.invalidNumber;
    if (parsed < min || parsed > max) {
      return context.l10n.outOfRange('$min', '$max');
    }
    return null;
  }

  double? _parseCoordinate(TextEditingController ctrl) {
    final text = ctrl.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  Future<void> _useDeviceLocation() async {
    setState(() => _fetchingLocation = true);
    try {
      final coords =
          await ref.read(locationServiceProvider).getCurrentPosition();
      if (!mounted) return;
      _latitudeCtrl.text = coords.latitude.toStringAsFixed(6);
      _longitudeCtrl.text = coords.longitude.toStringAsFixed(6);
      _formKey.currentState?.validate();
    } on LocationServiceException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizedErrorMessage(e, context.l10n))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.locationFetchError('$e'))),
      );
    } finally {
      if (mounted) setState(() => _fetchingLocation = false);
    }
  }

  Future<void> _submit() async {
    if (!validateAndReveal(_formKey)) return;
    setState(() => _saving = true);
    try {
      final location = LocationModel(
        id: _id,
        name: _nameCtrl.text.trim(),
        description: _descriptionCtrl.text.trim().isEmpty
            ? null
            : _descriptionCtrl.text.trim(),
        latitude: _parseCoordinate(_latitudeCtrl),
        longitude: _parseCoordinate(_longitudeCtrl),
        exposedToRain: _exposedToRain,
        createdAt: widget.location?.createdAt ?? DateTime.now(),
      );
      await ref.read(locationsNotifierProvider.notifier).save(location);
      if (_enableWeather && _offersWeather) {
        await ref
            .read(localWeatherEnabledNotifierProvider.notifier)
            .setEnabled(true);
      }
      if (mounted) Navigator.pop(context, location);
    } catch (e) {
      if (mounted) showSaveError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
