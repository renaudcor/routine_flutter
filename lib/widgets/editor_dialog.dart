import 'package:file_picker/file_picker.dart';

import '../l10n/app_strings.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/button_section.dart';
import '../models/launcher_button.dart';
import '../services/button_store.dart';
import '../services/icon_file.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/preset_icons.dart';
import 'double_outline.dart';

class EditorDialog extends StatefulWidget {
  const EditorDialog({
    super.key,
    required this.existing,
    required this.sections,
    this.iconsDirectory,
  });

  final LauncherButton? existing;
  final List<ButtonSection> sections;
  final String? iconsDirectory;

  @override
  State<EditorDialog> createState() => _EditorDialogState();
}

class _EditorDialogState extends State<EditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final String _id;
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _command;
  late final TextEditingController _args;
  late final TextEditingController _cwd;
  late String _mode;
  late String _sectionId;
  late String _output;
  late String _iconPreset;
  late String _iconPath;
  late Color _color;
  late bool _confirm;
  late bool _askArgs;
  late final List<_SlotDraft> _slots;
  late final List<_PresetDraft> _presets;

  static const _swatches = [
    Color(0xFFC4D35A),
    Color(0xFFE07A5F),
    Color(0xFF7EB8DA),
    Color(0xFFD4A373),
    Color(0xFFB08D57),
    Color(0xFF9BBF8A),
    Color(0xFFC9A7EB),
    Color(0xFFF3EAD8),
  ];

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    _id = b?.id ?? const Uuid().v4();
    _title = TextEditingController(text: b?.title ?? '');
    _description = TextEditingController(text: b?.description ?? '');
    _command = TextEditingController(text: b?.command ?? '');
    _args = TextEditingController(text: b?.args ?? '');
    _cwd = TextEditingController(text: b?.cwd ?? '');
    _mode = b?.mode ?? 'auto';
    _sectionId = b?.sectionId ?? widget.sections.first.id;
    _output = b?.output ?? 'app';
    _iconPreset = b?.iconPreset ?? '';
    _iconPath = b?.iconPath ?? '';
    _color = AppColors.parseHex(b?.color ?? '#c4d35a');
    _confirm = b?.confirm ?? false;
    _askArgs = b?.askArgs ?? false;
    _slots = [
      for (final slot in b?.argSlots ?? const <ArgSlot>[])
        _SlotDraft.fromSlot(slot),
    ];
    _presets = [
      for (final preset in b?.stdinPresets ?? const <StdinPreset>[])
        _PresetDraft.fromPreset(preset),
    ];
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _command.dispose();
    _args.dispose();
    _cwd.dispose();
    for (final slot in _slots) {
      slot.dispose();
    }
    for (final preset in _presets) {
      preset.dispose();
    }
    super.dispose();
  }

  List<ArgSlot> _collectSlots() {
    return [for (final slot in _slots) slot.toSlot()];
  }

  List<StdinPreset> _collectPresets() {
    return [for (final preset in _presets) preset.toPreset()];
  }

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: AppColors.bg,
    hintStyle: const TextStyle(color: AppColors.muted),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );

  Widget _field(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.outfit(color: AppColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Future<void> _pickIcon() async {
    final dir = widget.iconsDirectory;
    if (dir == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).iconWebUnavailable)));
      return;
    }
    final path = await pickAndStoreIcon(iconsDirectory: dir, buttonId: _id);
    if (path == null || !mounted) return;
    setState(() {
      _iconPath = path;
      _iconPreset = '';
    });
  }

  Future<void> _pickCommand() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).browseDesktopOnly)));
      return;
    }
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: S.of(context).chooseFile,
    );
    final path = result?.files.single.path;
    if (path == null || !mounted) return;
    setState(() {
      _command.text = path;
      if (_title.text.trim().isEmpty) {
        final name = path.replaceAll('\\', '/').split('/').last;
        final dot = name.lastIndexOf('.');
        _title.text = dot > 0 ? name.substring(0, dot) : name;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final editing = widget.existing != null;
    final sectionIds = widget.sections.map((s) => s.id).toList();
    final sectionValue = sectionIds.contains(_sectionId)
        ? _sectionId
        : sectionIds.first;
    final dialogWidth = (MediaQuery.sizeOf(context).width - 48).clamp(
      320.0,
      960.0,
    );
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: dialogWidth,
          maxWidth: dialogWidth,
          maxHeight: 760,
        ),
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
                        editing ? t.editButton : t.newButton,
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
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _field(
                          t.titleLabel,
                          DoubleOutlineFocus(
                            child: TextFormField(
                              controller: _title,
                              maxLength: 80,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec('').copyWith(counterText: ''),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? t.required
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          t.description,
                          DoubleOutlineFocus(
                            child: TextFormField(
                              controller: _description,
                              maxLength: 160,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec(t.optional)
                                  .copyWith(counterText: ''),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          t.section,
                          DoubleOutlineFocus(
                            child: DropdownButtonFormField<String>(
                              initialValue: sectionValue,
                              dropdownColor: AppColors.bg2,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec(''),
                              items: [
                                for (final s in widget.sections)
                                  DropdownMenuItem(
                                    value: s.id,
                                    child: Text(s.title),
                                  ),
                              ],
                              onChanged: (v) => _sectionId = v ?? sectionValue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          t.commandOrPath,
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: DoubleOutlineFocus(
                                  child: TextFormField(
                                    controller: _command,
                                    style: const TextStyle(
                                      color: AppColors.ink,
                                    ),
                                    decoration: _dec(
                                      r'C:\scripts\job.ps1  ou  notepad.exe  ou  dir',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                        ? t.required
                                        : null,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Tooltip(
                                message: t.browseFile,
                                child: IconButton.filled(
                                  onPressed: _pickCommand,
                                  style: IconButton.styleFrom(
                                    backgroundColor: AppColors.accent,
                                    foregroundColor: AppColors.accentInk,
                                  ),
                                  icon: const Icon(Icons.folder_open),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          t.argumentsOptional,
                          DoubleOutlineFocus(
                            child: TextFormField(
                              controller: _args,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec('--verbose "un dossier"'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _slotsEditor(),
                        const SizedBox(height: 16),
                        _presetsEditor(),
                        const SizedBox(height: 12),
                        _field(
                          t.workingFolder,
                          DoubleOutlineFocus(
                            child: TextFormField(
                              controller: _cwd,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec(r'C:\chemin (vide = défaut)'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          t.typeLabel,
                          DoubleOutlineFocus(
                            child: DropdownButtonFormField<String>(
                              initialValue: _mode,
                              dropdownColor: AppColors.bg2,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec(''),
                              items: [
                                DropdownMenuItem(
                                  value: 'auto',
                                  child: Text(t.automatic),
                                ),
                                DropdownMenuItem(
                                  value: 'exe',
                                  child: Text(t.executable),
                                ),
                                DropdownMenuItem(
                                  value: 'script',
                                  child: Text(t.scriptType),
                                ),
                                DropdownMenuItem(
                                  value: 'shell',
                                  child: Text(t.shellCommand),
                                ),
                              ],
                              onChanged: (v) => _mode = v ?? 'auto',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          t.output,
                          DoubleOutlineFocus(
                            child: DropdownButtonFormField<String>(
                              initialValue: _output,
                              dropdownColor: AppColors.bg2,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec(''),
                              items: [
                                DropdownMenuItem(
                                  value: 'app',
                                  child: Text(t.logInApp),
                                ),
                                DropdownMenuItem(
                                  value: 'native',
                                  child: Text(t.nativeTerminal),
                                ),
                              ],
                              onChanged: (v) => _output = v ?? 'app',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          t.icon,
                          style: AppText.outfit(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _iconChip(
                              selected:
                                  _iconPreset.isEmpty && _iconPath.isEmpty,
                              onTap: () => setState(() {
                                _iconPreset = '';
                                _iconPath = '';
                              }),
                              child: const Icon(
                                Icons.horizontal_rule,
                                size: 18,
                                color: AppColors.muted,
                              ),
                            ),
                            for (final e in PresetIcons.names.entries)
                              _iconChip(
                                selected:
                                    _iconPreset == e.key && _iconPath.isEmpty,
                                onTap: () => setState(() {
                                  _iconPreset = e.key;
                                  _iconPath = '';
                                }),
                                child: Icon(
                                  e.value,
                                  size: 18,
                                  color: AppColors.ink,
                                ),
                              ),
                            _iconChip(
                              selected: _iconPath.isNotEmpty,
                              onTap: _pickIcon,
                              child: const Icon(
                                Icons.folder_open,
                                size: 18,
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _field(
                          t.color,
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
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
                        ),
                        Material(
                          color: Colors.transparent,
                          child: Column(
                            children: [
                              CheckboxListTile(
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
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                              CheckboxListTile(
                                value: _askArgs,
                                onChanged: (v) =>
                                    setState(() => _askArgs = v ?? false),
                                contentPadding: EdgeInsets.zero,
                                activeColor: AppColors.accent,
                                title: Text(
                                  t.askExtraArgs,
                                  style: AppText.outfit(
                                    color: AppColors.ink,
                                    fontSize: 14,
                                  ),
                                ),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ],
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
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context, 'delete'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(color: Color(0x59E07A5F)),
                          shape: const StadiumBorder(),
                        ),
                        child: Text(t.delete),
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
                      onPressed: () {
                        if (!_formKey.currentState!.validate()) return;
                        try {
                          final saved = ButtonStore.sanitize(
                            LauncherButton(
                              id: _id,
                              title: _title.text,
                              description: _description.text,
                              command: _command.text,
                              args: _args.text,
                              cwd: _cwd.text,
                              mode: _mode,
                              color: AppColors.toHex(_color),
                              confirm: _confirm,
                              askArgs: _askArgs,
                              argSlots: _collectSlots(),
                              stdinPresets: _collectPresets(),
                              sectionId: _sectionId,
                              sortIndex: widget.existing?.sortIndex ?? 0,
                              iconPreset: _iconPreset,
                              iconPath: _iconPath,
                              output: _output,
                            ),
                            existingId: _id,
                          );
                          Navigator.pop(context, saved);
                        } catch (e) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text('$e')));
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

  Widget _slotsEditor() {
    final t = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                t.launchChoices,
                style: AppText.outfit(color: AppColors.muted, fontSize: 13),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _slots.add(_SlotDraft.empty())),
              icon: const Icon(Icons.add, size: 18, color: AppColors.accent),
              label: Text(
                t.addChoice,
                style: const TextStyle(color: AppColors.accent),
              ),
            ),
          ],
        ),
        Text(
          t.choicesHelp,
          style: AppText.outfit(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _slots.length; i++) _slotCard(i),
      ],
    );
  }

  Widget _slotCard(int index) {
    final slot = _slots[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.bg.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: slot.label,
                    style: const TextStyle(color: AppColors.ink),
                    decoration: _dec(S.of(context).labelExample),
                  ),
                ),
                IconButton(
                  tooltip: S.of(context).moveUp,
                  onPressed: index == 0
                      ? null
                      : () => setState(() {
                          final item = _slots.removeAt(index);
                          _slots.insert(index - 1, item);
                        }),
                  icon: const Icon(
                    Icons.arrow_upward,
                    size: 18,
                    color: AppColors.muted,
                  ),
                ),
                IconButton(
                  tooltip: S.of(context).moveDown,
                  onPressed: index >= _slots.length - 1
                      ? null
                      : () => setState(() {
                          final item = _slots.removeAt(index);
                          _slots.insert(index + 1, item);
                        }),
                  icon: const Icon(
                    Icons.arrow_downward,
                    size: 18,
                    color: AppColors.muted,
                  ),
                ),
                IconButton(
                  tooltip: S.of(context).delete,
                  onPressed: () => setState(() {
                    _slots.removeAt(index).dispose();
                  }),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
            CheckboxListTile(
              value: slot.allowCustom,
              onChanged: (value) =>
                  setState(() => slot.allowCustom = value ?? false),
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeColor: AppColors.accent,
              title: Text(
                S.of(context).includeFreeField,
                style: AppText.outfit(color: AppColors.ink, fontSize: 13),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            for (var c = 0; c < slot.choices.length; c++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: S.of(context).defaultValue,
                      onPressed: () => setState(() => slot.defaultIndex = c),
                      icon: Icon(
                        slot.defaultIndex == c ? Icons.star : Icons.star_border,
                        size: 18,
                        color: slot.defaultIndex == c
                            ? AppColors.accent
                            : AppColors.muted,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: slot.choices[c].label,
                        style: const TextStyle(color: AppColors.ink),
                        decoration: _dec(S.of(context).displayName),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: slot.choices[c].value,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontFamily: 'Consolas',
                        ),
                        decoration: _dec(S.of(context).valueExample),
                      ),
                    ),
                    IconButton(
                      tooltip: S.of(context).remove,
                      onPressed: () => setState(() {
                        slot.choices.removeAt(c).dispose();
                        if (slot.defaultIndex >= slot.choices.length) {
                          slot.defaultIndex = slot.choices.isEmpty
                              ? 0
                              : slot.choices.length - 1;
                        }
                      }),
                      icon: const Icon(
                        Icons.close,
                        size: 16,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () =>
                    setState(() => slot.choices.add(_ChoiceDraft())),
                icon: const Icon(Icons.add, size: 16, color: AppColors.accent),
                label: Text(
                  S.of(context).option,
                  style: const TextStyle(color: AppColors.accent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _presetsEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                S.of(context).presetReplies,
                style: AppText.outfit(color: AppColors.muted, fontSize: 13),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _presets.add(_PresetDraft())),
              icon: const Icon(Icons.add, size: 18, color: AppColors.accent),
              label: Text(
                S.of(context).add,
                style: const TextStyle(color: AppColors.accent),
              ),
            ),
          ],
        ),
        Text(
          S.of(context).presetHelp,
          style: AppText.outfit(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _presets.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _presets[i].label,
                    style: const TextStyle(color: AppColors.ink),
                    decoration: _dec(S.of(context).presetName),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _presets[i].value,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontFamily: 'Consolas',
                    ),
                    decoration: _dec(S.of(context).presetSent),
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      setState(() => _presets.removeAt(i).dispose()),
                  icon: const Icon(
                    Icons.close,
                    size: 16,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _iconChip({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: child,
      ),
    );
  }
}

class _ChoiceDraft {
  _ChoiceDraft({String label = '', String value = ''})
    : label = TextEditingController(text: label),
      value = TextEditingController(text: value);

  final TextEditingController label;
  final TextEditingController value;

  void dispose() {
    label.dispose();
    value.dispose();
  }

  ArgChoice toChoice() => ArgChoice(label: label.text, value: value.text);
}

class _SlotDraft {
  _SlotDraft({
    required this.id,
    required this.label,
    required this.allowCustom,
    required this.defaultIndex,
    required this.choices,
  });

  factory _SlotDraft.empty() {
    return _SlotDraft(
      id: const Uuid().v4(),
      label: TextEditingController(),
      allowCustom: false,
      defaultIndex: 0,
      choices: [_ChoiceDraft()],
    );
  }

  factory _SlotDraft.fromSlot(ArgSlot slot) {
    return _SlotDraft(
      id: slot.id,
      label: TextEditingController(text: slot.label),
      allowCustom: slot.allowCustom,
      defaultIndex: slot.defaultIndex,
      choices: [
        for (final choice in slot.choices)
          _ChoiceDraft(label: choice.label, value: choice.value),
      ],
    );
  }

  final String id;
  final TextEditingController label;
  bool allowCustom;
  int defaultIndex;
  final List<_ChoiceDraft> choices;

  void dispose() {
    label.dispose();
    for (final choice in choices) {
      choice.dispose();
    }
  }

  ArgSlot toSlot() {
    return ArgSlot(
      id: id,
      label: label.text,
      allowCustom: allowCustom,
      defaultIndex: defaultIndex,
      choices: [for (final choice in choices) choice.toChoice()],
    );
  }
}

class _PresetDraft {
  _PresetDraft({String label = '', String value = ''})
    : label = TextEditingController(text: label),
      value = TextEditingController(text: value);

  factory _PresetDraft.fromPreset(StdinPreset preset) {
    return _PresetDraft(label: preset.label, value: preset.value);
  }

  final TextEditingController label;
  final TextEditingController value;

  void dispose() {
    label.dispose();
    value.dispose();
  }

  StdinPreset toPreset() => StdinPreset(label: label.text, value: value.text);
}
