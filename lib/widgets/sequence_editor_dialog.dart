import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../l10n/app_strings.dart';
import '../models/action_sequence.dart';
import '../models/launcher_button.dart';
import '../services/sequence_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'double_outline.dart';

class SequenceEditorDialog extends StatefulWidget {
  const SequenceEditorDialog({
    super.key,
    required this.existing,
    required this.buttons,
  });

  final ActionSequence? existing;
  final List<LauncherButton> buttons;

  @override
  State<SequenceEditorDialog> createState() => _SequenceEditorDialogState();
}

class _SequenceEditorDialogState extends State<SequenceEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late Color _color;
  late bool _confirm;
  late List<SequenceStep> _steps;
  final _uuid = const Uuid();

  static const _swatches = [
    Color(0xFF7EB8DA),
    Color(0xFFC4D35A),
    Color(0xFFE07A5F),
    Color(0xFFD4A373),
    Color(0xFFC9A7EB),
    Color(0xFF9BBF8A),
  ];

  @override
  void initState() {
    super.initState();
    final s = widget.existing;
    _title = TextEditingController(text: s?.title ?? '');
    _description = TextEditingController(text: s?.description ?? '');
    _color = AppColors.parseHex(
      s?.color ?? '#7eb8da',
      fallback: const Color(0xFF7EB8DA),
    );
    _confirm = s?.confirm ?? false;
    _steps = [...?s?.steps];
    if (_steps.isEmpty && widget.buttons.isNotEmpty) {
      _steps.add(
        SequenceStep(id: _uuid.v4(), buttonId: widget.buttons.first.id),
      );
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: AppColors.bg,
    hintStyle: const TextStyle(color: AppColors.muted),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final editing = widget.existing != null;
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        editing ? t.editSequence : t.newSequence,
                        style: AppText.display(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: AppColors.ink),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          t.titleLabel,
                          style: AppText.outfit(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DoubleOutlineFocus(
                          child: TextFormField(
                            controller: _title,
                            style: const TextStyle(color: AppColors.ink),
                            decoration: _dec(''),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? t.required
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          t.description,
                          style: AppText.outfit(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DoubleOutlineFocus(
                          child: TextFormField(
                            controller: _description,
                            style: const TextStyle(color: AppColors.ink),
                            decoration: _dec(t.optional),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          t.color,
                          style: AppText.outfit(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final c in _swatches)
                              GestureDetector(
                                onTap: () => setState(() => _color = c),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _color.toARGB32() == c.toARGB32()
                                          ? AppColors.ink
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          t.stepsHelp,
                          style: AppText.outfit(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (widget.buttons.isEmpty)
                          Text(
                            t.needButtonsFirst,
                            style: const TextStyle(color: AppColors.danger),
                          ),
                        for (var i = 0; i < _steps.length; i++) _stepCard(i),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: widget.buttons.isEmpty
                              ? null
                              : () => setState(() {
                                  _steps.add(
                                    SequenceStep(
                                      id: _uuid.v4(),
                                      buttonId: widget.buttons.first.id,
                                      when: _steps.isEmpty
                                          ? 'always'
                                          : 'success',
                                    ),
                                  );
                                }),
                          icon: const Icon(Icons.add),
                          label: Text(t.addStep),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.ink,
                            side: const BorderSide(color: AppColors.line),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Material(
                          color: Colors.transparent,
                          child: CheckboxListTile(
                            value: _confirm,
                            onChanged: (v) =>
                                setState(() => _confirm = v ?? false),
                            contentPadding: EdgeInsets.zero,
                            activeColor: AppColors.accent,
                            title: Text(
                              t.confirmBeforeLaunch,
                              style: AppText.outfit(
                                color: AppColors.ink,
                                fontSize: 14,
                              ),
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (editing)
                      TextButton(
                        onPressed: () => Navigator.pop(context, 'delete'),
                        child: Text(
                          t.delete,
                          style: AppText.outfit(
                            color: AppColors.danger,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        side: const BorderSide(color: AppColors.line),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(t.cancel),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: widget.buttons.isEmpty
                          ? null
                          : () {
                              if (!_formKey.currentState!.validate()) return;
                              try {
                                final saved = SequenceStore.sanitize(
                                  ActionSequence(
                                    id: widget.existing?.id ?? '',
                                    title: _title.text,
                                    description: _description.text,
                                    color: AppColors.toHex(_color),
                                    confirm: _confirm,
                                    steps: _steps,
                                  ),
                                  existingId: widget.existing?.id,
                                );
                                Navigator.pop(context, saved);
                              } catch (e) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text('$e')));
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.accentInk,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(t.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepCard(int index) {
    final step = _steps[index];
    final buttonIds = widget.buttons.map((b) => b.id).toList();
    final selected = buttonIds.contains(step.buttonId)
        ? step.buttonId
        : (buttonIds.isEmpty ? null : buttonIds.first);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  S.of(context).stepN(index + 1),
                  style: AppText.outfit(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (index > 0)
                  IconButton(
                    tooltip: S.of(context).moveUp,
                    onPressed: () => setState(() {
                      final item = _steps.removeAt(index);
                      _steps.insert(index - 1, item);
                    }),
                    icon: const Icon(
                      Icons.arrow_upward,
                      size: 18,
                      color: AppColors.muted,
                    ),
                  ),
                if (index < _steps.length - 1)
                  IconButton(
                    tooltip: S.of(context).moveDown,
                    onPressed: () => setState(() {
                      final item = _steps.removeAt(index);
                      _steps.insert(index + 1, item);
                    }),
                    icon: const Icon(
                      Icons.arrow_downward,
                      size: 18,
                      color: AppColors.muted,
                    ),
                  ),
                if (_steps.length > 1)
                  IconButton(
                    tooltip: S.of(context).remove,
                    onPressed: () => setState(() => _steps.removeAt(index)),
                    icon: const Icon(
                      Icons.close,
                      size: 18,
                      color: AppColors.danger,
                    ),
                  ),
              ],
            ),
            if (index == 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  S.of(context).alwaysFirst,
                  style: AppText.outfit(color: AppColors.muted, fontSize: 12),
                ),
              )
            else ...[
              Text(
                S.of(context).runThisStep,
                style: AppText.outfit(color: AppColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                key: ValueKey('${step.id}-when'),
                initialValue: step.when,
                dropdownColor: AppColors.bg2,
                style: const TextStyle(color: AppColors.ink, fontSize: 14),
                decoration: _dec(''),
                items: [
                  DropdownMenuItem(
                    value: 'always',
                    child: Text(S.of(context).always),
                  ),
                  DropdownMenuItem(
                    value: 'success',
                    child: Text(S.of(context).ifPreviousOk),
                  ),
                  DropdownMenuItem(
                    value: 'failure',
                    child: Text(S.of(context).ifPreviousFailed),
                  ),
                  DropdownMenuItem(
                    value: 'exitCode',
                    child: Text(S.of(context).ifExitCode),
                  ),
                ],
                onChanged: (v) => setState(() {
                  _steps[index] = step.copyWith(when: v ?? 'always');
                }),
              ),
              if (step.when == 'exitCode') ...[
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: '${step.exitCode ?? 0}',
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.ink),
                  decoration: _dec(S.of(context).exitCodeHint),
                  onChanged: (v) => _steps[index] = step.copyWith(
                    exitCode: int.tryParse(v.trim()) ?? 0,
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],
            Text(
              S.of(context).button,
              style: AppText.outfit(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              key: ValueKey('${step.id}-button'),
              initialValue: selected,
              dropdownColor: AppColors.bg2,
              style: const TextStyle(color: AppColors.ink, fontSize: 14),
              decoration: _dec(''),
              items: [
                for (final b in widget.buttons)
                  DropdownMenuItem(value: b.id, child: Text(b.title)),
              ],
              onChanged: (v) => setState(() {
                if (v != null) _steps[index] = step.copyWith(buttonId: v);
              }),
            ),
          ],
        ),
      ),
    );
  }
}
