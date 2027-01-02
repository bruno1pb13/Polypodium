import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../updates/update_controller.dart';
import '../l10n/l10n.dart';
import '../../features/activity/presentation/screens/activity_screen.dart';
import '../../features/agenda/presentation/screens/agenda_screen.dart';
import '../../features/agenda/presentation/widgets/agenda_badge.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/plants/presentation/screens/home_screen.dart';
import '../../features/species/presentation/screens/species_list_screen.dart';
import '../../features/locations/presentation/screens/locations_list_screen.dart';
import '../../features/pots/presentation/screens/pots_list_screen.dart';
import '../../features/soils/presentation/screens/soils_list_screen.dart';
import '../../features/defensivos/presentation/screens/defensivos_list_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/workspaces/presentation/widgets/workspace_selector.dart';

const double kWideBreakpoint = 720.0;
const double _kSidebarWidth = 240.0;
const int _kAgendaIndex = 2;

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  final _contentKey = GlobalKey<NavigatorState>();

  List<String> _labels(BuildContext context) => [
    context.l10n.navHome,
    context.l10n.navMyPlants,
    context.l10n.navAgenda,
    context.l10n.navActivity,
    context.l10n.navSpecies,
    context.l10n.navLocations,
    context.l10n.navPots,
    context.l10n.navSoils,
    context.l10n.navDefensivos,
    context.l10n.navSettings,
  ];
  static const _icons = [
    Icons.home_outlined,
    Icons.local_florist_outlined,
    Icons.event_note_outlined,
    Icons.timeline_outlined,
    Icons.eco_outlined,
    Icons.location_on_outlined,
    Icons.yard_outlined,
    Icons.terrain_outlined,
    Icons.science_outlined,
    Icons.settings_outlined,
  ];
  static const _selectedIcons = [
    Icons.home,
    Icons.local_florist,
    Icons.event_note,
    Icons.timeline,
    Icons.eco,
    Icons.location_on,
    Icons.yard,
    Icons.terrain,
    Icons.science,
    Icons.settings,
  ];

  Widget _screen(int index) => switch (index) {
    0 => const DashboardScreen(),
    1 => const HomeScreen(),
    2 => const AgendaScreen(),
    3 => const ActivityScreen(),
    4 => const SpeciesListScreen(),
    5 => const LocationsListScreen(),
    6 => const PotsListScreen(),
    7 => const SoilsListScreen(),
    8 => const DefensivosListScreen(),
    9 => const SettingsScreen(),
    _ => const DashboardScreen(),
  };

  void _onSelected(int index) {
    if (index == _selectedIndex) {
      _contentKey.currentState?.popUntil((r) => r.isFirst);
      return;
    }
    setState(() => _selectedIndex = index);
    _contentKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => _screen(index)),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < kWideBreakpoint) {
          return const DashboardScreen();
        }

        return Scaffold(
          body: Row(
            children: [
              _SideNav(
                selectedIndex: _selectedIndex,
                labels: _labels(context),
                icons: _icons,
                selectedIcons: _selectedIcons,
                onSelected: _onSelected,
              ),
              Expanded(
                child: Navigator(
                  key: _contentKey,
                  onGenerateRoute: (_) => MaterialPageRoute(
                    builder: (_) => _screen(_selectedIndex),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SideNav extends StatelessWidget {
  const _SideNav({
    required this.selectedIndex,
    required this.labels,
    required this.icons,
    required this.selectedIcons,
    required this.onSelected,
  });

  final int selectedIndex;
  final List<String> labels;
  final List<IconData> icons;
  final List<IconData> selectedIcons;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: _kSidebarWidth,
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        border: Border(
          right: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with logo
          Container(
            height: 88,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.45),
              border: Border(
                bottom: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.4)),
              ),
            ),
            child: Row(
              children: [
                Image.asset('assets/images/logo_small.png',
                    cacheWidth: (40 * MediaQuery.devicePixelRatioOf(context)).round(),
                    width: 40, height: 40, excludeFromSemantics: true),
                const SizedBox(width: 12),
                Text(
                  'Polypodium',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFamily: 'CormorantGaramond',
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: WorkspaceSelector(),
          ),
          // Scrolls on short windows instead of overflowing.
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (int i = 0; i < labels.length; i++)
                  _NavTile(
                    icon: i == selectedIndex ? selectedIcons[i] : icons[i],
                    label: labels[i],
                    selected: i == selectedIndex,
                    onTap: () => onSelected(i),
                    trailing: i == _kAgendaIndex ? const AgendaBadge() : null,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Consumer(
              builder: (context, ref, _) => Text(
                'v${ref.watch(appVersionProvider).value ?? ''}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: selected ? cs.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: selected ? cs.onSecondaryContainer : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                      color: selected ? cs.onSecondaryContainer : cs.onSurfaceVariant,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
