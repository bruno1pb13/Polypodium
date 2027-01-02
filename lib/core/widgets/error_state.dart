import 'package:flutter/material.dart';

import '../l10n/error_messages.dart';
import '../l10n/l10n.dart';
import '../theme/glass_colors.dart';
import 'empty_state.dart';

/// What a screen shows when its content can't be read, with a way to try
/// again.
class ErrorState extends StatelessWidget {
  /// Fills the screen or list area.
  const ErrorState({super.key, required this.error, required this.onRetry})
      : _inline = false;

  /// Takes only the space it needs, inside something that scrolls.
  const ErrorState.inline(
      {super.key, required this.error, required this.onRetry})
      : _inline = true;

  final Object error;
  final VoidCallback onRetry;
  final bool _inline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline,
                  size: _inline ? 32 : 64, color: context.glass.tint(0.4)),
              const SizedBox(height: 12),
              Text(
                l10n.loadFailedTitle,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.glass.fg, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                localizedErrorMessage(error, l10n),
                textAlign: TextAlign.center,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.glass.fgMuted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.glass.fg,
                  side: BorderSide(color: context.glass.outline),
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.tryAgain),
              ),
            ],
          ),
        ),
      ),
    );
    return _inline ? content : FillingScrollView(child: content);
  }
}
