import 'package:flutter/material.dart';

import '../models/calendar_task.dart';
import '../services/calendar_occurrences.dart';
import '../services/calendar_rules.dart';
import '../services/calendar_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/calendar_task_card.dart';
import '../widgets/task_editor_dialog.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.store});

  final CalendarStore store;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarBook _book = CalendarBook();
  DateTime _weekMonday = CalendarOccurrences.mondayOf(DateTime.now());
  String? _error;

  static const _dayShort = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
  static const _months = [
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final book = await widget.store.read();
      setState(() {
        _book = book;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = '$e');
    }
  }

  Future<void> _persist({bool reload = true}) async {
    try {
      await widget.store.write(_book);
      if (reload) {
        await _load();
      } else if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _editTask({
    required DateTime date,
    required DaySlot slot,
    CalendarTask? existing,
  }) async {
    final result = await showDialog<Object>(
      context: context,
      builder: (_) => TaskEditorDialog(date: date, slot: slot, existing: existing),
    );
    if (!mounted || result == null) return;
    try {
      if (result == 'delete' && existing != null) {
        _book.tasks.removeWhere((t) => t.id == existing.id);
      } else if (result is CalendarTask) {
        final clean = CalendarRules.sanitize(
          result,
          existingId: existing?.id,
        );
        final index = _book.tasks.indexWhere((t) => t.id == clean.id);
        if (index >= 0) {
          _book.tasks[index] = clean;
        } else {
          _book.tasks.add(clean);
        }
      }
      await _persist();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _toggle(CalendarTask task, DateTime date) async {
    final index = _book.tasks.indexWhere((t) => t.id == task.id);
    if (index < 0) return;
    setState(() {
      _book.tasks[index] = _book.tasks[index].toggleDone(date);
    });
    await _persist(reload: false);
  }

  void _toggleWeekday(int weekday) {
    final next = {..._book.visibleWeekdays};
    if (next.contains(weekday)) {
      if (next.length == 1) return;
      next.remove(weekday);
    } else {
      next.add(weekday);
    }
    setState(() => _book.visibleWeekdays = next.toList()..sort());
    _persist(reload: false);
  }

  Future<void> _onSecondary({
    required Offset globalPosition,
    required DateTime date,
    required DaySlot slot,
    CalendarTask? task,
  }) async {
    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        globalPosition.dx,
        globalPosition.dy,
        globalPosition.dx,
        globalPosition.dy,
      ),
      color: AppColors.card,
      items: [
        if (task == null)
          const PopupMenuItem(value: 'add', child: Text('Ajouter une tâche'))
        else ...[
          const PopupMenuItem(value: 'edit', child: Text('Modifier')),
          const PopupMenuItem(
            value: 'delete',
            child: Text('Supprimer', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ],
    );
    if (!mounted || selected == null) return;
    if (selected == 'add' || selected == 'edit') {
      await _editTask(date: date, slot: slot, existing: task);
    } else if (selected == 'delete' && task != null) {
      _book.tasks.removeWhere((t) => t.id == task.id);
      await _persist();
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = CalendarOccurrences.visibleDays(_weekMonday, _book.visibleWeekdays);
    final sunday = _weekMonday.add(const Duration(days: 6));
    final rangeLabel = _weekMonday.month == sunday.month
        ? '${_weekMonday.day} – ${sunday.day} ${_months[sunday.month - 1]} ${sunday.year}'
        : '${_weekMonday.day} ${_months[_weekMonday.month - 1]} – ${sunday.day} ${_months[sunday.month - 1]} ${sunday.year}';
    final today = dateOnly(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: ColoredBox(color: AppColors.bg)),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.9, -1.1),
                  radius: 1.2,
                  colors: [Color(0xFF2A2418), Color(0x0014120E)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SEMAINE',
                              style: AppText.outfit(
                                fontSize: 11,
                                letterSpacing: 1.8,
                                color: AppColors.muted,
                              ),
                            ),
                            Text(
                              rangeLabel,
                              style: AppText.display(
                                fontSize: 32,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Semaine précédente',
                        onPressed: () => setState(
                          () => _weekMonday = _weekMonday.subtract(const Duration(days: 7)),
                        ),
                        icon: const Icon(Icons.chevron_left, color: AppColors.ink),
                      ),
                      TextButton(
                        onPressed: () => setState(
                          () => _weekMonday = CalendarOccurrences.mondayOf(DateTime.now()),
                        ),
                        child: Text(
                          'Aujourd’hui',
                          style: AppText.outfit(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Semaine suivante',
                        onPressed: () => setState(
                          () => _weekMonday = _weekMonday.add(const Duration(days: 7)),
                        ),
                        icon: const Icon(Icons.chevron_right, color: AppColors.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < 7; i++)
                        FilterChip(
                          label: Text(_dayShort[i]),
                          selected: _book.visibleWeekdays.contains(i + 1),
                          onSelected: (_) => _toggleWeekday(i + 1),
                          selectedColor: AppColors.accent,
                          checkmarkColor: AppColors.accentInk,
                          labelStyle: TextStyle(
                            color: _book.visibleWeekdays.contains(i + 1)
                                ? AppColors.accentInk
                                : AppColors.ink,
                          ),
                          backgroundColor: AppColors.card,
                          side: const BorderSide(color: AppColors.line),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_error != null)
                    Expanded(
                      child: Center(
                        child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
                      ),
                    )
                  else
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.card.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: days.isEmpty
                            ? const Center(
                                child: Text(
                                  'Choisissez au moins un jour visible.',
                                  style: TextStyle(color: AppColors.muted),
                                ),
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var i = 0; i < days.length; i++) ...[
                                    if (i > 0)
                                      const VerticalDivider(
                                        width: 1,
                                        color: AppColors.line,
                                      ),
                                    Expanded(
                                      child: _DayColumn(
                                        date: days[i],
                                        isToday: days[i] == today,
                                        dayLabel: _dayShort[days[i].weekday - 1],
                                        tasks: _book.tasks,
                                        onAdd: (slot) => _editTask(date: days[i], slot: slot),
                                        onToggle: (task) => _toggle(task, days[i]),
                                        onSecondary: (pos, slot, task) => _onSecondary(
                                          globalPosition: pos,
                                          date: days[i],
                                          slot: slot,
                                          task: task,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.date,
    required this.isToday,
    required this.dayLabel,
    required this.tasks,
    required this.onAdd,
    required this.onToggle,
    required this.onSecondary,
  });

  final DateTime date;
  final bool isToday;
  final String dayLabel;
  final List<CalendarTask> tasks;
  final void Function(DaySlot slot) onAdd;
  final void Function(CalendarTask task) onToggle;
  final void Function(Offset globalPosition, DaySlot slot, CalendarTask? task) onSecondary;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          child: Column(
            children: [
              Text(
                dayLabel,
                style: AppText.outfit(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  color: isToday ? AppColors.accent : AppColors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isToday ? AppColors.accent : Colors.transparent,
                ),
                child: Text(
                  '${date.day}',
                  style: AppText.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isToday ? AppColors.accentInk : AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.line),
        Expanded(
          child: _SlotPane(
            label: 'Matin',
            slot: DaySlot.morning,
            date: date,
            tasks: CalendarOccurrences.forSlot(tasks: tasks, date: date, slot: DaySlot.morning),
            onAdd: () => onAdd(DaySlot.morning),
            onToggle: onToggle,
            onSecondary: onSecondary,
          ),
        ),
        const Divider(height: 1, color: AppColors.line),
        Expanded(
          child: _SlotPane(
            label: 'Après-midi',
            slot: DaySlot.afternoon,
            date: date,
            tasks: CalendarOccurrences.forSlot(tasks: tasks, date: date, slot: DaySlot.afternoon),
            onAdd: () => onAdd(DaySlot.afternoon),
            onToggle: onToggle,
            onSecondary: onSecondary,
          ),
        ),
      ],
    );
  }
}

class _SlotPane extends StatelessWidget {
  const _SlotPane({
    required this.label,
    required this.slot,
    required this.date,
    required this.tasks,
    required this.onAdd,
    required this.onToggle,
    required this.onSecondary,
  });

  final String label;
  final DaySlot slot;
  final DateTime date;
  final List<CalendarTask> tasks;
  final VoidCallback onAdd;
  final void Function(CalendarTask task) onToggle;
  final void Function(Offset globalPosition, DaySlot slot, CalendarTask? task) onSecondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: AppText.outfit(
                    fontSize: 10,
                    letterSpacing: 1.4,
                    color: AppColors.muted,
                  ),
                ),
              ),
              InkWell(
                onTap: onAdd,
                borderRadius: BorderRadius.circular(8),
                child: const Icon(Icons.add, size: 16, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAdd,
              onSecondaryTapDown: (d) => onSecondary(d.globalPosition, slot, null),
              child: tasks.isEmpty
                  ? Center(
                      child: Text(
                        'Clic pour ajouter',
                        textAlign: TextAlign.center,
                        style: AppText.outfit(fontSize: 12, color: AppColors.muted.withValues(alpha: 0.7)),
                      ),
                    )
                  : ListView.separated(
                      itemCount: tasks.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final task = tasks[i];
                        return CalendarTaskCard(
                          task: task,
                          done: task.isDoneOn(date),
                          onToggle: () => onToggle(task),
                          onSecondary: (d) => onSecondary(d.globalPosition, slot, task),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
