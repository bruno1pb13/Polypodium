import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/utils/string_utils.dart';
import '../../data/external_species_repository.dart';
import '../../data/starter_species_loader.dart';
import '../../domain/species_model.dart';
import '../../domain/species_option.dart';
import '../../domain/starter_species.dart';

/// Species field with suggestions: the garden's own species first, then the
/// app's list of common plants, then the Flora do Brasil dataset.
class SpeciesAutocomplete extends ConsumerStatefulWidget {
  final List<SpeciesModel> localSpecies;
  final TextEditingController controller;
  final ValueChanged<SpeciesOption> onSelected;

  /// Whether the typed text can itself be chosen, as a new species.
  final bool allowCustom;

  /// Defaults to the localized "Species *" label when null.
  final String? label;

  /// Defaults to the localized search hint when null.
  final String? hint;

  /// Optional helper text shown below the field.
  final String? helperText;

  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final FocusNode? focusNode;
  final TextStyle? style;

  const SpeciesAutocomplete({
    super.key,
    required this.localSpecies,
    required this.controller,
    required this.onSelected,
    this.allowCustom = false,
    this.label,
    this.hint,
    this.helperText,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
    this.style,
  });

  @override
  ConsumerState<SpeciesAutocomplete> createState() =>
      _SpeciesAutocompleteState();
}

class _SpeciesAutocompleteState extends ConsumerState<SpeciesAutocomplete> {
  /// The dataset has thousands of names: wait for a pause in the typing. The
  /// garden's species and the common plants are searched right away.
  static const _floraDebounce = Duration(milliseconds: 350);
  static const _maxStarters = 8;

  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  final _fieldKey = GlobalKey<FormFieldState<String>>();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  List<SpeciesOption> _nearby = [];
  List<SpeciesOption> _flora = [];
  bool _isLoading = false;
  Timer? _debounce;

  /// The field's text as last seen: the controller also notifies when only
  /// the cursor moves.
  late String _lastText = widget.controller.text;

  /// Text put in the field by a choice (or by the form), not typed. It isn't
  /// something to search for.
  late String _settledText = widget.controller.text;

  /// While a choice is being written to the field, by us or by onSelected.
  bool _choosing = false;

  List<SpeciesOption> get _options => [..._nearby, ..._flora];

  String get _query {
    final text = widget.controller.text;
    return text == _settledText ? '' : text.searchKey();
  }

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onQueryChange);
    // Keeps the dataset open between searches instead of reopening (and
    // indexing) it for each one.
    ref.listenManual(externalSpeciesRepositoryProvider, (_, __) {});
    // Loading it takes a moment the first time.
    ref.listenManual(starterSpeciesProvider, (_, next) {
      if (!next.hasValue || !_focusNode.hasFocus) return;
      setState(() => _nearby = _searchNearby(_query));
      _showOverlay();
    });
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    widget.controller.removeListener(_onQueryChange);
    if (widget.focusNode == null) _focusNode.dispose();
    _debounce?.cancel();
    _removeOverlay();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _updateOptions();
    } else {
      _debounce?.cancel(); // Cancel search if we lose focus
      if (_isLoading) setState(() => _isLoading = false);
      // Delay removal to allow tapping on options
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && !_focusNode.hasFocus) {
          _removeOverlay();
        }
      });
    }
  }

  void _onQueryChange() {
    if (_choosing) return;
    final text = widget.controller.text;
    if (text == _lastText) return;
    _lastText = text;
    if (_focusNode.hasFocus) {
      _updateOptions();
    } else {
      _settledText = text;
    }
  }

  void _updateOptions() {
    _debounce?.cancel();
    final query = _query;
    setState(() {
      _nearby = _searchNearby(query);
      _flora = [];
      _isLoading = query.isNotEmpty;
    });
    _showOverlay();
    if (query.isEmpty) return;

    _debounce = Timer(_floraDebounce, () => _searchFlora(query));
  }

  List<StarterSpecies> get _starters =>
      ref.read(starterSpeciesProvider).value ?? const [];

  List<SpeciesOption> _searchNearby(String query) {
    final saved = widget.localSpecies;
    final language = Localizations.localeOf(context).languageCode;
    // One already in the garden is offered as such, not as a new species.
    final unsaved = _starters.where(
        (s) => !saved.any((own) => s.hasScientificName(own.scientificName)));

    if (query.isEmpty) {
      return [
        for (final s in saved.take(10)) SavedSpeciesOption(s),
        for (final s in unsaved.take(_maxStarters))
          StarterSpeciesOption(s, popularName: s.popularName(language)),
      ];
    }

    int? rankOf(SpeciesModel s) {
      final ranks = [s.popularName, s.scientificName]
          .map((name) => searchRank(name.searchKey(), query))
          .nonNulls;
      return ranks.isEmpty ? null : ranks.reduce((a, b) => a < b ? a : b);
    }

    return [
      for (final s in _ranked(saved, rankOf)) SavedSpeciesOption(s),
      for (final s in _ranked(unsaved, (s) => s.matchRank(query))
          .take(_maxStarters))
        StarterSpeciesOption(
          s,
          popularName: s.popularName(language, query: query),
          alias: s.matchedAlias(language, query),
        ),
    ];
  }

  /// The matching [items], best rank first, otherwise in their own order.
  List<T> _ranked<T>(Iterable<T> items, int? Function(T) rankOf) {
    final byRank = <int, List<T>>{};
    for (final item in items) {
      final rank = rankOf(item);
      if (rank != null) (byRank[rank] ??= []).add(item);
    }
    return [
      for (final rank in byRank.keys.toList()..sort()) ...byRank[rank]!,
    ];
  }

  Future<void> _searchFlora(String query) async {
    var found = const <ExternalSpecies>[];
    try {
      found = await ref
          .read(externalSpeciesRepositoryProvider.notifier)
          .search(widget.controller.text);
    } catch (_) {
      // The other suggestions still stand.
    }
    if (!mounted || query != _query) return;

    final options = <SpeciesOption>[];
    bool isListed(String scientificName) => [..._nearby, ...options]
        .any((o) => switch (o) {
              StarterSpeciesOption(:final starter) =>
                starter.hasScientificName(scientificName),
              SavedSpeciesOption(:final species) =>
                sameScientificName(species.scientificName, scientificName),
              _ => false,
            });
    for (final species in found) {
      if (isListed(species.scientificName)) continue;
      final popularName = toBeginningOfSentenceCase(species.popularName);
      final starter = _starters
          .where((s) => s.hasScientificName(species.scientificName))
          .firstOrNull;
      // A common plant found by a name only the dataset knows.
      options.add(starter != null
          ? StarterSpeciesOption(starter, popularName: popularName)
          : FloraSpeciesOption(ExternalSpecies(
              popularName: popularName,
              scientificName: species.scientificName,
            )));
    }
    setState(() {
      _flora = options;
      _isLoading = false;
    });
    if (_focusNode.hasFocus) _showOverlay();
  }

  void _select(SpeciesOption option) {
    _debounce?.cancel(); // Cancel any pending search
    setState(() {
      _isLoading = false;
      _nearby = [];
      _flora = [];
    });
    // The text is set before notifying, so onSelected can still replace it.
    _choosing = true;
    widget.controller.text = option.label;
    widget.onSelected(option);
    _choosing = false;
    final field = _fieldKey.currentState;
    if (field?.hasError ?? false) field!.validate();
    _settledText = _lastText = widget.controller.text;
    _removeOverlay();
    _focusNode.unfocus();
  }

  void _showOverlay() {
    if (!mounted) return;

    // If already showing, we just mark it for rebuild
    if (_overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
      return;
    }

    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (_) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 5),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(8),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: _buildOptions(context),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  Widget _buildOptions(BuildContext context) {
    final l10n = context.l10n;
    final options = _options;
    final query = _query;
    final text = widget.controller.text.trim();
    final offerText = widget.allowCustom &&
        query.isNotEmpty &&
        !options.any((o) =>
            o is SavedSpeciesOption && o.popularName.searchKey() == query);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isLoading && options.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
        if (options.isNotEmpty)
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: options.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => _OptionTile(
                option: options[i],
                onTap: () => _select(options[i]),
              ),
            ),
          ),
        if (!_isLoading && options.isEmpty && query.isNotEmpty && !offerText)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(l10n.noSpeciesFound,
                style: Theme.of(context).textTheme.bodySmall),
          ),
        // Outside the list, so it is there without scrolling.
        if (offerText) ...[
          if (options.isNotEmpty) const Divider(height: 1, thickness: 1),
          ListTile(
            dense: true,
            leading: const Icon(Icons.edit_outlined, size: 20),
            title: Text(
              l10n.speciesUseTyped(text),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(l10n.speciesUseTypedHint,
                style: const TextStyle(fontSize: 12)),
            onTap: () =>
                _select(CustomSpeciesOption(toBeginningOfSentenceCase(text))),
          ),
        ],
      ],
    );
  }

  void _removeOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry?.remove();
      _overlayEntry = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextFormField(
        key: _fieldKey,
        controller: widget.controller,
        focusNode: _focusNode,
        style: widget.style,
        textInputAction: widget.textInputAction,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: widget.label ?? '${context.l10n.speciesFieldLabel} *',
          hintText: widget.hint ?? context.l10n.speciesSearchFieldHint,
          helperText: widget.helperText,
          helperMaxLines: 2,
          errorMaxLines: 2,
          suffixIcon: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(strokeWidth: 2)))
              : const Icon(Icons.search, size: 20),
        ),
        validator: widget.validator,
        onTap: () {
          if (!_focusNode.hasFocus) {
            _focusNode.requestFocus();
          } else {
            _updateOptions();
          }
        },
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.option, required this.onTap});

  final SpeciesOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final alias = switch (option) {
      StarterSpeciesOption(:final alias) => alias,
      _ => null,
    };
    final (icon, color, source) = switch (option) {
      SavedSpeciesOption() => (Icons.star, Colors.amber, l10n.speciesFromGarden),
      StarterSpeciesOption() => (
          Icons.local_florist,
          scheme.primary,
          l10n.speciesFromCommonPlants
        ),
      _ => (Icons.public, Colors.grey, l10n.speciesFromFlora),
    };

    return ListTile(
      dense: true,
      title: Text(option.popularName, style: const TextStyle(fontSize: 14)),
      subtitle: option.scientificName.isEmpty
          ? null
          : Text.rich(
              TextSpan(children: [
                TextSpan(
                  text: option.scientificName,
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
                if (alias != null) TextSpan(text: ' · $alias'),
              ]),
              style: const TextStyle(fontSize: 12),
            ),
      trailing: Icon(icon, size: 16, color: color, semanticLabel: source),
      onTap: onTap,
    );
  }
}
