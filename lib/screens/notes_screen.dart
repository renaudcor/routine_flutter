import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/calendar_task.dart';
import '../models/note_binder.dart';
import '../models/note_entry.dart';
import '../services/app_settings_store.dart';
import '../services/notes_navigator.dart';
import '../services/notes_rules.dart';
import '../services/notes_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/binder_tabs.dart';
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
  NoteBinder _binder = const NoteBinder();
  String? _tabId;
  final _notesStackKey = GlobalKey();
  final _journalKey = GlobalKey();
  var _journalTop = 0.0;
  var _journalHeight = 0.0;

  NotesStore get _store => NotesStore.fromSettings(widget.settings.current);
  DateTime get _today => dateOnly(DateTime.now());
  List<NoteEntry> get _regularNotes => [
    for (final note in _notes)
      if (!NotesRules.isJournalFile(note.fileName)) note,
  ];

  List<NoteEntry> get _visibleNotes {
    final tabId = _binder.tabById(_tabId)?.id;
    if (tabId == null) return _regularNotes;
    return [
      for (final note in _regularNotes)
        if (_binder.tabIdOf(note.fileName) == tabId) note,
    ];
  }

  static const _tabRailWidth = 46.0;
  static const _tabTuck = 12.0;
  static const _notesCardWidth = 268.0;

  double get _tabPeek => _tabRailWidth - _tabTuck;

  double get _notesColumnWidth => _notesCardWidth + _tabPeek;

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
      final binder = await store.readBinder();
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
        _binder = binder;
        if (binder.tabById(_tabId) == null) _tabId = null;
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
    final t = S.of(context);
    final title = await _askText(
      title: t.newNote,
      label: t.titleLabel,
      confirm: t.create,
    );
    if (title == null || title.trim().isEmpty) return;
    await _flush();
    try {
      final created = await _store.create(title.trim());
      final tabId = _binder.tabById(_tabId)?.id;
      if (tabId != null) {
        final binder = _binder.assign(created.fileName, tabId);
        await _store.writeBinder(binder);
        _binder = binder;
      }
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
    final t = S.of(context);
    final title = await _askText(
      title: t.rename,
      label: t.titleLabel,
      value: note.title,
      confirm: t.save,
    );
    if (title == null || title.trim().isEmpty) return;
    if (note.fileName == _selected?.fileName) await _flush();
    try {
      final renamed = await _store.rename(note, title.trim());
      if (renamed.fileName != note.fileName) {
        final binder = _binder.moveFile(note.fileName, renamed.fileName);
        await _store.writeBinder(binder);
        _binder = binder;
      }
      await _reload(keepFileName: renamed.fileName);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _delete(NoteEntry note) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        final t = S.of(context);
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(
            t.deleteNoteTitle,
            style: AppText.outfit(color: AppColors.ink),
          ),
          content: Text(
            t.deleteNoteBody(note.fileName),
            style: AppText.outfit(color: AppColors.muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              child: Text(t.delete),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    try {
      if (note.fileName == _selected?.fileName) {
        _dirty = false;
        _saveTimer?.cancel();
      }
      await _store.delete(note);
      final binder = _binder.forgetFile(note.fileName);
      await _store.writeBinder(binder);
      _binder = binder;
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

  Future<void> _persistBinder(NoteBinder next) async {
    setState(() => _binder = next);
    try {
      await _store.writeBinder(next);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _createTab() async {
    final draft = await showBinderTabDialog(context);
    if (draft == null || !mounted) return;
    final id = 'onglet-${DateTime.now().microsecondsSinceEpoch}';
    final next = _binder.addTab(id: id, name: draft.name, color: draft.color);
    await _persistBinder(next);
    if (!mounted) return;
    setState(() => _tabId = id);
  }

  Future<void> _editTab(NoteTab tab) async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) {
        final t = S.of(context);
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(
            tab.name,
            style: AppText.outfit(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  t.edit,
                  style: AppText.outfit(color: AppColors.ink),
                ),
                onTap: () => Navigator.pop(context, 'edit'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  t.deleteTab,
                  style: AppText.outfit(color: AppColors.danger),
                ),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || action == null) return;
    if (action == 'edit') {
      final draft = await showBinderTabDialog(
        context,
        title: S.of(context).editTab,
        name: tab.name,
        color: tab.color,
        confirm: S.of(context).save,
      );
      if (draft == null) return;
      await _persistBinder(
        _binder.updateTab(tab.copyWith(name: draft.name, color: draft.color)),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        final t = S.of(context);
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(
            t.deleteTabQuestion,
            style: AppText.outfit(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            t.deleteTabBody(tab.name),
            style: AppText.outfit(color: AppColors.muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              child: Text(t.delete),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    if (_tabId == tab.id) _tabId = null;
    await _persistBinder(_binder.removeTab(tab.id));
  }

  Future<void> _assign(NoteEntry note) async {
    final picked = await showAssignTabDialog(
      context,
      binder: _binder,
      currentId: _binder.tabIdOf(note.fileName),
    );
    if (picked == null) return;
    await _persistBinder(
      _binder.assign(note.fileName, picked.isEmpty ? null : picked),
    );
  }

  void _syncJournalBand() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final journal =
          _journalKey.currentContext?.findRenderObject() as RenderBox?;
      final stack =
          _notesStackKey.currentContext?.findRenderObject() as RenderBox?;
      if (journal == null ||
          stack == null ||
          !journal.hasSize ||
          !stack.hasSize) {
        return;
      }
      final top = journal.localToGlobal(Offset.zero, ancestor: stack).dy;
      final height = journal.size.height;
      if ((_journalTop - top).abs() < 0.5 &&
          (_journalHeight - height).abs() < 0.5) {
        return;
      }
      setState(() {
        _journalTop = top;
        _journalHeight = height;
      });
    });
  }

  Widget _journalTile() {
    final t = S.of(context);
    final selected = NotesRules.isJournalFile(_selected?.fileName ?? '');
    final isToday = _journalDay == _today;
    return Material(
      key: _journalKey,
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
          isToday ? t.journalToday : t.journal,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.outfit(
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        subtitle: Text(
          t.dateLine(_journalDay),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.outfit(fontSize: 12, color: AppColors.muted),
        ),
        onTap: () => _openJournal(_journalDay),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: t.prevDay,
              visualDensity: VisualDensity.compact,
              onPressed: () => _shiftJournal(-1),
              icon: const Icon(Icons.chevron_left, color: AppColors.ink),
            ),
            IconButton(
              tooltip: t.pickDate,
              visualDensity: VisualDensity.compact,
              onPressed: _pickJournalDate,
              icon: const Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: AppColors.ink,
              ),
            ),
            IconButton(
              tooltip: t.nextDay,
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
    final t = S.of(context);
    _syncJournalBand();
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
                          t.notebookKicker,
                          style: AppText.outfit(
                            fontSize: 11,
                            letterSpacing: 1.8,
                            color: AppColors.muted,
                          ),
                        ),
                        Text(
                          t.notes,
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
                    label: Text(t.newNote),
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
                _folder.isEmpty ? t.folderInOptions : _folder,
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
                      width: _notesColumnWidth,
                      child: Stack(
                        key: _notesStackKey,
                        children: [
                          if (_journalHeight > 0)
                            Positioned(
                              left: 0,
                              top: _journalTop + _journalHeight,
                              bottom: 0,
                              width: _tabRailWidth,
                              child: BinderRail(
                                binder: _binder,
                                selectedId: _binder.tabById(_tabId)?.id,
                                onSelect: (id) => setState(() => _tabId = id),
                                onCreate: _createTab,
                                onEdit: _editTab,
                              ),
                            ),
                          Positioned(
                            left: _tabPeek,
                            top: 0,
                            right: 0,
                            bottom: 0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: AppColors.line),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _journalTile(),
                                  const Divider(
                                    height: 1,
                                    color: AppColors.line,
                                  ),
                                  Expanded(
                                    child: ListView.separated(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      itemCount: _visibleNotes.isEmpty
                                          ? 1
                                          : _visibleNotes.length,
                                      separatorBuilder: (_, _) => const Divider(
                                        height: 1,
                                        color: AppColors.line,
                                      ),
                                      itemBuilder: (context, index) {
                                        if (_visibleNotes.isEmpty) {
                                          return Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Text(
                                              _tabId == null
                                                  ? t.noNotesYet
                                                  : t.noNotesInTab,
                                              style: AppText.outfit(
                                                color: AppColors.muted,
                                              ),
                                            ),
                                          );
                                        }
                                        final note = _visibleNotes[index];
                                        final selected =
                                            note.fileName ==
                                            _selected?.fileName;
                                        final tab = _binder.tabById(
                                          _binder.tabIdOf(note.fileName),
                                        );
                                        return Material(
                                          color: Colors.transparent,
                                          child: ListTile(
                                            selected: selected,
                                            selectedTileColor: AppColors.accent
                                                .withValues(alpha: 0.14),
                                            leading: tab == null
                                                ? null
                                                : Container(
                                                    width: 8,
                                                    height: 28,
                                                    decoration: BoxDecoration(
                                                      color: AppColors.parseHex(
                                                        tab.color,
                                                        fallback: binderCover,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                    ),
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
                                                if (value == 'assign') {
                                                  _assign(note);
                                                }
                                                if (value == 'rename') {
                                                  _rename(note);
                                                }
                                                if (value == 'delete') {
                                                  _delete(note);
                                                }
                                              },
                                              itemBuilder: (context) {
                                                final menu = S.of(context);
                                                return [
                                                  PopupMenuItem(
                                                    value: 'assign',
                                                    child: Text(menu.classify),
                                                  ),
                                                  PopupMenuItem(
                                                    value: 'rename',
                                                    child: Text(menu.rename),
                                                  ),
                                                  PopupMenuItem(
                                                    value: 'delete',
                                                    child: Text(
                                                      menu.delete,
                                                      style: const TextStyle(
                                                        color: AppColors.danger,
                                                      ),
                                                    ),
                                                  ),
                                                ];
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
                                  t.chooseNote,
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
                                                ? t.saving
                                                : _dirty
                                                ? t.modified
                                                : t.saved,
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
          child: Text(S.of(context).cancel),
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
