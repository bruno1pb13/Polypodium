import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/enums.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../entries/domain/entry_model.dart';
import '../../../entries/presentation/providers/entries_providers.dart';
import '../../../entries/presentation/screens/add_entry_screen.dart';
import '../../../entries/presentation/watering_actions.dart';
import '../../../plants/presentation/screens/plant_detail_screen.dart';
import '../../../plants/presentation/widgets/plant_status.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/agenda_task.dart';
import '../providers/agenda_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/adaptive_layout.dart';
import '../../../weather/presentation/watering_adjustment_text.dart';

/// Pending care of every active plant: overdue, due today and coming up in
/// the next [agendaHorizonDays] days, with quick actions per task or for
/// several selected at once.
class AgendaScreen extends ConsumerStatefulWidget {
  const AgendaScreen({super.key});

  @override
  ConsumerState<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends ConsumerState<AgendaScreen> {
  /// Keys of the selected tasks; selecting is on while there is any.
  final _selected = <String>{};
  bool _recording = false;

  void _clearSelection() => setState(_selected.clear);

  void _toggle(AgendaTask task) => setState(() {
        if (!_selected.remove(task.key)) _selected.add(task.key);
      });

  List<AgendaTask> get _selectedTasks => [
        for (final t in ref.read(agendaTasksProvider).value ?? const <AgendaTask>[])
          if (_selected.contains(t.key)) t,
      ];

  /// Records a plain entry for each selected task. A pesticide needs to say
  /// which product was used, so those stay selected.
  Future<void> _markSelectedDone() async {
    if (_recording) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final errorColor = Theme.of(context).colorScheme.error;
    final done = [
      for (final t in _selectedTasks)
        if (t.kind != AgendaTaskKind.pesticide) t,
    ];
    if (done.isEmpty) {
      messenger.showSnackBar(
          SnackBar(content: Text(l10n.agendaPesticideNeedsForm)));
      return;
    }
    _recording = true;
    final mutations = ref.read(entryMutationsProvider);
    final now = DateTime.now();
    try {
      final created = await mutations.createMany([
        for (final t in done)
          EntryModel(
            id: const Uuid().v4(),
            plantId: t.plant.plant.id,
            date: now,
            type: t.entryType,
            createdAt: now,
          ),
      ]);
      showCreatedWithUndo(messenger, l10n, mutations, created,
          message: l10n.agendaDoneCount(done.length),
          undoneMessage: l10n.agendaDoneUndone);
      if (mounted) setState(() => _selected.removeAll(done.map((t) => t.key)));
    } catch (e) {
      debugPrint('[AgendaScreen] $e');
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(
          content: Text(l10n.entrySaveFailed),
          backgroundColor: errorColor,
        ));
      }
    } finally {
      _recording = false;
    }
  }

  void _postponeSelected(_Postpone by) {
    _postpone(context, ref, _selectedTasks, by);
    _clearSelection();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _selected.isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _clearSelection();
        },
        child: _buildScaffold(context),
      );

  AppBar _selectionBar(BuildContext context, List<AgendaTask> tasks) {
    final l10n = context.l10n;
    return AppBar(
      backgroundColor: Colors.black87,
      elevation: 0,
      systemOverlayStyle: AppTheme.overlayLight,
      iconTheme: const IconThemeData(color: Colors.white),
      leading: IconButton(
        icon: const Icon(Icons.close),
        tooltip: l10n.cancelSelection,
        onPressed: _clearSelection,
      ),
      title: Text(
        MediaQuery.sizeOf(context).width < 600
            ? '${_selected.length}'
            : l10n.selectedCount(_selected.length),
        semanticsLabel: l10n.selectedCount(_selected.length),
        style: const TextStyle(color: Colors.white),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.select_all),
          tooltip: l10n.selectAllPlants,
          onPressed: () =>
              setState(() => _selected.addAll(tasks.map((t) => t.key))),
        ),
        PopupMenuButton<_Postpone>(
          icon: const Icon(Icons.schedule),
          tooltip: l10n.agendaPostponeSelected,
          onSelected: _postponeSelected,
          itemBuilder: (context) => _postponeItems(l10n),
        ),
        IconButton(
          icon: const Icon(Icons.done_all),
          tooltip: l10n.agendaMarkSelectedDone,
          onPressed: _markSelectedDone,
        ),
      ],
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final tasksAsync = ref.watch(agendaTasksProvider);
    final byLocation = ref.watch(agendaByLocationProvider);
    // A task done or moved meanwhile leaves the selection.
    _selected.retainAll(
        {for (final t in tasksAsync.value ?? const <AgendaTask>[]) t.key});
    final dueIrrigation = (tasksAsync.value ?? const <AgendaTask>[])
        .where((t) => t.isDue && t.kind == AgendaTaskKind.irrigation)
        .map((t) => t.plant.plant.id)
        .toList();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: _selected.isNotEmpty
          ? _selectionBar(context, tasksAsync.value ?? const [])
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: IconThemeData(color: context.glass.fg),
              title: Text(
                context.l10n.navAgenda,
                style: TextStyle(
                  color: context.glass.fg,
                  fontWeight: FontWeight.w600,
                  shadows: [
                    Shadow(
                      color: context.glass.shadow(Colors.black45),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(byLocation
                      ? Icons.calendar_today_outlined
                      : Icons.location_on_outlined),
                  tooltip: byLocation
                      ? context.l10n.agendaGroupByDay
                      : context.l10n.agendaGroupByLocation,
                  onPressed: ref.read(agendaByLocationProvider.notifier).toggle,
                ),
                if (dueIrrigation.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.water_drop_outlined),
                    tooltip: context.l10n.waterAll,
                    onPressed: () => waterPlants(context, ref, dueIrrigation),
                  ),
              ],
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
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.glass.scrim(0.5),
                    Colors.transparent,
                    context.glass.scrim(0.3),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: tasksAsync.when(
              loading: () => Center(
                child: CircularProgressIndicator(color: context.glass.fg),
              ),
              error: (e, _) => Center(
                child: Text(
                  context.l10n.errorGeneric('$e'),
                  style: TextStyle(color: context.glass.fg),
                ),
              ),
              data: (tasks) {
                if (tasks.isEmpty) return const _EmptyState();
                return LayoutBuilder(builder: (context, constraints) {
                  final buckets = [
                    for (final bucket in AgendaBucket.values)
                      if (tasks.any((t) => t.bucket == bucket)) bucket,
                  ];
                  final columns = !byLocation &&
                          constraints.maxWidth >= kTwoPaneBreakpoint
                      ? buckets
                      : const <AgendaBucket>[];
                  if (columns.length < 2) {
                    final rows = byLocation
                        ? _rowsByLocation(context, tasks)
                        : _rows(context, tasks);
                    return ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: centeredGutter(constraints.maxWidth, 760,
                            gutter: 0),
                      ).copyWith(top: 8, bottom: 80),
                      itemCount: rows.length,
                      itemBuilder: (ctx, i) => rows[i],
                    );
                  }
                  // Wide: one column per section, side by side.
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final bucket in columns)
                        Expanded(
                          child: Builder(builder: (context) {
                            final rows = _rows(context, [
                              for (final t in tasks)
                                if (t.bucket == bucket) t,
                            ]);
                            return ListView.builder(
                              primary: false,
                              padding:
                                  const EdgeInsets.only(top: 8, bottom: 80),
                              itemCount: rows.length,
                              itemBuilder: (ctx, i) => rows[i],
                            );
                          }),
                        ),
                    ],
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Section headers interleaved with the task rows. Tasks arrive sorted,
  /// so each section (and each upcoming day) is a contiguous run.
  List<Widget> _rows(BuildContext context, List<AgendaTask> tasks) {
    final l10n = context.l10n;
    final dayFormat = DateFormat.MEd(l10n.localeName);
    final rows = <Widget>[];
    AgendaBucket? bucket;
    DateTime? day;
    for (final task in tasks) {
      if (task.bucket != bucket) {
        bucket = task.bucket;
        final count = tasks.where((t) => t.bucket == bucket).length;
        rows.add(_SectionHeader(
          title: switch (bucket) {
            AgendaBucket.overdue => l10n.agendaOverdue,
            AgendaBucket.today => l10n.agendaToday,
            AgendaBucket.upcoming => l10n.agendaNextDays(agendaHorizonDays),
          },
          count: count,
        ));
      }
      if (bucket == AgendaBucket.upcoming && task.dueDate != day) {
        day = task.dueDate;
        rows.add(_DayHeader(
          title: task.daysRelative == -1
              ? l10n.agendaTomorrow
              : dayFormat.format(task.dueDate),
        ));
      }
      rows.add(_item(task));
    }
    return rows;
  }

  Widget _item(AgendaTask task, {bool showDay = false}) => _AgendaTaskItem(
        key: ValueKey(task.key),
        task: task,
        showDay: showDay,
        isSelectionMode: _selected.isNotEmpty,
        isSelected: _selected.contains(task.key),
        onToggleSelect: () => _toggle(task),
      );

  /// One section per location, in name order, for a round of the garden
  /// place by place. Plants without one come last.
  List<Widget> _rowsByLocation(BuildContext context, List<AgendaTask> tasks) {
    final sections = <String, List<AgendaTask>>{};
    final names = <String, String>{};
    for (final task in tasks) {
      final location = task.plant.location;
      (sections[location?.id ?? ''] ??= []).add(task);
      names[location?.id ?? ''] =
          location?.name ?? context.l10n.plantFilterNoLocation;
    }
    final ids = sections.keys.toList()
      ..sort((a, b) {
        if (a.isEmpty != b.isEmpty) return a.isEmpty ? 1 : -1;
        return names[a]!.toLowerCase().compareTo(names[b]!.toLowerCase());
      });
    return [
      for (final id in ids) ...[
        _SectionHeader(title: names[id]!, count: sections[id]!.length),
        for (final task in sections[id]!) _item(task, showDay: true),
      ],
    ];
  }
}

/// Ways to put a task off: by days, or [days] null to skip this round.
typedef _Postpone = ({int? days});

List<PopupMenuEntry<_Postpone>> _postponeItems(AppLocalizations l10n) => [
      for (final days in const [1, 3, 7])
        PopupMenuItem(
          value: (days: days),
          child: Text(l10n.agendaPostponeDays(days)),
        ),
      PopupMenuItem(
        value: (days: null),
        child: Text(l10n.agendaSkip),
      ),
    ];

void _postpone(BuildContext context, WidgetRef ref, List<AgendaTask> tasks,
    _Postpone by) {
  if (tasks.isEmpty) return;
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final notifier = ref.read(agendaPostponementsProvider.notifier);
  final before = ref.read(agendaPostponementsProvider);
  if (by.days case final days?) {
    notifier.postpone(tasks, days);
  } else {
    notifier.skip(tasks);
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(by.days == null
          ? l10n.agendaSkipped(tasks.length)
          : l10n.agendaPostponed(tasks.length)),
      duration: const Duration(seconds: 6),
      persist: false,
      action: SnackBarAction(
        label: l10n.undo,
        onPressed: () => notifier.replace(before),
      ),
    ));
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Semantics(
        header: true,
        child: Text(
          '$title ($count)',
          style: TextStyle(
            color: context.glass.fg,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            shadows: [
              Shadow(
                color: context.glass.shadow(Colors.black45),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  final String title;

  const _DayHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 2),
      child: Text(
        title,
        style: TextStyle(
          color: context.glass.fgMuted,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          shadows: [
            Shadow(color: context.glass.shadow(Colors.black45), blurRadius: 4),
          ],
        ),
      ),
    );
  }
}

class _AgendaTaskItem extends ConsumerWidget {
  final AgendaTask task;

  /// Whether to say the day it is due, where no header does.
  final bool showDay;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback onToggleSelect;

  const _AgendaTaskItem({
    super.key,
    required this.task,
    required this.showDay,
    required this.isSelectionMode,
    required this.isSelected,
    required this.onToggleSelect,
  });

  /// Today, tomorrow or the date; late tasks have their own chip.
  String? _dayText(AppLocalizations l10n) => switch (task.daysRelative) {
        > 0 => null,
        0 => l10n.agendaToday,
        -1 => l10n.agendaTomorrow,
        _ => DateFormat.MEd(l10n.localeName).format(task.dueDate),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final transparencyEnabled = ref.watch(transparencyEnabledNotifierProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final pws = task.plant;
    final isIrrigation = task.kind == AgendaTaskKind.irrigation;
    final taskLabel = task.kind == AgendaTaskKind.pesticide
        ? l10n.agendaPesticideTask
        : task.entryType.label(l10n);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: transparencyEnabled
              ? ImageFilter.blur(sigmaX: 10, sigmaY: 10)
              : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: Container(
            decoration: BoxDecoration(
              color: transparencyEnabled
                  ? context.glass.glassFill
                  : colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? colorScheme.primary
                    : transparencyEnabled
                        ? context.glass.tint(0.1)
                        : Colors.transparent,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: InkWell(
              onLongPress: onToggleSelect,
              onTap: isSelectionMode
                  ? onToggleSelect
                  : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PlantDetailScreen(plantId: pws.plant.id),
                        ),
                      ),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    12, 12, isSelectionMode ? 12 : 0, 12),
                child: Row(
                  children: [
                    if (isSelectionMode) ...[
                      Semantics(
                        checked: isSelected,
                        label: l10n.selectPlant(pws.plant.nickname),
                        child: Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: isSelected
                              ? colorScheme.primary
                              : transparencyEnabled
                                  ? context.glass.fgMuted
                                  : colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: transparencyEnabled
                            ? context.glass.tint(0.1)
                            : colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      // The task label below already names the type.
                      child: ExcludeSemantics(
                        child: Text(
                          task.entryType.emoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pws.plant.nickname,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: transparencyEnabled
                                  ? context.glass.fg
                                  : colorScheme.onSurfaceVariant,
                              shadows: transparencyEnabled
                                  ? [
                                      Shadow(
                                        color: context.glass
                                            .shadow(Colors.black26),
                                        offset: Offset(0, 1),
                                        blurRadius: 2,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$taskLabel'
                            '${pws.location != null ? ' • ${pws.location!.name}' : ''}',
                            style: TextStyle(
                              fontSize: 13,
                              color: transparencyEnabled
                                  ? context.glass.fgMuted
                                  : colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.7),
                            ),
                          ),
                          if (isIrrigation)
                            if (pws.activeWateringAdjustment
                                case final adjustment?) ...[
                              const SizedBox(height: 2),
                              Builder(builder: (context) {
                                final text =
                                    wateringAdjustmentText(l10n, adjustment);
                                return Text(
                                  '${text.emoji} ${text.label}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: transparencyEnabled
                                        ? context.glass.fgMuted
                                        : colorScheme.onSurfaceVariant
                                            .withValues(alpha: 0.7),
                                  ),
                                );
                              }),
                            ],
                          if ([
                            if (showDay) _dayText(l10n),
                            if (task.isPostponed) l10n.agendaPostponedTag,
                          ].nonNulls.toList()
                              case final notes when notes.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              notes.join(' • '),
                              style: TextStyle(
                                fontSize: 12,
                                color: transparencyEnabled
                                    ? context.glass.fgMuted
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          if (task.bucket == AgendaBucket.overdue) ...[
                            const SizedBox(height: 6),
                            PlantStatusChip(
                              label: l10n.reminderOverdue(task.daysRelative),
                              tone: StatusTone.danger,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (!isSelectionMode) ...[
                      const SizedBox(width: 8),
                      // Capped so large text sizes wrap the label instead of
                      // squeezing the plant name out.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.3,
                        ),
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: transparencyEnabled
                                ? context.glass.fg
                                : colorScheme.primary,
                          ),
                          onPressed: isIrrigation
                              ? () => waterPlants(context, ref, [pws.plant.id])
                              : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddEntryScreen(
                                        plantId: pws.plant.id,
                                        initialType: task.entryType,
                                      ),
                                    ),
                                  ),
                          child: Text(isIrrigation
                              ? l10n.notificationActionWatered
                              : l10n.agendaRecord),
                        ),
                      ),
                      PopupMenuButton<VoidCallback>(
                        icon: Icon(
                          Icons.more_vert,
                          color: transparencyEnabled
                              ? context.glass.fgMuted
                              : colorScheme.onSurfaceVariant,
                        ),
                        tooltip: l10n.agendaTaskOptions(
                            taskLabel, pws.plant.nickname),
                        onSelected: (run) => run(),
                        itemBuilder: (_) => [
                          for (final item in _postponeItems(l10n)
                              .cast<PopupMenuItem<_Postpone>>())
                            PopupMenuItem(
                              value: () =>
                                  _postpone(context, ref, [task], item.value!),
                              child: item.child,
                            ),
                          if (task.isPostponed)
                            PopupMenuItem(
                              value: () => ref
                                  .read(agendaPostponementsProvider.notifier)
                                  .restore([task]),
                              child: Text(l10n.agendaRestore),
                            ),
                          const PopupMenuDivider(),
                          PopupMenuItem(
                            value: onToggleSelect,
                            child: Text(l10n.plantMenuSelect),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.event_available_outlined,
            size: 64,
            color: context.glass.tint(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.agendaAllCaughtUp,
            style: TextStyle(color: context.glass.fg, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.agendaAllCaughtUpHint(agendaHorizonDays),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: context.glass.fgMuted),
          ),
        ],
      ),
    );
  }
}
