import 'package:flutter/foundation.dart';

import '../models/calendar_task.dart';

class NotesNavigator extends ChangeNotifier {
  DateTime journalDate = dateOnly(DateTime.now());
  int requestId = 0;
  Set<String> filledJournalDays = {};

  void openJournal(DateTime date) {
    journalDate = dateOnly(date);
    requestId++;
    notifyListeners();
  }

  void setFilledJournalDays(Set<String> keys) {
    if (setEquals(filledJournalDays, keys)) return;
    filledJournalDays = keys;
    notifyListeners();
  }
}
