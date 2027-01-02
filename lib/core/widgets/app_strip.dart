import 'package:flutter/material.dart';

/// A strip above the whole app that stays until acted on. Sits outside the
/// Navigator, in MaterialApp.builder; a null [message] hides it.
class AppStrip extends StatelessWidget {
  const AppStrip({
    super.key,
    required this.message,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.actionLabel,
    required this.onAction,
    this.onDismiss,
    this.dismissTooltip,
  });

  final String? message;
  final IconData icon;
  final Color background;
  final Color foreground;
  final String actionLabel;
  final VoidCallback onAction;
  final VoidCallback? onDismiss;
  final String? dismissTooltip;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: child,
      ),
      child: message == null
          ? const SizedBox(width: double.infinity, key: ValueKey('empty'))
          : SafeArea(
              key: ValueKey(message),
              bottom: false,
              child: Semantics(
                container: true,
                liveRegion: true,
                child: Material(
                  color: background,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 4),
                    child: Row(
                      children: [
                        Icon(icon, size: 18, color: foreground),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              message!,
                              style: TextStyle(
                                color: foreground,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        TextButton(
                          style:
                              TextButton.styleFrom(foregroundColor: foreground),
                          onPressed: onAction,
                          child: Text(actionLabel),
                        ),
                        if (onDismiss != null)
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            tooltip: dismissTooltip,
                            color: foreground,
                            onPressed: onDismiss,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
