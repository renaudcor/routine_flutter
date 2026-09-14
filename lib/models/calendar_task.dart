enum RecurrenceUnit { none, day, week, month }

enum DaySlot { morning, afternoon }

class CalendarTask {
  const CalendarTask({
    required this.id,
    required this.title,
    required this.startDate,
    required this.slot,
    this.unit = RecurrenceUnit.none,
    this.interval = 1,
    this.description = '',
    this.completed = const {},
  });

  final String id;
  final String title;
  final DateTime startDate;
  final DaySlot slot;
  final RecurrenceUnit unit;
  final int interval;
  final String description;
  final Set<String> completed;

  bool isDoneOn(DateTime date) => completed.contains(dateKey(date));

  CalendarTask copyWith({
    String? id,
    String? title,
    DateTime? startDate,
    DaySlot? slot,
    RecurrenceUnit? unit,
    int? interval,
    String? description,
    Set<String>? completed,
  }) {
    return CalendarTask(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      slot: slot ?? this.slot,
      unit: unit ?? this.unit,
      interval: interval ?? this.interval,
      description: description ?? this.description,
      completed: completed ?? this.completed,
    );
  }

  CalendarTask toggleDone(DateTime date) {
    final key = dateKey(date);
    final next = {...completed};
    if (!next.add(key)) next.remove(key);
    return copyWith(completed: next);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'startDate': dateKey(startDate),
        'slot': slot.name,
        'unit': unit.name,
        'interval': interval,
        'description': description,
        'completed': completed.toList()..sort(),
      };

  factory CalendarTask.fromJson(Map<String, dynamic> json) {
    return CalendarTask(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      startDate: parseDateKey(json['startDate'] as String? ?? '') ?? DateTime.now(),
      slot: json['slot'] == 'afternoon' ? DaySlot.afternoon : DaySlot.morning,
      unit: RecurrenceUnit.values.firstWhere(
        (u) => u.name == json['unit'],
        orElse: () => RecurrenceUnit.none,
      ),
      interval: json['interval'] as int? ?? 1,
      description: json['description'] as String? ?? '',
      completed: {
        for (final e in (json['completed'] as List? ?? []))
          if (e is String && e.isNotEmpty) e,
      },
    );
  }
}

class CalendarBook {
  CalendarBook({
    List<int>? visibleWeekdays,
    List<CalendarTask>? tasks,
  })  : visibleWeekdays = _normalizeDays(visibleWeekdays),
        tasks = tasks ?? [];

  List<int> visibleWeekdays;
  List<CalendarTask> tasks;

  Map<String, dynamic> toJson() => {
        'visibleWeekdays': visibleWeekdays,
        'tasks': [for (final t in tasks) t.toJson()],
      };

  factory CalendarBook.fromJson(Map<String, dynamic> json) {
    final days = json['visibleWeekdays'];
    return CalendarBook(
      visibleWeekdays: days is List
          ? [
              for (final d in days)
                if (d is int) d else if (d is num) d.toInt(),
            ]
          : null,
      tasks: [
        for (final e in (json['tasks'] as List? ?? []))
          if (e is Map) CalendarTask.fromJson(Map<String, dynamic>.from(e)),
      ],
    );
  }

  static List<int> _normalizeDays(List<int>? days) {
    final set = <int>{
      for (final d in days ?? const [1, 2, 3, 4, 5, 6, 7])
        if (d >= DateTime.monday && d <= DateTime.sunday) d,
    };
    if (set.isEmpty) {
      set.addAll([1, 2, 3, 4, 5, 6, 7]);
    }
    final list = set.toList()..sort();
    return list;
  }
}

String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime? parseDateKey(String value) {
  final parts = value.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
