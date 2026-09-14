import 'package:flutter_test/flutter_test.dart';
import 'package:routine/models/button_catalog.dart';
import 'package:routine/models/button_section.dart';
import 'package:routine/models/launcher_button.dart';

LauncherButton _b(String id, int sort) => LauncherButton(
      id: id,
      title: id,
      command: 'echo',
      sectionId: ButtonSection.generalId,
      sortIndex: sort,
    );

void main() {
  test('insertIndex décale après le départ de l’élément', () {
    expect(ButtonCatalog.insertIndex(from: 0, gap: 2), 1);
    expect(ButtonCatalog.insertIndex(from: 2, gap: 0), 0);
    expect(ButtonCatalog.insertIndex(from: 1, gap: 1), 1);
  });

  test('moveButton place A entre B et C', () {
    final catalog = ButtonCatalog(
      buttons: [_b('a', 0), _b('b', 1), _b('c', 2)],
    );
    catalog.moveButton(
      'a',
      sectionId: ButtonSection.generalId,
      toIndex: ButtonCatalog.insertIndex(from: 0, gap: 2),
    );
    expect(
      catalog.inSection(ButtonSection.generalId).map((e) => e.id).toList(),
      ['b', 'a', 'c'],
    );
  });
}
