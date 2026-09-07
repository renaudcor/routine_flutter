import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/calendar_task.dart';
import 'calendar_rules.dart';

class CalendarStore {
  CalendarStore(this.file);

  final File file;

  static CalendarStore create() => CalendarStore(defaultFile());

  static File defaultFile() {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    return File(p.join(exeDir, 'data', 'calendar.json'));
  }

  Future<void> ensureSeeded() async {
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
