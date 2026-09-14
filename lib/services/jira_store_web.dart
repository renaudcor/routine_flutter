import '../models/jira_models.dart';

class JiraStore {
  JiraStore();

  JiraSettings _memory = const JiraSettings();

  static JiraStore create() => JiraStore();

  Future<JiraSettings> read() async => _memory;

  Future<void> write(JiraSettings settings) async {
    _memory = settings;
  }
}
