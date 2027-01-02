import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../updates/update_controller.dart';
import '../l10n/l10n.dart';
import '../../features/activity/presentation/screens/activity_screen.dart';
import '../../features/agenda/presentation/providers/agenda_providers.dart';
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
import 'more_screen.dart';
import 'unsaved_changes_guard.dart';

const double kWideBreakpoint = 720.0;
const double _kSidebarWidth = 240.0;

/// The app's main screens. The first three have a tab of their own on phones;
/// the others open from the "More" tab. Wide windows list all of them in the
/// sidebar.
enum AppSection {
  home(Icons.home_outlined, Icons.home),
  plants(Icons.local_florist_outlined, Icons.local_florist),
  agenda(Icons.event_note_outlined, Icons.event_note),
  activity(Icons.timeline_outlined, Icons.timeline),
  species(Icons.eco_outlined, Icons.eco),
  locations(Icons.location_on_outlined, Icons.location_on),
  pots(Icons.yard_outlined, Icons.yard),
  soils(Icons.terrain_outlined, Icons.terrain),
  defensivos(Icons.science_outlined, Icons.science),
  settings(Icons.settings_outlined, Icons.settings);

  const AppSection(this.icon, this.selectedIcon);

  final IconData icon;
  final IconData selectedIcon;

  /// What the garden's plants refer to, grouped under one heading.
  static const registers = [species, locations, pots, soils, defensivos];

  String label(AppLocalizations l10n) => switch (this) {
        home => l10n.navHome,
        plants => l10n.navMyPlants,
        agenda => l10n.navAgenda,
        activity => l10n.navActivity,
        species => l10n.navSpecies,
        locations => l10n.navLocations,
        pots => l10n.navPots,
        soils => l10n.navSoils,
        defensivos => l10n.navDefensivos,
        settings => l10n.navSettings,
      };

  Widget buildScreen() => switch (this) {
        home => const DashboardScreen(),
        plants => const HomeScreen(),
        agenda => const AgendaScreen(),
        activity => const ActivityScreen(),
        species => const SpeciesListScreen(),
        locations => const LocationsListScreen(),
        pots => const PotsListScreen(),
        soils => const SoilsListScreen(),
        defensivos => const DefensivosListScreen(),
        settings => const SettingsScreen(),
      };
}

/// The navigators under the shell, one per phone tab. Wide windows use the
/// same ones, so crossing [kWideBreakpoint] keeps what is open in them.
enum _Branch {
  home,
  plants,
  agenda,
  more;

  static _Branch of(AppSection section) => switch (section) {
        AppSection.home => home,
        AppSection.plants => plants,
        AppSection.agenda => agenda,
        _ => more,
      };
}

/// The app's frame: a bottom navigation bar on phones, a sidebar on wide
/// windows, around one navigator per tab.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  /// The mounted shell, for what lives outside it (notification taps, links,
  /// the strips above every screen).
  static AppShellState? _current;

  static AppShellState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<AppShellState>();

  /// Goes to [section] from a screen inside the shell. A screen shown without
  /// a shell around it just opens the section on top.
  static void open(BuildContext context, AppSection section) {
    final shell = maybeOf(context);
    if (shell != null) {
      shell.open(section);
    } else {
      Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => section.buildScreen()));
    }
  }

  /// Goes to [section] from outside the shell, given the app's [root]
  /// navigator. With another screen or a dialog covering the shell, the
  /// section opens above it instead.
  static void openFrom(NavigatorState root, AppSection section) {
    final shell = _current;
    if (shell != null && shell._isOnTop) {
      shell.open(section);
    } else {
      root.push(MaterialPageRoute<void>(builder: (_) => section.buildScreen()));
    }
  }

  /// Where a screen opened from outside the shell goes: the visible tab, or
  /// [root] when something covers the shell.
  static NavigatorState contentNavigator(NavigatorState root) {
    final shell = _current;
    if (shell == null || !shell._isOnTop) return root;
    return shell.contentNavigatorState ?? root;
  }

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  final _keys = {
    for (final b in _Branch.values) b: GlobalKey<NavigatorState>(),
  };
  final _messengerKeys = {
    for (final b in _Branch.values) b: GlobalKey<ScaffoldMessengerState>(),
  };
  final _heroes = {
    for (final b in _Branch.values)
      b: MaterialApp.createMaterialHeroController(),
  };
  final _contentKey = GlobalKey();

  _Branch _branch = _Branch.home;

  /// Tabs are built when first shown.
  final _built = {_Branch.home};

  /// Whether Back has something to do inside each navigator.
  final _handlesBack = {for (final b in _Branch.values) b: false};

  /// The section open above the "More" screen, if any.
  _SectionRoute? _moreRoute;

  bool _wide = false;
  ModalRoute<Object?>? _route;

  bool get _isOnTop => mounted && (_route?.isCurrent ?? false);

  /// The navigator of the visible tab.
  NavigatorState? get contentNavigatorState => _keys[_branch]!.currentState;

  @override
  void initState() {
    super.initState();
    AppShell._current = this;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    if (AppShell._current == this) AppShell._current = null;
    for (final hero in _heroes.values) {
      hero.dispose();
    }
    super.dispose();
  }

  void _show(_Branch branch) {
    if (branch == _branch) return;
    setState(() {
      _branch = branch;
      _built.add(branch);
    });
    _notifyBack();
  }

  /// The route a tab goes back to: the section itself on wide windows, where
  /// the sidebar stands in for the "More" screen.
  bool _isRoot(_Branch branch, Route<dynamic> route) =>
      route.isFirst ||
      (_wide && branch == _Branch.more && route == _moreRoute);

  void _popToRoot(_Branch branch) =>
      _keys[branch]!.currentState?.popUntil((r) => _isRoot(branch, r));

  /// False when the user kept a form with unsaved changes in [branch].
  Future<bool> _mayLeave(_Branch branch) async {
    final navigator = _keys[branch]!.currentState;
    if (navigator == null) return true;
    return await UnsavedChangesGuard.confirmLeave(navigator) && mounted;
  }

  /// A tap on the bottom bar: another tab shows as it was left, the active
  /// one goes back to its first screen.
  Future<void> _onTab(_Branch branch) async {
    if (branch != _branch) return _show(branch);
    if (await _mayLeave(branch)) _popToRoot(branch);
  }

  /// A tap on the sidebar.
  Future<void> _onSidebar(AppSection section) async {
    final from = _branch;
    if (!await _mayLeave(from)) return;
    final to = _Branch.of(section);
    if (section == _section) return _popToRoot(from);
    if (to == _Branch.more && _moreRoute?.section != section) {
      if (to != from && !await _mayLeave(to)) return;
      if (from != to) _popAbandonedForm(from);
      return _openInMore(section);
    }
    _popAbandonedForm(from);
    _show(to);
  }

  /// A form given up in the dialog doesn't wait in the tab left behind.
  void _popAbandonedForm(_Branch branch) {
    final navigator = _keys[branch]!.currentState;
    if (navigator != null && UnsavedChangesGuard.hasUnsaved(navigator)) {
      _popToRoot(branch);
    }
  }

  /// Shows [section]'s own screen, whatever was open above it.
  Future<void> open(AppSection section) async {
    final branch = _Branch.of(section);
    if (!await _mayLeave(branch)) return;
    if (branch == _Branch.more && _moreRoute?.section != section) {
      return _openInMore(section);
    }
    if (branch == _Branch.more) {
      _keys[branch]!.currentState?.popUntil((r) => r == _moreRoute);
    } else {
      _popToRoot(branch);
    }
    _show(branch);
  }

  void _openInMore(AppSection section) {
    final navigator = _keys[_Branch.more]!.currentState;
    if (navigator == null) {
      // First visit to the tab: its navigator comes with the next frame.
      _show(_Branch.more);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openInMore(section);
      });
      return;
    }
    final route = _SectionRoute(section, isWide: () => _wide);
    setState(() => _moreRoute = route);
    navigator.pushAndRemoveUntil<void>(route, (r) => r.isFirst);
    route.popped.then((_) {
      if (mounted && _moreRoute == route) setState(() => _moreRoute = null);
    });
    _show(_Branch.more);
  }

  AppSection? get _section => switch (_branch) {
        _Branch.home => AppSection.home,
        _Branch.plants => AppSection.plants,
        _Branch.agenda => AppSection.agenda,
        _Branch.more => _moreRoute?.section,
      };

  bool get _exitsOnBack =>
      _branch == _Branch.home && !_handlesBack[_Branch.home]!;

  /// Back goes through the tab's own screens, then to the home tab, and only
  /// then leaves the app.
  Future<void> _onBack() async {
    final more = _moreRoute;
    final atSidebarSection = _wide &&
        _branch == _Branch.more &&
        more != null &&
        more.isCurrent &&
        more.popDisposition == RoutePopDisposition.pop;
    if (!atSidebarSection) {
      final handled = await contentNavigatorState?.maybePop() ?? false;
      if (handled || !mounted) return;
    }
    _show(_Branch.home);
  }

  bool _onNavigation(_Branch branch, NavigationNotification notification) {
    if (_handlesBack[branch] != notification.canHandlePop) {
      setState(() => _handlesBack[branch] = notification.canHandlePop);
    }
    _notifyBack();
    // A tab alone can't tell whether the app handles Back.
    return true;
  }

  /// Tells the system whether Back is ours or leaves the app.
  void _notifyBack() => NavigationNotification(canHandlePop: !_exitsOnBack)
      .dispatch(context);

  void _setWide(bool wide) {
    if (wide == _wide) return;
    _wide = wide;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _moreRoute?.layoutChanged());
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: _exitsOnBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          _setWide(constraints.maxWidth >= kWideBreakpoint);
          // The bar gives its place to the keyboard. The screens resize
          // themselves, each in its own way.
          final showBar =
              !_wide && MediaQuery.viewInsetsOf(context).bottom == 0;
          return Scaffold(
            resizeToAvoidBottomInset: false,
            body: Row(
              children: [
                if (_wide)
                  _SideNav(selected: _section, onSelected: _onSidebar),
                Expanded(key: _contentKey, child: _content()),
              ],
            ),
            bottomNavigationBar: showBar
                ? _BottomBar(
                    selected: _branch,
                    onSelected: _onTab,
                  )
                : null,
          );
        },
      ),
    );
  }

  Widget _content() => IndexedStack(
        index: _branch.index,
        sizing: StackFit.expand,
        children: [
          for (final b in _Branch.values)
            if (_built.contains(b))
              TickerMode(
                enabled: b == _branch,
                child: ExcludeFocus(
                  excluding: b != _branch,
                  child: _navigator(b),
                ),
              )
            else
              const SizedBox.shrink(),
        ],
      );

  Widget _navigator(_Branch branch) =>
      NotificationListener<NavigationNotification>(
        onNotification: (n) => _onNavigation(branch, n),
        // Its own messenger, so that a snack bar lifts the tab's floating
        // button instead of covering it.
        child: ScaffoldMessenger(
          key: _messengerKeys[branch],
          child: HeroControllerScope(
            controller: _heroes[branch]!,
            child: Navigator(
              key: _keys[branch],
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => switch (branch) {
                  _Branch.home => const DashboardScreen(),
                  _Branch.plants => const HomeScreen(),
                  _Branch.agenda => const AgendaScreen(),
                  _Branch.more => const MoreScreen(),
                },
              ),
            ),
          ),
        ),
      );
}

/// A section opened above the "More" screen. Next to the sidebar it is a
/// first screen of its own, without the arrow back to "More".
class _SectionRoute extends MaterialPageRoute<void> {
  _SectionRoute(this.section, {required this.isWide})
      : super(builder: (_) => section.buildScreen());

  final AppSection section;
  final bool Function() isWide;

  void layoutChanged() {
    if (isActive) changedInternalState();
  }

  @override
  bool get impliesAppBarDismissal => !isWide() && super.impliesAppBarDismissal;
}

class _BottomBar extends ConsumerWidget {
  const _BottomBar({required this.selected, required this.onSelected});

  final _Branch selected;
  final ValueChanged<_Branch> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final due = ref.watch(agendaDueCountProvider);

    Widget agendaIcon(IconData icon) => Badge.count(
          count: due,
          isLabelVisible: due > 0,
          child: Icon(icon),
        );

    return NavigationBar(
      selectedIndex: selected.index,
      onDestinationSelected: (i) => onSelected(_Branch.values[i]),
      destinations: [
        NavigationDestination(
          icon: Icon(AppSection.home.icon),
          selectedIcon: Icon(AppSection.home.selectedIcon),
          label: l10n.navHome,
        ),
        NavigationDestination(
          icon: Icon(AppSection.plants.icon),
          selectedIcon: Icon(AppSection.plants.selectedIcon),
          label: l10n.navPlants,
        ),
        NavigationDestination(
          icon: agendaIcon(AppSection.agenda.icon),
          selectedIcon: agendaIcon(AppSection.agenda.selectedIcon),
          label: l10n.navAgenda,
        ),
        NavigationDestination(
          icon: const Icon(Icons.menu),
          label: l10n.navMore,
        ),
      ],
    );
  }
}

class _SideNav extends StatelessWidget {
  const _SideNav({
    required this.selected,
    required this.onSelected,
  });

  final AppSection? selected;
  final ValueChanged<AppSection> onSelected;

  Widget _tile(BuildContext context, AppSection section) => _NavTile(
        icon: section == selected ? section.selectedIcon : section.icon,
        label: section.label(context.l10n),
        selected: section == selected,
        onTap: () => onSelected(section),
        trailing: section == AppSection.agenda ? const AgendaBadge() : null,
      );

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
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Polypodium',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFamily: 'CormorantGaramond',
                        fontWeight: FontWeight.w600,
                        fontSize: 20,
                        letterSpacing: 0.4,
                      ),
                    ),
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
                for (final s in const [
                  AppSection.home,
                  AppSection.plants,
                  AppSection.agenda,
                  AppSection.activity,
                ])
                  _tile(context, s),
                Semantics(
                  header: true,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 16, 16, 6),
                    child: Text(
                      context.l10n.navRegisters,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                for (final s in AppSection.registers) _tile(context, s),
                const SizedBox(height: 10),
                _tile(context, AppSection.settings),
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
