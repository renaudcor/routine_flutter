import 'package:file_picker/file_picker.dart';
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
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _command.dispose();
    _args.dispose();
    _cwd.dispose();
    super.dispose();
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
        Text(label, style: AppText.outfit(color: AppColors.muted, fontSize: 13)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Future<void> _pickIcon() async {
    final dir = widget.iconsDirectory;
    if (dir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chargement d’icône indisponible en preview web.')),
      );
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le parcours de fichier est disponible dans routine.exe.')),
      );
      return;
    }
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'Choisir un fichier ou une application',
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
    final editing = widget.existing != null;
    final sectionIds = widget.sections.map((s) => s.id).toList();
    final sectionValue = sectionIds.contains(_sectionId) ? _sectionId : sectionIds.first;
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 760),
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
                        editing ? 'Modifier le bouton' : 'Nouveau bouton',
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
                          'Titre',
                          DoubleOutlineFocus(
                            child: TextFormField(
                              controller: _title,
                              maxLength: 80,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec('Sauvegarde').copyWith(counterText: ''),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          'Description',
                          DoubleOutlineFocus(
                            child: TextFormField(
                              controller: _description,
                              maxLength: 160,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec('Optionnel').copyWith(counterText: ''),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          'Section',
                          DoubleOutlineFocus(
                            child: DropdownButtonFormField<String>(
                              initialValue: sectionValue,
                              dropdownColor: AppColors.bg2,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec(''),
                              items: [
                                for (final s in widget.sections)
                                  DropdownMenuItem(value: s.id, child: Text(s.title)),
                              ],
                              onChanged: (v) => _sectionId = v ?? sectionValue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          'Commande ou chemin',
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: DoubleOutlineFocus(
                                  child: TextFormField(
                                    controller: _command,
                                    style: const TextStyle(color: AppColors.ink),
                                    decoration: _dec(
                                      r'C:\scripts\job.ps1  ou  notepad.exe  ou  dir',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Tooltip(
                                message: 'Parcourir un fichier ou une application',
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
                          'Arguments (optionnels)',
                          DoubleOutlineFocus(
                            child: TextFormField(
                              controller: _args,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec('--verbose "un dossier"'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          'Dossier de travail',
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
                          'Type',
                          DoubleOutlineFocus(
                            child: DropdownButtonFormField<String>(
                              initialValue: _mode,
                              dropdownColor: AppColors.bg2,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec(''),
                              items: const [
                                DropdownMenuItem(value: 'auto', child: Text('Automatique')),
                                DropdownMenuItem(value: 'exe', child: Text('Exécutable')),
                                DropdownMenuItem(
                                  value: 'script',
                                  child: Text('Script (.ps1, .bat, .py, .js)'),
                                ),
                                DropdownMenuItem(value: 'shell', child: Text('Commande shell')),
                              ],
                              onChanged: (v) => _mode = v ?? 'auto',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          'Sortie',
                          DoubleOutlineFocus(
                            child: DropdownButtonFormField<String>(
                              initialValue: _output,
                              dropdownColor: AppColors.bg2,
                              style: const TextStyle(color: AppColors.ink),
                              decoration: _dec(''),
                              items: const [
                                DropdownMenuItem(
                                  value: 'app',
                                  child: Text('Journal dans l’application'),
                                ),
                                DropdownMenuItem(
                                  value: 'native',
                                  child: Text('Terminal Windows natif'),
                                ),
                              ],
                              onChanged: (v) => _output = v ?? 'app',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('Icône', style: AppText.outfit(color: AppColors.muted, fontSize: 13)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _iconChip(
                              selected: _iconPreset.isEmpty && _iconPath.isEmpty,
                              onTap: () => setState(() {
                                _iconPreset = '';
                                _iconPath = '';
                              }),
                              child: const Icon(Icons.horizontal_rule, size: 18, color: AppColors.muted),
                            ),
                            for (final e in PresetIcons.names.entries)
                              _iconChip(
                                selected: _iconPreset == e.key && _iconPath.isEmpty,
                                onTap: () => setState(() {
                                  _iconPreset = e.key;
                                  _iconPath = '';
                                }),
                                child: Icon(e.value, size: 18, color: AppColors.ink),
                              ),
                            _iconChip(
                              selected: _iconPath.isNotEmpty,
                              onTap: _pickIcon,
                              child: const Icon(Icons.folder_open, size: 18, color: AppColors.ink),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _field(
                          'Couleur',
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
                        CheckboxListTile(
                          value: _confirm,
                          onChanged: (v) => setState(() => _confirm = v ?? false),
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppColors.accent,
                          title: Text(
                            'Demander confirmation avant lancement',
                            style: AppText.outfit(color: AppColors.ink, fontSize: 14),
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                        CheckboxListTile(
                          value: _askArgs,
                          onChanged: (v) => setState(() => _askArgs = v ?? false),
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppColors.accent,
                          title: Text(
                            'Demander des arguments supplémentaires au lancement',
                            style: AppText.outfit(color: AppColors.ink, fontSize: 14),
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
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
                        child: const Text('Supprimer'),
                      ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        side: const BorderSide(color: AppColors.line),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Annuler'),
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
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('$e')),
                          );
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.accentInk,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Enregistrer'),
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
