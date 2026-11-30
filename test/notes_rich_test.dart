import 'package:flutter_test/flutter_test.dart';
import 'package:routine/services/notes_rich.dart';

void main() {
  test('le gras markdown devient un attribut visuel, sans balises dans le texte', () {
    final doc = documentFromMarkdown('Hello **monde**');
    expect(doc.toPlainText(), contains('Hello monde'));
    expect(doc.toPlainText(), isNot(contains('**')));
    final markdown = markdownFromDocument(doc);
    expect(markdown, contains('**monde**'));
  });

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
      {'insert': '\n', 'attributes': {'list': 'unchecked'}},
      {'insert': 'fait'},
      {'insert': '\n', 'attributes': {'list': 'checked'}},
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
    expect(RegExp(r'haut\n\n+bas').firstMatch(plain)!.group(0)!.split('\n').length - 1, 3);
    final again = markdownFromDocument(documentFromMarkdown(markdown));
    expect(
      RegExp(r'haut\n\n+bas').firstMatch(documentFromMarkdown(again).toPlainText())!.group(0)!.split('\n').length - 1,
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
      {'insert': 'un', 'attributes': {'bold': true}},
      {'insert': '\n', 'attributes': {'list': 'bullet'}},
      {'insert': 'deux'},
      {'insert': '\n'},
    ]);
    expect(markdown, contains('- **un**'));
    expect(markdown, contains('deux'));
  });
}
