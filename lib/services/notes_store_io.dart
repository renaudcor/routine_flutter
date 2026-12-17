import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../l10n/app_strings.dart';
import '../models/app_settings.dart';
import '../models/calendar_task.dart';
import '../models/note_binder.dart';
import '../models/note_entry.dart';
import 'app_data_paths.dart';
import 'notes_rules.dart';

class NotesStore {
  NotesStore(this.directory);

  final Directory directory;

  static String defaultFolder() => AppDataPaths.notesDir().path;

  static String resolveFolder(AppSettings settings) {
    final custom = settings.notesFolder.trim();
    return custom.isEmpty ? defaultFolder() : custom;
  }

  static NotesStore fromSettings(AppSettings settings) {
    return NotesStore(Directory(resolveFolder(settings)));
  }

  Future<void> ensureFolder() async {
    await directory.create(recursive: true);
  }

  Future<List<NoteEntry>> list() async {
    await ensureFolder();
    final notes = <NoteEntry>[];
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File) continue;
      if (p.extension(entity.path).toLowerCase() != NotesRules.extension) {
        continue;
      }
      final stat = await entity.stat();
      String content;
      try {
        content = await entity.readAsString();
      } catch (_) {
        continue;
      }
      final fileName = p.basename(entity.path);
      notes.add(
        NoteEntry(
          fileName: fileName,
          path: entity.path,
          title: NotesRules.titleFromContent(content, fallback: fileName),
          modified: stat.modified,
        ),
      );
    }
    notes.sort((a, b) => b.modified.compareTo(a.modified));
    return notes;
  }

  Future<NoteEntry> ensureJournal(DateTime date) async {
    await ensureFolder();
    final day = DateTime(date.year, date.month, date.day);
    final fileName = NotesRules.journalFileName(day);
    final file = File(p.join(directory.path, fileName));
    if (!await file.exists()) {
      await file.writeAsString(NotesRules.seedContent());
    }
    final stat = await file.stat();
    String content;
    try {
      content = await file.readAsString();
    } catch (_) {
      content = '';
    }
    return NoteEntry(
      fileName: fileName,
      path: file.path,
      title: NotesRules.titleFromContent(content, fallback: fileName),
      modified: stat.modified,
    );
  }

  Future<Set<String>> journalDateKeys() async {
    await ensureFolder();
    final keys = <String>{};
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File) continue;
      final fileName = p.basename(entity.path);
      final day = NotesRules.journalDateOf(fileName);
      if (day == null) continue;
      try {
        final content = await entity.readAsString();
        if (NotesRules.journalHasBody(content, fileName: fileName)) {
          keys.add(dateKey(day));
        }
      } catch (_) {}
    }
    return keys;
  }

  Future<NoteEntry> create(String title) async {
    await ensureFolder();
    final existing = <String>[];
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is File) existing.add(p.basename(entity.path));
    }
    final fileName = NotesRules.uniqueFileName(
      NotesRules.fileNameFor(title),
      existing,
    );
    final file = File(p.join(directory.path, fileName));
    await file.writeAsString(NotesRules.seedContent());
    final stat = await file.stat();
    return NoteEntry(
      fileName: fileName,
      path: file.path,
      title: title.trim().isEmpty ? 'note' : title.trim(),
      modified: stat.modified,
    );
  }

  Future<String> read(NoteEntry note) async {
    final file = File(p.join(directory.path, note.fileName));
    if (!await file.exists()) {
      throw StateError(S.active.noteMissing);
    }
    final content = await file.readAsString();
    return NotesRules.bodyWithoutNoteTitle(
      content,
      fileName: note.fileName,
      title: note.title,
    );
  }

  Future<NoteEntry> write(NoteEntry note, String content) async {
    final file = File(p.join(directory.path, note.fileName));
    await file.parent.create(recursive: true);
    await file.writeAsString(content);
    final stat = await file.stat();
    return NoteEntry(
      fileName: note.fileName,
      path: file.path,
      title: NotesRules.titleFromContent(content, fallback: note.fileName),
      modified: stat.modified,
    );
  }

  Future<NoteEntry> rename(NoteEntry note, String title) async {
    final existing = <String>[];
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is File) existing.add(p.basename(entity.path));
    }
    existing.removeWhere(
      (name) => name.toLowerCase() == note.fileName.toLowerCase(),
    );
    final fileName = NotesRules.uniqueFileName(
      NotesRules.fileNameFor(title),
      existing,
    );
    final from = File(p.join(directory.path, note.fileName));
    final to = File(p.join(directory.path, fileName));
    if (!await from.exists()) {
      throw StateError(S.active.noteMissing);
    }
    if (from.path != to.path) {
      await from.rename(to.path);
    }
    var content = await to.readAsString();
    content = NotesRules.bodyWithoutNoteTitle(
      content,
      fileName: fileName,
      title: title.trim(),
    );
    content = NotesRules.withoutTitleHeading(content, note.title);
    await to.writeAsString(content);
    final stat = await to.stat();
    return NoteEntry(
      fileName: fileName,
      path: to.path,
      title: title.trim().isEmpty
          ? NotesRules.fileStem(fileName)
          : title.trim(),
      modified: stat.modified,
    );
  }

  Future<void> delete(NoteEntry note) async {
    final file = File(p.join(directory.path, note.fileName));
    if (await file.exists()) {
      await file.delete();
    }
  }

  File get _binderFile => File(p.join(directory.path, 'classeur.json'));

  Future<NoteBinder> readBinder() async {
    await ensureFolder();
    final file = _binderFile;
    if (!await file.exists()) return const NoteBinder();
    try {
      return NoteBinder.fromJson(jsonDecode(await file.readAsString()));
    } catch (_) {
      return const NoteBinder();
    }
  }

  Future<void> writeBinder(NoteBinder binder) async {
    await ensureFolder();
    await _binderFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(binder.toJson()),
    );
  }
}
