import 'package:flutter/material.dart';

import '../models/calendar_task.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'double_outline.dart';

class TaskEditorDialog extends StatefulWidget {
  const TaskEditorDialog({
    super.key,
    required this.date,
    required this.slot,
    this.existing,
  });

  final DateTime date;
  final DaySlot slot;
  final CalendarTask? existing;

  @override
  State<TaskEditorDialog> createState() => _TaskEditorDialogState();
}

class _TaskEditorDialogState extends State<TaskEditorDialog> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _interval;
  late RecurrenceUnit _unit;
  late DaySlot _slot;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    _title = TextEditingController(text: t?.title ?? '');
    _description = TextEditingController(text: t?.description ?? '');
    _interval = TextEditingController(text: '${t?.interval ?? 1}');
    _unit = t?.unit ?? RecurrenceUnit.none;
    _slot = t?.slot ?? widget.slot;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _interval.dispose();
    super.dispose();
  }

  String get _unitNoun {
    return switch (_unit) {
      RecurrenceUnit.day => 'jour(s)',
      RecurrenceUnit.week => 'semaine(s)',
      RecurrenceUnit.month => 'mois',
      RecurrenceUnit.none => '',
    };
  }

  void _submit({bool delete = false}) {
    if (delete) {
      Navigator.pop(context, 'delete');
      return;
    }
    Navigator.pop(
      context,
      CalendarTask(
        id: widget.existing?.id ?? '',
        title: _title.text,
        startDate: widget.existing?.startDate ?? widget.date,
        slot: _slot,
        unit: _unit,
        interval: int.tryParse(_interval.text.trim()) ?? 1,
        description: _description.text,
        completed: widget.existing?.completed ?? const {},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        '${widget.date.day.toString().padLeft(2, '0')}/${widget.date.month.toString().padLeft(2, '0')}/${widget.date.year}';
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(
        widget.existing == null ? 'Nouvelle tâche' : 'Modifier la tâche',
        style: AppText.display(color: AppColors.ink),
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateLabel,
              style: AppText.outfit(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 14),
            DoubleOutlineFocus(
              child: TextField(
                controller: _title,
                autofocus: true,
                style: const TextStyle(color: AppColors.ink),
                decoration: InputDecoration(
                  hintText: 'Titre de la tâche',
                  hintStyle: const TextStyle(color: AppColors.muted),
                  filled: true,
                  fillColor: AppColors.bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                ),
                onSubmitted: (_) => _submit(),
              ),
            ),
            const SizedBox(height: 12),
            DoubleOutlineFocus(
              child: TextField(
                controller: _description,
                minLines: 2,
                maxLines: 4,
                style: const TextStyle(color: AppColors.ink),
                decoration: InputDecoration(
                  hintText: 'Description visible dans l’agenda',
                  hintStyle: const TextStyle(color: AppColors.muted),
                  filled: true,
                  fillColor: AppColors.bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Demi-journée',
              style: AppText.outfit(fontSize: 12, color: AppColors.muted, letterSpacing: 0.6),
            ),
            const SizedBox(height: 8),
            SegmentedButton<DaySlot>(
              segments: const [
                ButtonSegment(value: DaySlot.morning, label: Text('Matin'), icon: Icon(Icons.wb_sunny_outlined)),
                ButtonSegment(
                  value: DaySlot.afternoon,
                  label: Text('Après-midi'),
                  icon: Icon(Icons.wb_twilight_outlined),
                ),
              ],
              selected: {_slot},
              onSelectionChanged: (v) => setState(() => _slot = v.first),
              style: ButtonStyle(
                foregroundColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected) ? AppColors.accentInk : AppColors.ink,
                ),
                backgroundColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected) ? AppColors.accent : AppColors.bg,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Récurrence',
              style: AppText.outfit(fontSize: 12, color: AppColors.muted, letterSpacing: 0.6),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<RecurrenceUnit>(
                  value: _unit,
                  isExpanded: true,
                  dropdownColor: AppColors.card,
                  style: const TextStyle(color: AppColors.ink),
                  items: const [
                    DropdownMenuItem(value: RecurrenceUnit.none, child: Text('Une seule fois')),
                    DropdownMenuItem(value: RecurrenceUnit.day, child: Text('Tous les N jours')),
                    DropdownMenuItem(value: RecurrenceUnit.week, child: Text('Toutes les N semaines')),
                    DropdownMenuItem(value: RecurrenceUnit.month, child: Text('Tous les N mois')),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _unit = v);
                  },
                ),
              ),
            ),
            if (_unit != RecurrenceUnit.none) ...[
              const SizedBox(height: 14),
              DoubleOutlineFocus(
                child: TextField(
                  controller: _interval,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.ink),
                  decoration: InputDecoration(
                    labelText: 'Intervalle (tous les … $_unitNoun)',
                    labelStyle: const TextStyle(color: AppColors.muted),
                    filled: true,
                    fillColor: AppColors.bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.line),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (widget.existing != null)
          TextButton(
            onPressed: () => _submit(delete: true),
            child: const Text('Supprimer', style: TextStyle(color: AppColors.danger)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler', style: TextStyle(color: AppColors.ink)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.accentInk,
          ),
          onPressed: _submit,
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
