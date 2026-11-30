import 'package:flutter/material.dart';

import '../models/calendar_task.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

const _weekdays = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
const _months = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

Future<DateTime?> showJournalDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  required Set<String> filledDays,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (context) => JournalDatePickerDialog(
      initialDate: dateOnly(initialDate),
      firstDate: dateOnly(firstDate),
      lastDate: dateOnly(lastDate),
      filledDays: filledDays,
    ),
  );
}

class JournalDatePickerDialog extends StatefulWidget {
  const JournalDatePickerDialog({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.filledDays,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final Set<String> filledDays;

  @override
  State<JournalDatePickerDialog> createState() =>
      _JournalDatePickerDialogState();
}

class _JournalDatePickerDialogState extends State<JournalDatePickerDialog> {
  late DateTime _visibleMonth;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate;
    _visibleMonth = DateTime(_selected.year, _selected.month);
  }

  DateTime get _monthStart => DateTime(_visibleMonth.year, _visibleMonth.month);
  DateTime get _monthEnd =>
      DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0);

  bool get _canGoPrev => DateTime(
    _visibleMonth.year,
    _visibleMonth.month,
  ).isAfter(DateTime(widget.firstDate.year, widget.firstDate.month));

  bool get _canGoNext => DateTime(
    _visibleMonth.year,
    _visibleMonth.month,
  ).isBefore(DateTime(widget.lastDate.year, widget.lastDate.month));

  void _shiftMonth(int delta) {
    final next = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    final firstMonth = DateTime(widget.firstDate.year, widget.firstDate.month);
    final lastMonth = DateTime(widget.lastDate.year, widget.lastDate.month);
    if (next.isBefore(firstMonth) || next.isAfter(lastMonth)) return;
    setState(() => _visibleMonth = next);
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final leading = _monthStart.weekday - 1;
    final dayCount = _monthEnd.day;
    final cells = leading + dayCount;
    final rows = (cells / 7).ceil().clamp(4, 6);

    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Journal du jour',
                style: AppText.display(fontSize: 22, color: AppColors.ink),
              ),
              const SizedBox(height: 6),
              Text(
                'Les jours surlignés ont déjà une note.',
                textAlign: TextAlign.center,
                style: AppText.outfit(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Mois précédent',
                    onPressed: _canGoPrev ? () => _shiftMonth(-1) : null,
                    icon: Icon(
                      Icons.chevron_left,
                      color: _canGoPrev
                          ? AppColors.ink
                          : AppColors.muted.withValues(alpha: 0.35),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${_months[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                      textAlign: TextAlign.center,
                      style: AppText.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Mois suivant',
                    onPressed: _canGoNext ? () => _shiftMonth(1) : null,
                    icon: Icon(
                      Icons.chevron_right,
                      color: _canGoNext
                          ? AppColors.ink
                          : AppColors.muted.withValues(alpha: 0.35),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  for (final label in _weekdays)
                    Expanded(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppText.outfit(
                          fontSize: 11,
                          color: AppColors.muted,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              for (var row = 0; row < rows; row++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      for (var col = 0; col < 7; col++)
                        Expanded(
                          child: _cell(row * 7 + col, leading, dayCount, today),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              const Row(
                children: [
                  _LegendDot(filled: true, label: 'Note écrite'),
                  SizedBox(width: 14),
                  _LegendDot(label: 'Aujourd’hui'),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Annuler',
                      style: TextStyle(color: AppColors.ink),
                    ),
                  ),
                  const SizedBox(width: 4),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, _selected),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.accentInk,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Ouvrir'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell(int index, int leading, int dayCount, DateTime today) {
    final dayNum = index - leading + 1;
    if (dayNum < 1 || dayNum > dayCount) {
      return const SizedBox(height: 38);
    }
    final date = DateTime(_visibleMonth.year, _visibleMonth.month, dayNum);
    final enabled =
        !date.isBefore(widget.firstDate) && !date.isAfter(widget.lastDate);
    final filled = widget.filledDays.contains(dateKey(date));
    final selected = date == _selected;
    final isToday = date == today;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: JournalDayBadge(
        day: dayNum,
        filled: filled,
        selected: selected,
        isToday: isToday,
        enabled: enabled,
        onTap: enabled ? () => setState(() => _selected = date) : null,
      ),
    );
  }
}

class JournalDayBadge extends StatelessWidget {
  const JournalDayBadge({
    super.key,
    required this.day,
    required this.filled,
    this.selected = false,
    this.isToday = false,
    this.enabled = true,
    this.size = 34,
    this.onTap,
  });

  final int day;
  final bool filled;
  final bool selected;
  final bool isToday;
  final bool enabled;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color fill;
    final Color border;
    final Color ink;
    if (!enabled) {
      fill = Colors.transparent;
      border = Colors.transparent;
      ink = AppColors.muted.withValues(alpha: 0.35);
    } else if (selected) {
      fill = AppColors.accent;
      border = AppColors.accent;
      ink = AppColors.accentInk;
    } else if (isToday) {
      fill = filled
          ? AppColors.accent.withValues(alpha: 0.28)
          : Colors.transparent;
      border = AppColors.accent;
      ink = AppColors.ink;
    } else if (filled) {
      fill = AppColors.accent.withValues(alpha: 0.22);
      border = AppColors.accent.withValues(alpha: 0.7);
      ink = AppColors.ink;
    } else {
      fill = Colors.transparent;
      border = Colors.transparent;
      ink = AppColors.ink;
    }

    final badge = SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fill,
                border: border == Colors.transparent
                    ? null
                    : Border.all(color: border, width: 1.5),
              ),
              child: Center(
                child: Text(
                  '$day',
                  style: AppText.outfit(
                    fontSize: size >= 36 ? 16 : 14,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ),
            ),
          ),
          if (filled && enabled)
            Positioned(
              bottom: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: selected ? AppColors.accentInk : AppColors.accent,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox(width: 5, height: 5),
              ),
            ),
        ],
      ),
    );

    if (onTap == null) return badge;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: badge,
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({this.filled = false, required this.label});

  final bool filled;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled
                ? AppColors.accent.withValues(alpha: 0.22)
                : Colors.transparent,
            border: Border.all(color: AppColors.accent, width: 1.4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppText.outfit(fontSize: 11, color: AppColors.muted),
        ),
      ],
    );
  }
}
