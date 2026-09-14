import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';

class AppSettingsStore extends ChangeNotifier {
  AppSettings current = const AppSettings();

  static AppSettingsStore create() => AppSettingsStore();

  Future<void> load() async {}

  Future<void> update(AppSettings next) async {
    current = next;
    notifyListeners();
  }
}
