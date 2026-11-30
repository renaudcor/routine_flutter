import '../models/jira_models.dart';

class JiraClient {
  JiraClient();

  Future<JiraBoardSnapshot> fetchBoard(JiraSettings settings) async {
    throw StateError(
      'Jira n’est disponible que dans routine.exe (pas en preview web).',
    );
  }

  Future<JiraIssueDetail> fetchIssue(JiraSettings settings, String key) async {
    throw StateError(
      'Jira n’est disponible que dans routine.exe (pas en preview web).',
    );
  }

  Future<JiraIssue> moveToColumn({
    required JiraSettings settings,
    required JiraIssue issue,
    required JiraColumn column,
  }) async {
    throw StateError(
      'Jira n’est disponible que dans routine.exe (pas en preview web).',
    );
  }

  Future<List<JiraIssue>> fetchAssignedOpen(JiraSettings settings) async {
    throw StateError(
      'Jira n’est disponible que dans routine.exe (pas en preview web).',
    );
  }

  Future<void> addWorklog({
    required JiraSettings settings,
    required String issueKey,
    required String timeSpent,
    String comment = '',
    String remainingEstimate = '',
    DateTime? started,
  }) async {
    throw StateError(
      'Jira n’est disponible que dans routine.exe (pas en preview web).',
    );
  }
}
