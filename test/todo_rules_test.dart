import 'package:flutter_test/flutter_test.dart';
import 'package:routine/models/todo_item.dart';
import 'package:routine/services/todo_rules.dart';

void main() {
  test('sanitize refuse un titre vide', () {
    expect(
      () => TodoRules.sanitize(
        TodoItem(id: '1', title: '  ', created: DateTime(2026, 1, 1)),
      ),
      throwsStateError,
    );
  });

  test('sanitizeList retire les doublons et les titres vides', () {
    final list = TodoRules.sanitizeList(
      TodoList(
        items: [
          TodoItem(
            id: 'a',
            title: 'Acheter du pain',
            created: DateTime(2026, 1, 1),
          ),
          TodoItem(id: 'a', title: 'Doublon', created: DateTime(2026, 1, 2)),
          TodoItem(id: 'b', title: '   ', created: DateTime(2026, 1, 3)),
          TodoItem(id: '', title: 'Appeler', created: DateTime(2026, 1, 4)),
        ],
      ),
    );
    expect(list.items, hasLength(2));
    expect(list.items.first.title, 'Acheter du pain');
    expect(list.items.last.title, 'Appeler');
    expect(list.items.last.id, isNotEmpty);
  });

  test('JSON round-trip', () {
    final original = TodoList(
      items: [
        TodoItem(
          id: 't1',
          title: 'Relire la note',
          done: true,
          created: DateTime.utc(2026, 11, 26, 10),
        ),
      ],
    );
    final restored = TodoList.fromJson(original.toJson());
    expect(restored.items.single.title, 'Relire la note');
    expect(restored.items.single.done, isTrue);
  });
}
