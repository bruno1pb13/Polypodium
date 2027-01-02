import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../notifications/desktop_reminder_controller.dart';
import 'app_shell.dart';
import 'app_strip.dart';
import 'root_navigator.dart';

/// The day's reminder on desktops without system notifications; see
/// [DesktopReminderController].
class DueCareBanner extends ConsumerWidget {
  const DueCareBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(desktopReminderControllerProvider);
    final controller = ref.read(desktopReminderControllerProvider.notifier);
    final cs = Theme.of(context).colorScheme;

    return AppStrip(
      message: due == null ? null : dueCareMessage(due, context.l10n),
      icon: Icons.water_drop_outlined,
      background: cs.secondaryContainer,
      foreground: cs.onSecondaryContainer,
      actionLabel: context.l10n.dueCareOpen,
      onAction: () {
        controller.dismiss();
        final navigator = ref.read(rootNavigatorKeyProvider).currentState;
        if (navigator != null) AppShell.openFrom(navigator, AppSection.agenda);
      },
      onDismiss: controller.dismiss,
      dismissTooltip: context.l10n.dueCareDismiss,
    );
  }
}
