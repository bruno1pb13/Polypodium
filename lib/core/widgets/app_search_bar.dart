import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/l10n.dart';
import '../theme/glass_colors.dart';
import 'screen_shortcuts.dart';

/// Search field at the top of a list, with an optional sort menu. Ctrl+F
/// goes to it.
class AppSearchBar<T> extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final List<PopupMenuEntry<T>>? sortOptions;
  final ValueChanged<T>? onSortSelected;

  const AppSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hintText,
    this.sortOptions,
    this.onSortSelected,
  });

  @override
  State<AppSearchBar<T>> createState() => _AppSearchBarState<T>();
}

class _AppSearchBarState<T> extends State<AppSearchBar<T>> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenShortcuts(
      bindings: {
        commandShortcut(LogicalKeyboardKey.keyF): _focus.requestFocus,
      },
      child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.glass.scrim(0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.glass.tint(0.2),
                    ),
                  ),
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    style: TextStyle(color: context.glass.fg),
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      hintStyle: TextStyle(
                        color: context.glass.fgAlpha(0.6),
                      ),
                      prefixIcon:
                          Icon(Icons.search, color: context.glass.fgMuted),
                      // Only there when there is something to clear.
                      suffixIcon: ValueListenableBuilder(
                        valueListenable: widget.controller,
                        builder: (context, value, _) => value.text.isEmpty
                            ? const SizedBox.shrink()
                            : IconButton(
                                icon: Icon(Icons.close,
                                    color: context.glass.fgMuted),
                                tooltip: context.l10n.clearSearch,
                                onPressed: () {
                                  widget.controller.clear();
                                  widget.onChanged('');
                                },
                              ),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    onChanged: widget.onChanged,
                  ),
                ),
              ),
            ),
          ),
          if (widget.sortOptions != null && widget.onSortSelected != null) ...[
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: PopupMenuButton<T>(
                    icon: Icon(Icons.tune, color: context.glass.fg),
                    tooltip: context.l10n.sortTooltip,
                    onSelected: widget.onSortSelected,
                    itemBuilder: (context) => widget.sortOptions!,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
    );
  }
}
