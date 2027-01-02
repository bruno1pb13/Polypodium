import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/workspaces/presentation/widgets/workspace_selector.dart';
import '../l10n/l10n.dart';
import '../theme/glass_colors.dart';
import '../updates/update_controller.dart';
import 'adaptive_layout.dart';
import 'app_shell.dart';

/// The "More" tab: the garden selector and the sections without a tab of
/// their own.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final glass = context.glass;
    final version = ref.watch(appVersionProvider).value;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: glass.fg),
        title: Text(
          l10n.navMore,
          style: TextStyle(
            color: glass.fg,
            fontWeight: FontWeight.w600,
            shadows: [
              Shadow(color: glass.shadow(Colors.black45), blurRadius: 4),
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
          Positioned.fill(child: ColoredBox(color: glass.scrim(0.45))),
          SafeArea(
            child: ReadableListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                const WorkspaceSelector(dark: true),
                const SizedBox(height: 16),
                const _Group(sections: [AppSection.activity]),
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      l10n.navRegisters,
                      style: TextStyle(
                        color: glass.fg,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
                  child: Text(
                    l10n.navRegistersSubtitle,
                    style: TextStyle(color: glass.fgMuted, fontSize: 13),
                  ),
                ),
                const _Group(sections: AppSection.registers),
                const SizedBox(height: 24),
                const _Group(sections: [AppSection.settings]),
                if (version != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Text(
                      'Polypodium v$version',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: glass.fgMuted, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A glass pane with one row per section.
class _Group extends StatelessWidget {
  const _Group({required this.sections});

  final List<AppSection> sections;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return Material(
      color: glass.glassFill,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: glass.glassBorder),
      ),
      child: Column(
        children: [
          for (final (i, section) in sections.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 56, color: glass.divider),
            ListTile(
              leading: Icon(section.icon, color: glass.fgMuted),
              title: Text(section.label(context.l10n),
                  style: TextStyle(color: glass.fg)),
              trailing: Icon(Icons.chevron_right, color: glass.fgMuted),
              onTap: () => AppShell.open(context, section),
            ),
          ],
        ],
      ),
    );
  }
}
