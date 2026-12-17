import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../l10n/app_strings.dart';
import '../models/jira_models.dart';
import 'jira_search.dart';

class JiraClient {
  JiraClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  Future<JiraBoardSnapshot> fetchBoard(JiraSettings settings) async {
    final ctx = _Ctx.from(settings);
    final boards = await _listBoards(ctx);
    final boardId = _pickBoardId(boards, settings.boardId);
    if (boardId == null) {
      final issues = await _searchAssigned(ctx);
      return JiraBoardSnapshot(
        boards: boards,
        selectedBoardId: null,
        columns: columnsFromStatuses(issues),
        issues: issues,
      );
    }

    final configRes = await _send(
      ctx,
      method: 'GET',
      path: '/rest/agile/1.0/board/$boardId/configuration',
    );
    var columns = <JiraColumn>[];
    if (configRes.statusCode >= 200 && configRes.statusCode < 300) {
      columns = parseJiraColumns(jsonDecode(configRes.body));
    }

    final issueRes = await _send(
      ctx,
      method: 'GET',
      path: '/rest/agile/1.0/board/$boardId/issue',
      query: {
        'jql': jiraAssignedOpenJql,
        'maxResults': '50',
        'fields': jiraListFields.join(','),
      },
    );
    var issues = <JiraIssue>[];
    if (issueRes.statusCode >= 200 && issueRes.statusCode < 300) {
      issues = parseJiraSearchIssues(jsonDecode(issueRes.body));
    } else {
      issues = await _searchAssigned(ctx);
    }
    if (columns.isEmpty) columns = columnsFromStatuses(issues);
    return JiraBoardSnapshot(
      boards: boards,
      selectedBoardId: boardId,
      columns: columns,
      issues: issues,
    );
  }

  Future<JiraIssueDetail> fetchIssue(JiraSettings settings, String key) async {
    final ctx = _Ctx.from(settings);
    final res = await _send(
      ctx,
      method: 'GET',
      path: '/rest/api/3/issue/$key',
      query: {'fields': jiraDetailFields.join(',')},
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw StateError(jiraHttpErrorMessage(res.statusCode));
    }
    return parseJiraIssueDetail(
      Map<String, dynamic>.from(jsonDecode(res.body) as Map),
    );
  }

  Future<JiraIssue> moveToColumn({
    required JiraSettings settings,
    required JiraIssue issue,
    required JiraColumn column,
  }) async {
    if (column.containsStatus(issue.statusId)) return issue;
    final ctx = _Ctx.from(settings);
    final transRes = await _send(
      ctx,
      method: 'GET',
      path: '/rest/api/3/issue/${issue.key}/transitions',
    );
    if (transRes.statusCode < 200 || transRes.statusCode >= 300) {
      throw StateError(jiraHttpErrorMessage(transRes.statusCode));
    }
    final transitions = parseJiraTransitions(jsonDecode(transRes.body));
    final transitionId = pickTransitionId(
      transitions: transitions,
      targetStatusIds: column.statusIds,
    );
    if (transitionId == null) {
      throw StateError(S.active.noTransition(column.name, issue.key));
    }
    final moveRes = await _send(
      ctx,
      method: 'POST',
      path: '/rest/api/3/issue/${issue.key}/transitions',
      body: {
        'transition': {'id': transitionId},
      },
    );
    if (moveRes.statusCode < 200 || moveRes.statusCode >= 300) {
      throw StateError(jiraHttpErrorMessage(moveRes.statusCode));
    }
    final match = transitions.firstWhere((t) => t.id == transitionId);
    return issue.copyWith(
      status: match.toStatusName,
      statusId: match.toStatusId,
    );
  }

  Future<List<JiraIssue>> fetchAssignedOpen(JiraSettings settings) async {
    return _searchAssigned(_Ctx.from(settings));
  }

  Future<void> addWorklog({
    required JiraSettings settings,
    required String issueKey,
    required String timeSpent,
    String comment = '',
    String remainingEstimate = '',
    DateTime? started,
  }) async {
    final spent = normalizeJiraDuration(timeSpent);
    if (!isJiraDuration(spent)) {
      throw StateError(S.active.invalidDuration);
    }
    final remaining = normalizeJiraDuration(remainingEstimate);
    final ctx = _Ctx.from(settings);
    final body = <String, dynamic>{
      'timeSpent': spent,
      'started': formatJiraStarted(started ?? DateTime.now()),
      if (comment.trim().isNotEmpty) 'comment': plainTextToAdf(comment),
    };
    final res = await _send(
      ctx,
      method: 'POST',
      path: '/rest/api/3/issue/$issueKey/worklog',
      query: {
        'adjustEstimate': remaining.isEmpty ? 'auto' : 'new',
        if (remaining.isNotEmpty) 'newEstimate': remaining,
      },
      body: body,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      if (res.statusCode == 400) {
        throw StateError(S.active.jiraRejectsTime);
      }
      throw StateError(jiraHttpErrorMessage(res.statusCode));
    }
  }

  Future<void> updateWorklog({
    required JiraSettings settings,
    required String issueKey,
    required String worklogId,
    required String timeSpent,
    String comment = '',
  }) async {
    final spent = normalizeJiraDuration(timeSpent);
    if (worklogId.trim().isEmpty) {
      throw StateError(S.active.worklogMissing);
    }
    if (!isJiraDuration(spent)) {
      throw StateError(S.active.invalidDuration);
    }
    final ctx = _Ctx.from(settings);
    final res = await _send(
      ctx,
      method: 'PUT',
      path: '/rest/api/3/issue/$issueKey/worklog/${worklogId.trim()}',
      query: {'adjustEstimate': 'auto'},
      body: {'timeSpent': spent, 'comment': plainTextToAdf(comment)},
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      if (res.statusCode == 400) {
        throw StateError(S.active.jiraRejectsEdit);
      }
      throw StateError(jiraHttpErrorMessage(res.statusCode));
    }
  }

  Future<void> deleteWorklog({
    required JiraSettings settings,
    required String issueKey,
    required String worklogId,
  }) async {
    if (worklogId.trim().isEmpty) {
      throw StateError(S.active.worklogMissing);
    }
    final ctx = _Ctx.from(settings);
    final res = await _send(
      ctx,
      method: 'DELETE',
      path: '/rest/api/3/issue/$issueKey/worklog/${worklogId.trim()}',
      query: {'adjustEstimate': 'auto'},
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw StateError(jiraHttpErrorMessage(res.statusCode));
    }
  }

  Future<List<JiraBoard>> _listBoards(_Ctx ctx) async {
    final res = await _send(
      ctx,
      method: 'GET',
      path: '/rest/agile/1.0/board',
      query: {'maxResults': '50'},
    );
    if (res.statusCode == 404 || res.statusCode == 410) return [];
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw StateError(jiraHttpErrorMessage(res.statusCode));
    }
    return parseJiraBoards(jsonDecode(res.body));
  }

  Future<List<JiraIssue>> _searchAssigned(_Ctx ctx) async {
    final modern = await _send(
      ctx,
      method: 'POST',
      path: '/rest/api/3/search/jql',
      body: {
        'jql': jiraAssignedOpenJql,
        'maxResults': 50,
        'fields': jiraListFields,
      },
    );
    if (modern.statusCode >= 200 && modern.statusCode < 300) {
      return parseJiraSearchIssues(jsonDecode(modern.body));
    }
    if (modern.statusCode != 404 && modern.statusCode != 410) {
      throw StateError(jiraHttpErrorMessage(modern.statusCode));
    }
    final legacy = await _send(
      ctx,
      method: 'GET',
      path: '/rest/api/2/search',
      query: {
        'jql': jiraAssignedOpenJql,
        'maxResults': '50',
        'fields': jiraListFields.join(','),
      },
    );
    if (legacy.statusCode >= 200 && legacy.statusCode < 300) {
      return parseJiraSearchIssues(jsonDecode(legacy.body));
    }
    throw StateError(jiraHttpErrorMessage(legacy.statusCode));
  }

  int? _pickBoardId(List<JiraBoard> boards, int? preferred) {
    if (boards.isEmpty) return null;
    if (preferred != null && boards.any((b) => b.id == preferred)) {
      return preferred;
    }
    return boards.first.id;
  }

  Future<http.Response> _send(
    _Ctx ctx, {
    required String method,
    required String path,
    Map<String, String>? query,
    Object? body,
  }) {
    var uri = Uri.parse('${ctx.base}$path');
    if (query != null) uri = uri.replace(queryParameters: query);
    final headers = ctx.headers;
    return switch (method) {
      'POST' => _http.post(uri, headers: headers, body: jsonEncode(body ?? {})),
      'PUT' => _http.put(uri, headers: headers, body: jsonEncode(body ?? {})),
      'DELETE' => _http.delete(uri, headers: headers),
      _ => _http.get(uri, headers: headers),
    };
  }
}

class _Ctx {
  _Ctx({required this.base, required this.headers});

  final String base;
  final Map<String, String> headers;

  factory _Ctx.from(JiraSettings settings) {
    if (!settings.isComplete) {
      throw StateError(S.active.missingCredentials);
    }
    final token = base64Encode(
      utf8.encode('${settings.email.trim()}:${settings.token}'),
    );
    return _Ctx(
      base: normalizeJiraBaseUrl(settings.baseUrl),
      headers: {
        HttpHeaders.authorizationHeader: 'Basic $token',
        HttpHeaders.acceptHeader: 'application/json',
        HttpHeaders.contentTypeHeader: 'application/json',
      },
    );
  }
}
