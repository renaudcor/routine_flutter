import '../l10n/app_strings.dart';
import '../models/app_settings.dart';
import '../models/calendar_task.dart';
import '../models/note_binder.dart';
import '../models/note_entry.dart';
import 'notes_rules.dart';

class _MemNote {
  _MemNote({
    required this.fileName,
    required this.content,
    required this.modified,
  });

  String fileName;
  String content;
  DateTime modified;
}

class NotesStore {
  NotesStore(this.folder);

  final String folder;
  static final Map<String, Map<String, _MemNote>> _byFolder = {};
  static final Map<String, NoteBinder> _binders = {};

  static String defaultFolder() => 'notes';

  static String resolveFolder(AppSettings settings) {
    final custom = settings.notesFolder.trim();
    return custom.isEmpty ? defaultFolder() : custom;
  }

  static NotesStore fromSettings(AppSettings settings) {
    return NotesStore(resolveFolder(settings));
  }

  Map<String, _MemNote> get _notes => _byFolder.putIfAbsent(folder, () => {});

  Future<void> ensureFolder() async {}

  Future<List<NoteEntry>> list() async {
    final notes = _notes.values.map(_toEntry).toList()
      ..sort((a, b) => b.modified.compareTo(a.modified));
    return notes;
  }

  Future<NoteEntry> ensureJournal(DateTime date) async {
    final day = DateTime(date.year, date.month, date.day);
    final fileName = NotesRules.journalFileName(day);
    final existing = _notes[fileName];
    if (existing == null) {
      _notes[fileName] = _MemNote(
        fileName: fileName,
        content: NotesRules.seedContent(),
        modified: DateTime.now(),
      );
    }
    return _toEntry(_notes[fileName]!);
  }

  Future<Set<String>> journalDateKeys() async {
    return {
      for (final note in _notes.values)
        if (NotesRules.isJournalFile(note.fileName) &&
            NotesRules.journalHasBody(note.content, fileName: note.fileName))
          dateKey(NotesRules.journalDateOf(note.fileName)!),
    };
  }

  Future<NoteEntry> create(String title) async {
    final fileName = NotesRules.uniqueFileName(
      NotesRules.fileNameFor(title),
      _notes.keys,
    );
    final note = _MemNote(
      fileName: fileName,
      content: NotesRules.seedContent(),
      modified: DateTime.now(),
    );
    _notes[fileName] = note;
    return NoteEntry(
      fileName: fileName,
      path: '$folder/$fileName',
      title: title.trim().isEmpty
          ? NotesRules.fileStem(fileName)
          : title.trim(),
      modified: note.modified,
    );
  }

  Future<String> read(NoteEntry note) async {
    final found = _notes[note.fileName];
    if (found == null) {
      throw StateError(S.active.noteMissing);
    }
    return NotesRules.bodyWithoutNoteTitle(
      found.content,
      fileName: found.fileName,
      title: note.title,
    );
  }

  Future<NoteEntry> write(NoteEntry note, String content) async {
    final found = _notes[note.fileName];
    if (found == null) {
      throw StateError(S.active.noteMissing);
    }
    found.content = content;
    found.modified = DateTime.now();
    return _toEntry(found);
  }

  Future<NoteEntry> rename(NoteEntry note, String title) async {
    final found = _notes.remove(note.fileName);
    if (found == null) {
      throw StateError(S.active.noteMissing);
    }
    final fileName = NotesRules.uniqueFileName(
      NotesRules.fileNameFor(title),
      _notes.keys,
    );
    found.fileName = fileName;
    found.content = NotesRules.bodyWithoutNoteTitle(
      found.content,
      fileName: fileName,
      title: title.trim(),
    );
    found.content = NotesRules.withoutTitleHeading(found.content, note.title);
    found.modified = DateTime.now();
    _notes[fileName] = found;
    return _toEntry(found);
  }

  Future<void> delete(NoteEntry note) async {
    _notes.remove(note.fileName);
  }

  Future<NoteBinder> readBinder() async {
    return _binders[folder] ?? const NoteBinder();
  }

  Future<void> writeBinder(NoteBinder binder) async {
    _binders[folder] = binder;
  }

  NoteEntry _toEntry(_MemNote note) {
    return NoteEntry(
      fileName: note.fileName,
      path: '$folder/${note.fileName}',
      title: NotesRules.titleFromContent(note.content, fallback: note.fileName),
      modified: note.modified,
    );
  }
}
