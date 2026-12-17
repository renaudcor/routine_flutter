import 'package:uuid/uuid.dart';

import '../l10n/app_strings.dart';
import '../models/todo_item.dart';

class TodoRules {
  static const _uuid = Uuid();

  static TodoItem sanitize(TodoItem input, {String? existingId}) {
    final title = input.title.trim();
    if (title.isEmpty) {
      throw StateError(S.active.titleRequired);
    }
    return TodoItem(
      id:
          existingId ??
          (input.id.trim().isEmpty ? _uuid.v4() : input.id.trim()),
      title: title,
      done: input.done,
      created: input.created,
    );
  }

  static TodoList sanitizeList(TodoList list) {
    final seen = <String>{};
    final items = <TodoItem>[];
    for (final item in list.items) {
      try {
        final clean = sanitize(
          item,
          existingId: item.id.trim().isEmpty ? null : item.id,
        );
        if (!seen.add(clean.id)) continue;
        items.add(clean);
      } catch (_) {}
    }
    return TodoList(items: items);
  }
}
