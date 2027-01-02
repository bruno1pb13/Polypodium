import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/glass_colors.dart';

/// What a list shows while there is nothing in it: what the list is for and
/// the button that gets it started.
///
/// Takes the whole area and scrolls, so a pull still refreshes and large
/// text still fits.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.actionIcon = Icons.add,
    this.onAction,
  });

  /// For a search that found nothing, with a button that clears it.
  EmptyState.noMatches(
    BuildContext context, {
    super.key,
    required this.title,
    String? clearLabel,
    required VoidCallback onClear,
  })  : icon = Icons.search_off,
        message = null,
        actionLabel = clearLabel ?? context.l10n.clearSearch,
        actionIcon = Icons.close,
        onAction = onClear;

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    final actionLabel = this.actionLabel;
    return FillingScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            // Clear of the floating button.
            padding: const EdgeInsets.fromLTRB(32, 16, 32, 88),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 64, color: context.glass.tint(0.4)),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.glass.fg, fontSize: 16),
                ),
                if (message != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: context.glass.fgMuted),
                  ),
                ],
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: onAction,
                    style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48)),
                    icon: Icon(actionIcon),
                    label: Text(actionLabel, textAlign: TextAlign.center),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Gives [child] at least the whole area, scrolling when it needs more.
class FillingScrollView extends StatelessWidget {
  const FillingScrollView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
      );
}
