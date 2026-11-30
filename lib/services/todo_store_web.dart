import '../models/todo_item.dart';
import 'todo_rules.dart';

class TodoStore {
  TodoStore();

  TodoList _memory = TodoList();

  static TodoStore create() => TodoStore();

  Future<TodoList> read() async => _memory;

  Future<void> write(TodoList list) async {
    _memory = TodoRules.sanitizeList(list);
  }
}
