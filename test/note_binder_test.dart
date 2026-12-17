import 'package:flutter_test/flutter_test.dart';
import 'package:routine/models/note_binder.dart';

void main() {
  test('un onglet classe une note et survit au json', () {
    final binder = const NoteBinder()
        .addTab(id: 'jaune', name: 'Perso', color: '#F4E04D')
        .assign('courses.md', 'jaune');
    expect(binder.tabIdOf('courses.md'), 'jaune');
    final again = NoteBinder.fromJson(binder.toJson());
    expect(again.tabs.single.name, 'Perso');
    expect(again.tabIdOf('courses.md'), 'jaune');
  });

  test('supprimer un onglet laisse les notes sans classement', () {
    final binder = const NoteBinder()
        .addTab(id: 'a', name: 'Travail', color: '#F08A2A')
        .assign('jira.md', 'a');
    final cleared = binder.removeTab('a');
    expect(cleared.tabs, isEmpty);
    expect(cleared.tabIdOf('jira.md'), isNull);
  });

  test('renommer un fichier garde son onglet', () {
    final binder = const NoteBinder()
        .addTab(id: 'a', name: 'Idées', color: '#7B5EA7')
        .assign('brouillon.md', 'a')
        .moveFile('brouillon.md', 'idees.md');
    expect(binder.tabIdOf('idees.md'), 'a');
    expect(binder.tabIdOf('brouillon.md'), isNull);
  });

  test('un classement vers un onglet inconnu est ignoré', () {
    final binder = const NoteBinder().assign('note.md', 'absent');
    expect(binder.files, isEmpty);
    final parsed = NoteBinder.fromJson({
      'tabs': [
        {'id': 'a', 'name': 'Ok', 'color': '#C23B55'},
      ],
      'files': {'note.md': 'fantome', 'autre.md': 'a'},
    });
    expect(parsed.tabIdOf('note.md'), isNull);
    expect(parsed.tabIdOf('autre.md'), 'a');
  });
}
