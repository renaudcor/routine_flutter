import 'dart:convert';
import 'dart:io';

import '../models/calendar_task.dart';
import 'calendar_rules.dart';
import 'app_data_paths.dart';

class CalendarStore {
  CalendarStore(this.file);

  final File file;

  static CalendarStore create() => CalendarStore(AppDataPaths.calendarFile());

  Future<void> ensureSeeded() async {
    await AppDataPaths.migrateFile(file, 'calendar.json');
    if (await file.exists()) return;
    await file.parent.create(recursive: true);
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(
      CalendarBook().toJson(),
    ));
  }

  Future<CalendarBook> read() async {
    await ensureSeeded();
    final json = jsonDecode(await file.readAsString());
    if (json is! Map) return CalendarBook();
    return CalendarRules.sanitizeBook(
      CalendarBook.fromJson(Map<String, dynamic>.from(json)),
    );
  }

  Future<void> write(CalendarBook book) async {
    final clean = CalendarRules.sanitizeBook(book);
    await file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(clean.toJson()));
  }
}
