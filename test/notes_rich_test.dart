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
