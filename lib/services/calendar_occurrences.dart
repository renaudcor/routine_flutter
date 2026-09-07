import '../models/calendar_task.dart';

class CalendarOccurrences {
  static DateTime mondayOf(DateTime date) {
    final d = dateOnly(date);
    return d.subtract(Duration(days: d.weekday - DateTime.monday));
  }

  static List<DateTime> visibleDays(DateTime weekMonday, List<int> weekdays) {
    return [
      for (var i = 0; i < 7; i++)
        if (weekdays.contains(weekMonday.add(Duration(days: i)).weekday))
          weekMonday.add(Duration(days: i)),
    ];
  }

  static bool occursOn(CalendarTask task, DateTime date) {
    final day = dateOnly(date);
    final start = dateOnly(task.startDate);
    if (day.isBefore(start)) return false;
    final interval = task.interval < 1 ? 1 : task.interval;
    switch (task.unit) {
      case RecurrenceUnit.none:
        return day == start;
      case RecurrenceUnit.day:
        return day.difference(start).inDays % interval == 0;
      case RecurrenceUnit.week:
        if (day.weekday != start.weekday) return false;
        return (day.difference(start).inDays ~/ 7) % interval == 0;
      case RecurrenceUnit.month:
        final months = (day.year - start.year) * 12 + (day.month - start.month);
        if (months % interval != 0) return false;
        return day.day == _dayInMonth(start.day, day.year, day.month);
    }
  }

  static List<CalendarTask> forSlot({
    required List<CalendarTask> tasks,
    required DateTime date,
    required DaySlot slot,
  }) {
    return [
      for (final task in tasks)
        if (task.slot == slot && occursOn(task, date)) task,
    ];
  }

  static int _dayInMonth(int preferredDay, int year, int month) {
    final last = DateTime(year, month + 1, 0).day;
    return preferredDay > last ? last : preferredDay;
  }
}
