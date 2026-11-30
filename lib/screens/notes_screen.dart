import 'dart:async';

import 'package:flutter/material.dart';

import '../models/calendar_task.dart';
import '../models/note_entry.dart';
import '../services/app_settings_store.dart';
import '../services/notes_navigator.dart';
import '../services/notes_rules.dart';
import '../services/notes_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/journal_date_picker.dart';
import '../widgets/note_editor.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({
    super.key,
    required this.settings,
    required this.notesNav,
  });

  final AppSettingsStore settings;
  final NotesNavigator notesNav;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<NoteEntry> _notes = [];
  NoteEntry? _selected;
  String _draft = '';
  String? _error;
  var _dirty = false;
  var _saving = false;
  Timer? _saveTimer;
  String _folder = '';
  late DateTime _journalDay;
  int _navRequest = -1;

  NotesStore get _store => NotesStore.fromSettings(widget.settings.current);
  DateTime get _today => dateOnly(DateTime.now());
  List<NoteEntry> get _regularNotes => [
    for (final note in _notes)
      if (!NotesRules.isJournalFile(note.fileName)) note,
  ];

  @override
  void initState() {
    super.initState();
    _journalDay = dateOnly(widget.notesNav.journalDate);
    _navRequest = widget.notesNav.requestId;
    widget.settings.addListener(_onSettings);
    widget.notesNav.addListener(_onNotesNav);
    _reload();
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onSettings);
    widget.notesNav.removeListener(_onNotesNav);
    _saveTimer?.cancel();
    final selected = _selected;
    if (selected != null && _dirty) {
      _store.write(selected, _draft);
    }
    super.dispose();
  }

  void _onNotesNav() {
    if (widget.notesNav.requestId == _navRequest) return;
    _navRequest = widget.notesNav.requestId;
    final next = dateOnly(widget.notesNav.journalDate);
    if (next != _journalDay ||
        NotesRules.journalFileName(next) != _selected?.fileName) {
      _openJournal(next);
    }
  }

  void _onSettings() {
    final next = NotesStore.resolveFolder(widget.settings.current);
    if (next == _folder) return;
    _saveTimer?.cancel();
    _dirty = false;
    _selected = null;
    _reload();
  }

  Future<void> _reload({String? keepFileName}) async {
    try {
      final store = _store;
      final folder = NotesStore.resolveFolder(widget.settings.current);
      final notes = await store.list();
      final journal = await store.ensureJournal(_journalDay);
      final filled = await store.journalDateKeys();
      if (!mounted) return;
      widget.notesNav.setFilledJournalDays(filled);
      final keep = keepFileName ?? _selected?.fileName;
      NoteEntry? selected;
      if (keep != null) {
        if (keep.toLowerCase() == journal.fileName.toLowerCase()) {
          selected = journal;
        } else {
          for (final note in notes) {
            if (note.fileName == keep &&
                !NotesRules.isJournalFile(note.fileName)) {
              selected = note;
              break;
            }
          }
        }
      }
      selected ??= journal;
      var draft = _draft;
      if (selected.fileName != _selected?.fileName) {
        draft = await store.read(selected);
      }
      if (!mounted) return;
      setState(() {
        _folder = folder;
        _notes = notes;
        _selected = selected;
        _draft = draft;
        _dirty = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    }
  }

  void _queueSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 700), _flush);
  }

  Future<void> _flush() async {
    final selected = _selected;
    if (selected == null || !_dirty) return;
    setState(() => _saving = true);
    try {
      final updated = await _store.write(selected, _draft);
      if (!mounted) return;
      setState(() {
        _selected = updated;
        _notes = [
          updated,
          for (final note in _notes)
            if (note.fileName != updated.fileName) note,
        ];
        _dirty = false;
        _saving = false;
      });
      if (NotesRules.isJournalFile(updated.fileName)) {
        final keys = await _store.journalDateKeys();
        if (!mounted) return;
        widget.notesNav.setFilledJournalDays(keys);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _openJournal(DateTime date) async {
    var day = dateOnly(date);
    final today = _today;
    if (day.isAfter(today)) day = today;
    await _flush();
    _journalDay = day;
    widget.notesNav.journalDate = day;
    await _reload(keepFileName: NotesRules.journalFileName(day));
  }

  Future<void> _shiftJournal(int days) async {
    await _openJournal(_journalDay.add(Duration(days: days)));
  }

  Future<void> _pickJournalDate() async {
    await _flush();
    try {
      final keys = await _store.journalDateKeys();
      if (!mounted) return;
      widget.notesNav.setFilledJournalDays(keys);
    } catch (_) {}
    if (!mounted) return;
    final picked = await showJournalDatePicker(
      context: context,
      initialDate: _journalDay,
      firstDate: DateTime(_today.year - 20),
      lastDate: _today,
      filledDays: widget.notesNav.filledJournalDays,
    );
    if (picked == null) return;
    await _openJournal(picked);
  }

  Future<void> _select(NoteEntry note) async {
    if (note.fileName == _selected?.fileName) return;
    await _flush();
    try {
      final content = await _store.read(note);
      if (!mounted) return;
      setState(() {
        _selected = note;
        _draft = content;
        _dirty = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _create() async {
    final title = await _askText(
      title: 'Nouvelle note',
      label: 'Titre',
      confirm: 'Créer',
    );
    if (title == null || title.trim().isEmpty) return;
    await _flush();
    try {
      final created = await _store.create(title.trim());
      final content = await _store.read(created);
      if (!mounted) return;
      setState(() {
        _notes = [created, ..._notes];
        _selected = created;
        _draft = content;
        _dirty = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _rename(NoteEntry note) async {
    final title = await _askText(
      title: 'Renommer',
      label: 'Titre',
      value: note.title,
      confirm: 'Enregistrer',
    );
    if (title == null || title.trim().isEmpty) return;
    if (note.fileName == _selected?.fileName) await _flush();
    try {
      final renamed = await _store.rename(note, title.trim());
      await _reload(keepFileName: renamed.fileName);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _delete(NoteEntry note) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(
          'Supprimer la note ?',
          style: AppText.outfit(color: AppColors.ink),
        ),
        content: Text(
          'Le fichier ${note.fileName} sera retiré du disque.',
          style: AppText.outfit(color: AppColors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      if (note.fileName == _selected?.fileName) {
        _dirty = false;
        _saveTimer?.cancel();
      }
      await _store.delete(note);
      await _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<String?> _askText({
    required String title,
    required String label,
    required String confirm,
    String value = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (context) => _NoteTitleDialog(
        title: title,
        label: label,
        confirm: confirm,
        value: value,
      ),
    );
  }

  Widget _journalTile() {
    final selected = NotesRules.isJournalFile(_selected?.fileName ?? '');
    final isToday = _journalDay == _today;
    return Material(
      color: Colors.transparent,
      child: ListTile(
        dense: true,
        selected: selected,
        selectedTileColor: AppColors.accent.withValues(alpha: 0.14),
        contentPadding: const EdgeInsets.only(left: 8, right: 0),
        leading: Icon(
          Icons.auto_stories_outlined,
          color: selected ? AppColors.accent : AppColors.muted,
        ),
        title: Text(
          isToday ? 'Journal du jour' : 'Journal',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.outfit(
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        subtitle: Text(
          NotesRules.journalTitle(_journalDay).replaceFirst('Journal · ', ''),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.outfit(fontSize: 12, color: AppColors.muted),
        ),
        onTap: () => _openJournal(_journalDay),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Jour précédent',
              visualDensity: VisualDensity.compact,
              onPressed: () => _shiftJournal(-1),
              icon: const Icon(Icons.chevron_left, color: AppColors.ink),
            ),
            IconButton(
              tooltip: 'Choisir une date',
              visualDensity: VisualDensity.compact,
              onPressed: _pickJournalDate,
              icon: const Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: AppColors.ink,
              ),
            ),
            IconButton(
              tooltip: 'Jour suivant',
              visualDensity: VisualDensity.compact,
              onPressed: isToday ? null : () => _shiftJournal(1),
              icon: Icon(
                Icons.chevron_right,
                color: isToday
                    ? AppColors.muted.withValues(alpha: 0.4)
                    : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CARNET',
                          style: AppText.outfit(
                            fontSize: 11,
                            letterSpacing: 1.8,
                            color: AppColors.muted,
                          ),
                        ),
                        Text(
                          'Notes',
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
                  FilledButton.icon(
                    onPressed: _create,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Nouvelle note'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.accentInk,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _folder.isEmpty ? 'Dossier défini dans Options' : _folder,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.mono(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    style: AppText.outfit(color: AppColors.danger),
                  ),
                ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 280,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.card.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: 1 + _regularNotes.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, color: AppColors.line),
                          itemBuilder: (context, index) {
                            if (index == 0) return _journalTile();
                            final note = _regularNotes[index - 1];
                            final selected =
                                note.fileName == _selected?.fileName;
                            return Material(
                              color: Colors.transparent,
                              child: ListTile(
                                selected: selected,
                                selectedTileColor: AppColors.accent.withValues(
                                  alpha: 0.14,
                                ),
                                title: Text(
                                  note.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.outfit(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                                subtitle: Text(
                                  note.fileName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.mono(
                                    fontSize: 11,
                                    color: AppColors.muted,
                                  ),
                                ),
                                onTap: () => _select(note),
                                trailing: PopupMenuButton<String>(
                                  color: AppColors.card,
                                  onSelected: (value) {
                                    if (value == 'rename') _rename(note);
                                    if (value == 'delete') _delete(note);
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'rename',
                                      child: Text('Renommer'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        'Supprimer',
                                        style: TextStyle(
                                          color: AppColors.danger,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.bg2,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: _selected == null
                            ? Center(
                                child: Text(
                                  'Choisissez une note pour l’éditer',
                                  style: AppText.outfit(color: AppColors.muted),
                                ),
                              )
                            : SizedBox.expand(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        12,
                                        16,
                                        0,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              NotesRules.isJournalFile(
                                                    _selected!.fileName,
                                                  )
                                                  ? NotesRules.journalTitle(
                                                      _journalDay,
                                                    )
                                                  : _selected!.title,
                                              style: AppText.display(
                                                fontSize: 22,
                                                color: AppColors.ink,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            _saving
                                                ? 'Enregistrement…'
                                                : _dirty
                                                ? 'Modification'
                                                : 'Enregistré',
                                            style: AppText.outfit(
                                              fontSize: 12,
                                              color: AppColors.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              bottom: Radius.circular(22),
                                            ),
                                        child: NoteEditor(
                                          key: ValueKey(_selected!.fileName),
                                          content: _draft,
                                          onChanged: (value) {
                                            setState(() {
                                              _draft = value;
                                              _dirty = true;
                                            });
                                            _queueSave();
                                          },
                                          onSave: _flush,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        0,
                                        16,
                                        10,
                                      ),
                                      child: Text(
                                        _selected!.path,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.mono(
                                          fontSize: 11,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteTitleDialog extends StatefulWidget {
  const _NoteTitleDialog({
    required this.title,
    required this.label,
    required this.confirm,
    required this.value,
  });

  final String title;
  final String label;
  final String confirm;
  final String value;

  @override
  State<_NoteTitleDialog> createState() => _NoteTitleDialogState();
}

class _NoteTitleDialogState extends State<_NoteTitleDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(
        widget.title,
        style: AppText.outfit(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        style: AppText.outfit(color: AppColors.ink),
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: AppText.outfit(color: AppColors.muted),
          filled: true,
          fillColor: AppColors.bg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.line),
          ),
        ),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.accentInk,
          ),
          child: Text(widget.confirm),
        ),
      ],
    );
  }
}
