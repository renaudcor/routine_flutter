import 'package:flutter/material.dart';

import '../models/launcher_button.dart';
import '../services/button_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'double_outline.dart';

class EditorDialog extends StatefulWidget {
  const EditorDialog({super.key, required this.existing});

  final LauncherButton? existing;

  @override
  State<EditorDialog> createState() => _EditorDialogState();
}

class _EditorDialogState extends State<EditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _command;
  late final TextEditingController _args;
  late final TextEditingController _cwd;
  late String _mode;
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
    _title = TextEditingController(text: b?.title ?? '');
    _description = TextEditingController(text: b?.description ?? '');
    _command = TextEditingController(text: b?.command ?? '');
    _args = TextEditingController(text: b?.args ?? '');
    _cwd = TextEditingController(text: b?.cwd ?? '');
    _mode = b?.mode ?? 'auto';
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

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
            padding: const EdgeInsets.only(right: 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(height: 14),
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
                    'Commande ou chemin',
                    DoubleOutlineFocus(
                      child: TextFormField(
                        controller: _command,
                        style: const TextStyle(color: AppColors.ink),
                        decoration:
                            _dec(r'C:\scripts\job.ps1  ou  notepad.exe  ou  dir'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
                      ),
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
                                id: widget.existing?.id ?? '',
                                title: _title.text,
                                description: _description.text,
                                command: _command.text,
                                args: _args.text,
                                cwd: _cwd.text,
                                mode: _mode,
                                color: AppColors.toHex(_color),
                                confirm: _confirm,
                                askArgs: _askArgs,
                              ),
                              existingId: widget.existing?.id,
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
      ),
    );
  }
}
