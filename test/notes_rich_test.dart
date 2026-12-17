import 'package:flutter_test/flutter_test.dart';
import 'package:routine/services/note_table.dart';
import 'package:routine/services/notes_rich.dart';

void main() {
  test(
    'le gras markdown devient un attribut visuel, sans balises dans le texte',
    () {
      final doc = documentFromMarkdown('Hello **monde**');
      expect(doc.toPlainText(), contains('Hello monde'));
      expect(doc.toPlainText(), isNot(contains('**')));
      final markdown = markdownFromDocument(doc);
      expect(markdown, contains('**monde**'));
    },
  );

  test('un titre markdown est lu comme titre', () {
    final doc = documentFromMarkdown('# Agenda\n\ncorps');
    expect(doc.toPlainText(), contains('Agenda'));
    expect(markdownFromDocument(doc), contains('# Agenda'));
  });

  test('la taille est conservée via une balise HTML discrète', () {
    const source = 'Texte <span style="font-size:24px">grand</span>';
    final doc = documentFromMarkdown(source);
    expect(doc.toPlainText(), contains('grand'));
    expect(markdownFromDocument(doc), contains('font-size:24px'));
  });

  test('les cases markdown redeviennent des cases', () {
    final doc = documentFromMarkdown('- [ ] à faire\n- [x] fait');
    final markdown = markdownFromDocument(doc);
    expect(markdown, contains('- [ ] à faire'));
    expect(markdown, contains('- [x] fait'));
  });

  test('deltaJsonToMarkdown reconstitue les cases à cocher', () {
    final markdown = deltaJsonToMarkdown([
      {'insert': 'à faire'},
      {
        'insert': '\n',
        'attributes': {'list': 'unchecked'},
      },
      {'insert': 'fait'},
      {
        'insert': '\n',
        'attributes': {'list': 'checked'},
      },
    ]);
    expect(markdown, contains('- [ ] à faire'));
    expect(markdown, contains('- [x] fait'));
  });

  test('plusieurs lignes vides restent plusieurs lignes vides', () {
    final markdown = deltaJsonToMarkdown([
      {'insert': 'haut\n\n\nbas\n'},
    ]);
    expect(markdown, contains('&nbsp;'));
    final plain = documentFromMarkdown(markdown).toPlainText();
    expect(
      RegExp(r'haut\n\n+bas').firstMatch(plain)!.group(0)!.split('\n').length -
          1,
      3,
    );
    final again = markdownFromDocument(documentFromMarkdown(markdown));
    expect(
      RegExp(r'haut\n\n+bas')
              .firstMatch(documentFromMarkdown(again).toPlainText())!
              .group(0)!
              .split('\n')
              .length -
          1,
      3,
    );
  });

  test('un retour à la ligne reste un retour à la ligne', () {
    final markdown = deltaJsonToMarkdown([
      {'insert': 'bonjour\nmonde\n'},
    ]);
    expect(markdown, 'bonjour\n\nmonde\n');
    List<String> linesOf(String markdown) {
      return documentFromMarkdown(markdown)
          .toPlainText()
          .split('\n')
          .where((line) => line.isNotEmpty)
          .toList();
    }

    expect(linesOf(markdown), ['bonjour', 'monde']);
    expect(linesOf('bonjour\nmonde'), ['bonjour', 'monde']);
  });

  test('deltaJsonToMarkdown reconstitue gras et liste', () {
    final markdown = deltaJsonToMarkdown([
      {
        'insert': 'un',
        'attributes': {'bold': true},
      },
      {
        'insert': '\n',
        'attributes': {'list': 'bullet'},
      },
      {'insert': 'deux'},
      {'insert': '\n'},
    ]);
    expect(markdown, contains('- **un**'));
    expect(markdown, contains('deux'));
  });

  test('Tab aligne sur un cran de 4 espaces insécables', () {
    expect(noteTabSnippet(''), noteTabChar * 4);
    expect(noteTabSnippet('ab'), noteTabChar * 2);
    expect(noteTabSnippet('abcd'), noteTabChar * 4);
  });

  test('un tableau markdown est relu et réécrit', () {
    const source = '| A | B |\n| --- | --- |\n| 1 | 2 |\n';
    final doc = documentFromMarkdown(source);
    final json = doc.toDelta().toJson();
    expect(
      json.any(
        (op) =>
            op is Map &&
            op['insert'] is Map &&
            (op['insert'] as Map).containsKey('table'),
      ),
      isTrue,
    );
    final markdown = markdownFromDocument(doc);
    expect(markdown, contains('| A | B |'));
    expect(markdown, contains('| 1 | 2 |'));
  });

  test('repère un embed tableau dans le document', () {
    final doc = documentFromMarkdown('| A | B |\n| --- | --- |\n| 1 | 2 |\n');
    final json = doc.toDelta().toJson();
    var offset = 0;
    var tableOffset = -1;
    for (final op in json) {
      if (op is! Map) continue;
      final insert = op['insert'];
      if (insert is Map && insert.containsKey('table')) {
        tableOffset = offset;
        break;
      }
      offset += insert is String ? insert.length : 1;
    }
    expect(tableOffset, greaterThanOrEqualTo(0));
    expect(noteTableLeafAt(doc, tableOffset), isNotNull);
    expect(noteTableLeafAt(doc, tableOffset - 1), isNull);
  });

  test('deltaJsonToMarkdown sérialise un embed tableau', () {
    final markdown = deltaJsonToMarkdown([
      {
        'insert': {
          'table': {
            'headers': {'0': 'Nom', '1': 'Ville'},
            'rows': {
              '0': ['Ada', 'Paris'],
            },
          },
        },
      },
      {'insert': '\n'},
    ]);
    expect(markdown, contains('| Nom | Ville |'));
    expect(markdown, contains('| Ada | Paris |'));
  });
}
