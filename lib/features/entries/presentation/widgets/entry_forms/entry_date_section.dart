import 'package:flutter/material.dart';

import '../../../../../core/l10n/date_formats.dart';
import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/glass_colors.dart';
import '../../../../../core/utils/date_utils.dart';
import 'entry_form_widgets.dart';

/// When the care was done. Never in the future: reminders count from it.
class EntryDateSection extends StatefulWidget {
  const EntryDateSection({
    super.key,
    required this.date,
    required this.onChanged,
    this.quickChoices = true,
  });

  /// Null means now, whenever the entry is saved.
  final DateTime? date;
  final ValueChanged<DateTime?> onChanged;

  /// Whether to offer "now" and "yesterday" besides the calendar.
  final bool quickChoices;

  @override
  State<EntryDateSection> createState() => _EntryDateSectionState();
}

class _EntryDateSectionState extends State<EntryDateSection> {
  bool _pickedFuture = false;

  void _select(DateTime? date) {
    setState(() => _pickedFuture = false);
    widget.onChanged(date);
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final current = widget.date?.toLocal() ?? now;
    final initial = current.isAfter(now) ? now : current;
    final oldest = DateTime(2000);
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(oldest) ? initial : oldest,
      lastDate: now,
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final picked =
        DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (picked.isAfter(DateTime.now())) {
      setState(() => _pickedFuture = true);
      return;
    }
    _select(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = widget.date;
    final isYesterday = date != null && calendarDaysBetween(date) == 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EntrySectionTitle(emoji: '🗓️', label: l10n.entryDateTitle),
        const SizedBox(height: 8),
        if (date != null) ...[
          Text(
            formatDateTime(context, date),
            style: TextStyle(color: context.glass.fg, fontSize: 15),
          ),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (widget.quickChoices) ...[
              _DateChip(
                label: l10n.entryDateNow,
                selected: date == null,
                onTap: () => _select(null),
              ),
              _DateChip(
                label: l10n.activityYesterday,
                selected: isYesterday,
                onTap: () {
                  final now = DateTime.now();
                  _select(DateTime(now.year, now.month, now.day - 1, now.hour,
                      now.minute));
                },
              ),
            ],
            _DateChip(
              label: widget.quickChoices
                  ? l10n.entryDatePick
                  : l10n.entryDateChange,
              icon: Icons.edit_calendar_outlined,
              selected: widget.quickChoices && date != null && !isYesterday,
              onTap: _pick,
            ),
          ],
        ),
        if (_pickedFuture) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.entryDateFuture,
              style: TextStyle(color: context.glass.danger, fontSize: 13),
            ),
          ),
        ],
      ],
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.onPrimary : context.glass.fgMuted;
    return ChoiceChip(
      avatar: icon == null ? null : Icon(icon, size: 18, color: color),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: context.glass.scrim(0.2),
      selectedColor: colors.primary,
      showCheckmark: false,
      labelStyle: TextStyle(
        color: color,
        fontSize: 13,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color:
              selected ? context.glass.tint(0.3) : context.glass.tint(0.12),
        ),
      ),
    );
  }
}
