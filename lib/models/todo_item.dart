class TodoItem {
  const TodoItem({
    required this.id,
    required this.title,
    this.done = false,
    required this.created,
  });

  final String id;
  final String title;
  final bool done;
  final DateTime created;

  TodoItem copyWith({
    String? id,
    String? title,
    bool? done,
    DateTime? created,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
      created: created ?? this.created,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
        'created': created.toIso8601String(),
      };

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      done: json['done'] as bool? ?? false,
      created: DateTime.tryParse(json['created'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class TodoList {
  TodoList({List<TodoItem>? items}) : items = items ?? [];

  List<TodoItem> items;

  Map<String, dynamic> toJson() => {
        'items': [for (final item in items) item.toJson()],
      };

  factory TodoList.fromJson(Map<String, dynamic> json) {
    return TodoList(
      items: [
        for (final e in (json['items'] as List? ?? []))
          if (e is Map) TodoItem.fromJson(Map<String, dynamic>.from(e)),
      ],
    );
  }
}
