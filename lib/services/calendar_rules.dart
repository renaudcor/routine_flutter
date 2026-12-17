import 'package:uuid/uuid.dart';

import '../l10n/app_strings.dart';
import '../models/calendar_task.dart';

class CalendarRules {
  static const _uuid = Uuid();

  static CalendarTask sanitize(CalendarTask input, {String? existingId}) {
    final title = input.title.trim();
    if (title.isEmpty) {
      throw StateError(S.active.titleRequired);
    }
    final interval = input.unit == RecurrenceUnit.none
        ? 1
        : input.interval.clamp(1, 365);
    return CalendarTask(
      id: existingId ?? (input.id.trim().isEmpty ? _uuid.v4() : input.id),
      title: title,
      startDate: dateOnly(input.startDate),
      slot: input.slot,
      unit: input.unit,
      interval: interval,
      description: input.description.trim(),
      completed: {
        for (final key in input.completed)
          if (parseDateKey(key) != null) key,
      },
    );
  }

  static CalendarBook sanitizeBook(CalendarBook book) {
    final days = <int>{
      for (final d in book.visibleWeekdays)
        if (d >= DateTime.monday && d <= DateTime.sunday) d,
    };
    if (days.isEmpty) {
      days.addAll(List<int>.generate(7, (i) => i + 1));
    }
    return CalendarBook(
      visibleWeekdays: days.toList()..sort(),
      tasks: [
        for (final task in book.tasks)
          sanitize(task, existingId: task.id.trim().isEmpty ? null : task.id),
      ],
    );
  }
}
