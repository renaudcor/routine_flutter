import '../models/calendar_task.dart';
import 'calendar_rules.dart';

class CalendarStore {
  CalendarStore();

  CalendarBook _memory = CalendarBook();

  static CalendarStore create() => CalendarStore();

  Future<CalendarBook> read() async => _memory;

  Future<void> write(CalendarBook book) async {
    _memory = CalendarRules.sanitizeBook(book);
  }
}
