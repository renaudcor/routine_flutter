import 'dart:convert';
import 'dart:io';

import '../models/todo_item.dart';
import 'app_data_paths.dart';
import 'todo_rules.dart';

class TodoStore {
  TodoStore(this.file);

  final File file;

  static TodoStore create() => TodoStore(AppDataPaths.todosFile());

  Future<void> ensureSeeded() async {
    await AppDataPaths.migrateFile(file, 'todos.json');
    if (await file.exists()) return;
    await file.parent.create(recursive: true);
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(TodoList().toJson()),
    );
  }

  Future<TodoList> read() async {
    await ensureSeeded();
    final json = jsonDecode(await file.readAsString());
    if (json is! Map) return TodoList();
    return TodoRules.sanitizeList(
      TodoList.fromJson(Map<String, dynamic>.from(json)),
    );
  }

  Future<void> write(TodoList list) async {
    final clean = TodoRules.sanitizeList(list);
    await file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(clean.toJson()));
  }
}
