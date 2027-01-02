import 'package:flutter/material.dart';

import '../l10n/error_messages.dart';
import '../l10n/l10n.dart';

/// Tells the user a form couldn't be saved and why. The form stays open with
/// what was typed, so saving can be tried again.
void showSaveError(BuildContext context, Object error) {
  final l10n = context.l10n;
  final scheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: scheme.error,
      content: Text(
        l10n.saveFailed(localizedErrorMessage(error, l10n)),
        style: TextStyle(color: scheme.onError),
      ),
    ));
}
