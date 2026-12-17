import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/launcher_button.dart';
import '../services/arg_slots.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class ArgSlotsDialog extends StatefulWidget {
  const ArgSlotsDialog({super.key, required this.button});

  final LauncherButton button;

  @override
  State<ArgSlotsDialog> createState() => _ArgSlotsDialogState();
}

class _ArgSlotsDialogState extends State<ArgSlotsDialog> {
  late final List<TextEditingController> _slotValues;
  late final TextEditingController _extra;
  late final List<int> _selected;

  @override
  void initState() {
    super.initState();
    _slotValues = [
      for (final slot in widget.button.argSlots)
        TextEditingController(text: slot.defaultValue),
    ];
    _selected = [
      for (final slot in widget.button.argSlots)
        slot.choices.isEmpty
            ? -1
            : slot.defaultIndex.clamp(0, slot.choices.length - 1),
    ];
    _extra = TextEditingController();
  }

  @override
  void dispose() {
    for (final controller in _slotValues) {
      controller.dispose();
    }
    _extra.dispose();
    super.dispose();
  }

  String _assembled() {
    return ArgSlots.joinValues([
      ..._slotValues.map((controller) => controller.text),
      if (widget.button.askArgs) _extra.text,
    ]);
  }

  void _pickChoice(int slotIndex, int choiceIndex, ArgChoice choice) {
    setState(() {
      _selected[slotIndex] = choiceIndex;
      _slotValues[slotIndex].text = choice.value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(
        t.argsFor(widget.button.title),
        style: AppText.display(color: AppColors.ink),
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < widget.button.argSlots.length; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                _slotBlock(i, widget.button.argSlots[i]),
              ],
              if (widget.button.askArgs) ...[
                const SizedBox(height: 14),
                Text(
                  t.extraArgs,
                  style: AppText.outfit(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _extra,
                  style: const TextStyle(color: AppColors.ink),
                  decoration: _fieldDec('arguments…'),
                  onSubmitted: (_) => Navigator.pop(context, _assembled()),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancel, style: const TextStyle(color: AppColors.ink)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.accentInk,
          ),
          onPressed: () => Navigator.pop(context, _assembled()),
          child: Text(t.launch),
        ),
      ],
    );
  }

  Widget _slotBlock(int index, ArgSlot slot) {
    final title = slot.label.trim().isEmpty
        ? S.of(context).choiceN(index + 1)
        : slot.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppText.outfit(color: AppColors.muted, fontSize: 13),
        ),
        if (slot.choices.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var c = 0; c < slot.choices.length; c++)
                ChoiceChip(
                  label: Text(slot.choices[c].display),
                  selected: _selected[index] == c,
                  selectedColor: AppColors.accent,
                  labelStyle: TextStyle(
                    color: _selected[index] == c
                        ? AppColors.accentInk
                        : AppColors.ink,
                  ),
                  backgroundColor: AppColors.bg,
                  side: const BorderSide(color: AppColors.line),
                  onSelected: (_) => _pickChoice(index, c, slot.choices[c]),
                ),
            ],
          ),
        ],
        const SizedBox(height: 6),
        TextField(
          controller: _slotValues[index],
          style: const TextStyle(color: AppColors.ink, fontFamily: 'Consolas'),
          decoration: _fieldDec(slot.allowCustom ? 'valeur libre…' : 'valeur'),
          inputFormatters: const [],
        ),
      ],
    );
  }

  InputDecoration _fieldDec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.muted),
      filled: true,
      fillColor: AppColors.bg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.line),
      ),
    );
  }
}
