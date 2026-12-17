import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import 'app_data_paths.dart';

class AppSettingsStore extends ChangeNotifier {
  AppSettingsStore(this.file);

  final File file;
  AppSettings current = const AppSettings();

  static AppSettingsStore create() =>
      AppSettingsStore(AppDataPaths.settingsFile());

  Future<void> load() async {
    if (await file.exists()) {
      final json = jsonDecode(await file.readAsString());
      if (json is Map) {
        current = AppSettings.fromJson(Map<String, dynamic>.from(json));
      }
    }
    notifyListeners();
  }

  Future<void> update(AppSettings next) async {
    current = next;
    notifyListeners();
    await file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(next.toJson()));
  }
}
