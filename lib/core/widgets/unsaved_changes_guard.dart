import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import 'screen_shortcuts.dart';

/// Asks before leaving a form with unsaved changes.
///
/// Wrap the screen's Scaffold with it. [hasChanges] compares the form with
/// what it opened with; it runs on every rebuild of the screen and whenever
/// [listenable] notifies, so pass the form's text controllers there:
///
/// ```dart
/// UnsavedChangesGuard(
///   hasChanges: () => _snapshot() != _initial,
///   listenable: Listenable.merge([_nameCtrl, _noteCtrl]),
///   saving: _saving,
///   child: Scaffold(...),
/// )
/// ```
///
/// A record of the field values makes a handy snapshot, since records compare
/// by value (lists and sets inside them don't). `Navigator.pop` after a
/// successful save is never held back.
class UnsavedChangesGuard extends StatelessWidget {
  const UnsavedChangesGuard({
    super.key,
    required this.hasChanges,
    this.listenable,
    this.saving = false,
    this.onSave,
    required this.child,
  });

  final bool Function() hasChanges;
  final Listenable? listenable;

  /// While saving, going back is ignored: the form closes itself once the
  /// save ends, and a dialog on top of it would be closed in its place.
  final bool saving;

  /// The form's save action, also run by Ctrl+S (not while [saving]).
  final VoidCallback? onSave;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final listenable = this.listenable;
    final child = ScreenShortcuts(
      bindings: {
        commandShortcut(LogicalKeyboardKey.keyS): saving ? null : onSave,
      },
      child: this.child,
    );
    if (listenable == null) return _guard(context, child);
    return ListenableBuilder(
      listenable: listenable,
      builder: _guard,
      child: child,
    );
  }

  Widget _guard(BuildContext context, Widget? child) => PopScope<Object?>(
        canPop: !saving && !hasChanges(),
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || saving) return;
          final navigator = Navigator.of(context);
          final discard = await confirmDiscardChanges(context);
          if (discard && context.mounted) navigator.pop();
        },
        child: child!,
      );
}

/// The "Discard changes?" dialog. True when the user gives the changes up.
Future<bool> confirmDiscardChanges(BuildContext context) async {
  final discard = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.l10n.discardChangesTitle),
      content: Text(ctx.l10n.discardChangesBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ctx.l10n.discardChangesConfirm),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.l10n.discardChangesKeep),
        ),
      ],
    ),
  );
  return discard ?? false;
}
