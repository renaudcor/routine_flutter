import '../l10n/app_strings.dart';
import '../models/jira_models.dart';

class JiraClient {
  JiraClient();

  Future<JiraBoardSnapshot> fetchBoard(JiraSettings settings) async {
    throw StateError(S.active.jiraDesktopOnly);
  }

  Future<JiraIssueDetail> fetchIssue(JiraSettings settings, String key) async {
    throw StateError(S.active.jiraDesktopOnly);
  }

  Future<JiraIssue> moveToColumn({
    required JiraSettings settings,
    required JiraIssue issue,
    required JiraColumn column,
  }) async {
    throw StateError(S.active.jiraDesktopOnly);
  }

  Future<List<JiraIssue>> fetchAssignedOpen(JiraSettings settings) async {
    throw StateError(S.active.jiraDesktopOnly);
  }

  Future<void> addWorklog({
    required JiraSettings settings,
    required String issueKey,
    required String timeSpent,
    String comment = '',
    String remainingEstimate = '',
    DateTime? started,
  }) async {
    throw StateError(S.active.jiraDesktopOnly);
  }

  Future<void> updateWorklog({
    required JiraSettings settings,
    required String issueKey,
    required String worklogId,
    required String timeSpent,
    String comment = '',
  }) async {
    throw StateError(S.active.jiraDesktopOnly);
  }

  Future<void> deleteWorklog({
    required JiraSettings settings,
    required String issueKey,
    required String worklogId,
  }) async {
    throw StateError(S.active.jiraDesktopOnly);
  }
}
