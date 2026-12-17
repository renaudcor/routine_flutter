import 'package:flutter_test/flutter_test.dart';
import 'package:routine/models/calendar_task.dart';
import 'package:routine/services/calendar_occurrences.dart';

void main() {
  CalendarTask task({
    RecurrenceUnit unit = RecurrenceUnit.none,
    int interval = 1,
    DateTime? start,
    DaySlot slot = DaySlot.morning,
  }) {
    return CalendarTask(
      id: 't',
      title: 'Tâche',
      startDate: start ?? DateTime(2026, 9, 7),
      slot: slot,
      unit: unit,
      interval: interval,
    );
  }

  test('sans récurrence seulement le jour de départ', () {
    final t = task();
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 9, 7)), isTrue);
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 9, 8)), isFalse);
  });

  test('tous les 2 jours', () {
    final t = task(unit: RecurrenceUnit.day, interval: 2);
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 9, 7)), isTrue);
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 9, 8)), isFalse);
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 9, 9)), isTrue);
  });

  test('toutes les 2 semaines, même jour', () {
    final t = task(unit: RecurrenceUnit.week, interval: 2);
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 9, 7)), isTrue);
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 9, 14)), isFalse);
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 9, 21)), isTrue);
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 9, 8)), isFalse);
  });

  test('tous les mois, jour calé en fin de mois court', () {
    final t = task(
      unit: RecurrenceUnit.month,
      interval: 1,
      start: DateTime(2026, 1, 31),
    );
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 1, 31)), isTrue);
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 2, 28)), isTrue);
    expect(CalendarOccurrences.occursOn(t, DateTime(2026, 3, 31)), isTrue);
  });

  test('filtre les jours visibles d’une semaine', () {
    final monday = DateTime(2026, 9, 7);
    final days = CalendarOccurrences.visibleDays(monday, [1, 3, 5]);
    expect(days.map(dateKey).toList(), [
      '2026-09-07',
      '2026-09-09',
      '2026-09-11',
    ]);
  });
}
