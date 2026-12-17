import 'package:flutter_test/flutter_test.dart';
import 'package:routine/services/notes_rules.dart';

void main() {
  test('fileStem retire les caractères interdits Windows', () {
    expect(NotesRules.fileStem('Réunion <équipe>'), 'Réunion équipe');
    expect(NotesRules.fileNameFor('  '), 'note.md');
  });

  test('uniqueFileName incrémente en cas de collision', () {
    expect(NotesRules.uniqueFileName('note.md', ['note.md']), 'note-2.md');
    expect(
      NotesRules.uniqueFileName('Note.md', ['note.md', 'note-2.md']),
      'Note-3.md',
    );
  });

  test('titleFromContent lit le premier titre', () {
    expect(
      NotesRules.titleFromContent('# Hello\n\ncorps', fallback: 'fichier.md'),
      'Hello',
    );
    expect(
      NotesRules.titleFromContent('sans titre', fallback: 'fichier.md'),
      'fichier',
    );
  });

  test('toggleWrap entoure et retire le gras', () {
    final wrapped = NotesRules.toggleWrap(
      const NoteEdit(text: 'abc', start: 0, end: 3),
      '**',
      '**',
    );
    expect(wrapped.text, '**abc**');
    final unwrapped = NotesRules.toggleWrap(wrapped, '**', '**');
    expect(unwrapped.text, 'abc');
  });

  test('applyHeading pose et retire un titre', () {
    final headed = NotesRules.applyHeading(
      const NoteEdit(text: 'abc', start: 0, end: 3),
      1,
    );
    expect(headed.text, '# abc');
    final cleared = NotesRules.applyHeading(headed, 1);
    expect(cleared.text, 'abc');
  });

  test('toggleBulletList bascule une liste', () {
    final listed = NotesRules.toggleBulletList(
      const NoteEdit(text: 'une\ndeux', start: 0, end: 7),
    );
    expect(listed.text, '- une\n- deux');
    final cleared = NotesRules.toggleBulletList(listed);
    expect(cleared.text, 'une\ndeux');
  });

  test('journalFileName et date forment un aller-retour', () {
    final day = DateTime(2026, 11, 21);
    expect(NotesRules.journalFileName(day), 'journal-2026-11-21.md');
    expect(
      NotesRules.journalDateOf('journal-2026-11-21.md'),
      DateTime(2026, 11, 21),
    );
    expect(NotesRules.isJournalFile('reunion.md'), isFalse);
    expect(NotesRules.journalTitle(day), contains('samedi'));
    expect(
      NotesRules.journalHasBody('# Journal · samedi 21 novembre 2026\n\n'),
      isFalse,
    );
    expect(NotesRules.journalHasBody('# Journal\n\nBonjour'), isTrue);
  });

  test('le titre de la note n’est pas recopié dans le corps', () {
    expect(NotesRules.seedContent('Réunion'), isEmpty);
    expect(
      NotesRules.withoutTitleHeading('# Réunion\n\ncorps', 'Réunion'),
      'corps',
    );
    expect(
      NotesRules.bodyWithoutNoteTitle(
        '# Journal · samedi 21 novembre 2026\n\nBonjour',
        fileName: 'journal-2026-11-21.md',
      ),
      'Bonjour',
    );
    expect(
      NotesRules.bodyWithoutNoteTitle(
        '# Intro\n\ncorps',
        fileName: 'reunion.md',
      ),
      '# Intro\n\ncorps',
    );
  });
}
