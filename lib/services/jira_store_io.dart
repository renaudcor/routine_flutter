import 'dart:convert';
import 'dart:io';

import '../models/jira_models.dart';
import 'app_data_paths.dart';

class JiraStore {
  JiraStore(this.file);

  final File file;

  static JiraStore create() => JiraStore(AppDataPaths.jiraFile());

  Future<JiraSettings> read() async {
    if (!await file.exists()) return const JiraSettings();
    final json = jsonDecode(await file.readAsString());
    if (json is! Map) return const JiraSettings();
    return JiraSettings.fromJson(Map<String, dynamic>.from(json));
  }

  Future<void> write(JiraSettings settings) async {
    await file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(settings.toJson()));
  }
}
