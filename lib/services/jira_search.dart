import '../l10n/app_strings.dart';
import '../models/jira_models.dart';

/// Tickets ouverts assignés à l’utilisateur connecté.
const jiraAssignedOpenJql =
    'assignee = currentUser() AND resolution = Unresolved ORDER BY updated DESC';

const jiraListFields = [
  'summary',
  'status',
  'issuetype',
  'priority',
  'timetracking',
];

const jiraDetailFields = [
  'summary',
  'description',
  'status',
  'issuetype',
  'priority',
  'timetracking',
  'worklog',
  'comment',
  'assignee',
  'reporter',
  'labels',
  'parent',
  'created',
  'updated',
];

const jiraApiTokenUrl =
    'https://id.atlassian.com/manage-profile/security/api-tokens';

String normalizeJiraBaseUrl(String raw) {
  var url = raw.trim();
  if (url.isEmpty) {
    throw StateError(S.active.jiraUrlRequired);
  }
  if (!url.startsWith('http://') && !url.startsWith('https://')) {
    url = 'https://$url';
  }
  while (url.endsWith('/')) {
    url = url.substring(0, url.length - 1);
  }
  return url;
}

List<JiraIssue> parseJiraSearchIssues(Object? json) {
  if (json is! Map) return [];
  final issues = json['issues'];
  if (issues is! List) return [];
  return [
    for (final item in issues)
      if (item is Map) parseJiraIssue(Map<String, dynamic>.from(item)),
  ];
}

JiraIssue parseJiraIssue(Map<String, dynamic> json) {
  final fields = _map(json['fields']);
  final status = _map(fields['status']);
  final type = _map(fields['issuetype']);
  final priority = _map(fields['priority']);
  final tracking = _map(fields['timetracking']);
  return JiraIssue(
    key: json['key'] as String? ?? '',
    summary: fields['summary'] as String? ?? '',
    status: status['name'] as String? ?? '',
    statusId: '${status['id'] ?? ''}',
    type: type['name'] as String? ?? '',
    priority: priority['name'] as String? ?? '',
    timeSpent: tracking['timeSpent'] as String? ?? '',
  );
}

List<JiraBoard> parseJiraBoards(Object? json) {
  if (json is! Map) return [];
  final values = json['values'];
  if (values is! List) return [];
  return [
    for (final item in values)
      if (item is Map)
        JiraBoard(
          id: (item['id'] as num?)?.toInt() ?? 0,
          name: item['name'] as String? ?? '',
          type: item['type'] as String? ?? '',
        ),
  ];
}

List<JiraColumn> parseJiraColumns(Object? json) {
  if (json is! Map) return [];
  final config = _map(json['columnConfig']);
  final columns = config['columns'];
  if (columns is! List) return [];
  return [
    for (final item in columns)
      if (item is Map)
        JiraColumn(
          name: item['name'] as String? ?? '',
          statusIds: [
            for (final status in (item['statuses'] as List? ?? []))
              if (status is Map && status['id'] != null) '${status['id']}',
          ],
        ),
  ];
}

List<JiraTransition> parseJiraTransitions(Object? json) {
  if (json is! Map) return [];
  final transitions = json['transitions'];
  if (transitions is! List) return [];
  return [
    for (final item in transitions)
      if (item is Map)
        JiraTransition(
          id: '${item['id'] ?? ''}',
          name: item['name'] as String? ?? '',
          toStatusId: '${_map(item['to'])['id'] ?? ''}',
          toStatusName: _map(item['to'])['name'] as String? ?? '',
        ),
  ];
}

String? pickTransitionId({
  required List<JiraTransition> transitions,
  required Iterable<String> targetStatusIds,
}) {
  final targets = targetStatusIds.toSet();
  for (final transition in transitions) {
    if (targets.contains(transition.toStatusId)) return transition.id;
  }
  return null;
}

List<JiraColumn> columnsFromStatuses(List<JiraIssue> issues) {
  final seen = <String>{};
  return [
    for (final issue in issues)
      if (issue.statusId.isNotEmpty && seen.add(issue.statusId))
        JiraColumn(name: issue.status, statusIds: [issue.statusId]),
  ];
}

Map<String, List<JiraIssue>> groupIssuesByColumn(
  List<JiraColumn> columns,
  List<JiraIssue> issues,
) {
  final grouped = <String, List<JiraIssue>>{
    for (final column in columns) column.name: [],
  };
  const other = 'Autres';
  for (final issue in issues) {
    JiraColumn? match;
    for (final column in columns) {
      if (column.containsStatus(issue.statusId)) {
        match = column;
        break;
      }
    }
    final name = match?.name ?? other;
    grouped.putIfAbsent(name, () => []);
    grouped[name]!.add(issue);
  }
  return grouped;
}

JiraIssueDetail parseJiraIssueDetail(Map<String, dynamic> json) {
  final fields = _map(json['fields']);
  final tracking = _map(fields['timetracking']);
  final worklog = _map(fields['worklog']);
  final comment = _map(fields['comment']);
  final parent = _map(fields['parent']);
  final labels = [
    for (final label in (fields['labels'] as List? ?? []))
      if (label is String && label.isNotEmpty) label,
  ];
  final worklogs = [
    for (final item in (worklog['worklogs'] as List? ?? []).reversed)
      if (item is Map) parseJiraWorklog(Map<String, dynamic>.from(item)),
  ].take(20).toList();
  final comments = [
    for (final item in (comment['comments'] as List? ?? []).reversed)
      if (item is Map) parseJiraComment(Map<String, dynamic>.from(item)),
  ].take(5).toList();
  return JiraIssueDetail(
    issue: parseJiraIssue(json),
    description: adfToText(fields['description']).trim(),
    originalEstimate: tracking['originalEstimate'] as String? ?? '',
    remainingEstimate: tracking['remainingEstimate'] as String? ?? '',
    timeSpent: tracking['timeSpent'] as String? ?? '',
    originalEstimateSeconds: jiraTrackingSeconds(
      tracking,
      'originalEstimateSeconds',
      tracking['originalEstimate'] as String? ?? '',
    ),
    remainingEstimateSeconds: jiraTrackingSeconds(
      tracking,
      'remainingEstimateSeconds',
      tracking['remainingEstimate'] as String? ?? '',
    ),
    timeSpentSeconds: jiraTrackingSeconds(
      tracking,
      'timeSpentSeconds',
      tracking['timeSpent'] as String? ?? '',
    ),
    assignee: _map(fields['assignee'])['displayName'] as String? ?? '',
    reporter: _map(fields['reporter'])['displayName'] as String? ?? '',
    labels: labels,
    parentKey: parent['key'] as String? ?? '',
    created: fields['created'] as String? ?? '',
    updated: fields['updated'] as String? ?? '',
    worklogs: worklogs,
    comments: comments,
  );
}

JiraWorklog parseJiraWorklog(Map<String, dynamic> json) {
  return JiraWorklog(
    id: '${json['id'] ?? ''}',
    author: _map(json['author'])['displayName'] as String? ?? '',
    timeSpent: json['timeSpent'] as String? ?? '',
    started: json['started'] as String? ?? '',
    comment: adfToText(json['comment']).trim(),
  );
}

JiraComment parseJiraComment(Map<String, dynamic> json) {
  return JiraComment(
    author: _map(json['author'])['displayName'] as String? ?? '',
    created: json['created'] as String? ?? '',
    body: adfToText(json['body']).trim(),
  );
}

String adfToText(Object? node) {
  if (node == null) return '';
  if (node is String) return node;
  if (node is List) return node.map(adfToText).join();
  if (node is! Map) return '';
  final type = node['type'] as String? ?? '';
  final text = node['text'] as String? ?? '';
  final content = adfToText(node['content']);
  return switch (type) {
    'text' => text,
    'hardBreak' => '\n',
    'paragraph' || 'heading' || 'blockquote' => '$content\n\n',
    'listItem' => '• $content',
    'bulletList' || 'orderedList' || 'codeBlock' => '$content\n',
    'mention' => '@${_map(node['attrs'])['text'] ?? text}',
    'emoji' => '${_map(node['attrs'])['text'] ?? ''}',
    'inlineCard' ||
    'blockCard' => _map(node['attrs'])['url'] as String? ?? content,
    _ => content.isEmpty ? text : content,
  };
}

final _jiraDuration = RegExp(
  r'^\s*(\d+(?:[.,]\d+)?\s*[wdhm]\s*)+\s*$',
  caseSensitive: false,
);

String normalizeJiraDuration(String raw) {
  return raw.trim().replaceAllMapped(
    RegExp(r'(\d+(?:[.,]\d+)?)\s*[jJ]\b'),
    (match) => '${match[1]}d',
  );
}

bool isJiraDuration(String raw) =>
    _jiraDuration.hasMatch(normalizeJiraDuration(raw));

int jiraTrackingSeconds(
  Map<String, dynamic> tracking,
  String secondsKey,
  String label,
) {
  final raw = tracking[secondsKey];
  if (raw is num) return raw.toInt();
  return jiraDurationToSeconds(label);
}

/// Jira Cloud: 1d = 8h, 1w = 5d.
int jiraDurationToSeconds(String raw) {
  final text = normalizeJiraDuration(raw);
  if (text.isEmpty) return 0;
  var total = 0;
  for (final match in RegExp(
    r'(\d+(?:[.,]\d+)?)\s*([wdhm])',
    caseSensitive: false,
  ).allMatches(text)) {
    final amount = double.parse(match.group(1)!.replaceAll(',', '.'));
    total += switch (match.group(2)!.toLowerCase()) {
      'w' => (amount * 5 * 8 * 3600).round(),
      'd' => (amount * 8 * 3600).round(),
      'h' => (amount * 3600).round(),
      'm' => (amount * 60).round(),
      _ => 0,
    };
  }
  return total;
}

String formatJiraSeconds(int seconds) {
  if (seconds <= 0) return '0m';
  final weeks = seconds ~/ (5 * 8 * 3600);
  var rest = seconds % (5 * 8 * 3600);
  final days = rest ~/ (8 * 3600);
  rest %= 8 * 3600;
  final hours = rest ~/ 3600;
  rest %= 3600;
  final minutes = (rest / 60).round();
  final parts = <String>[
    if (weeks > 0) '${weeks}w',
    if (days > 0) '${days}d',
    if (hours > 0) '${hours}h',
    if (minutes > 0) '${minutes}m',
  ];
  return parts.isEmpty ? '0m' : parts.join(' ');
}

Map<String, dynamic> plainTextToAdf(String text) {
  return {
    'type': 'doc',
    'version': 1,
    'content': [
      {
        'type': 'paragraph',
        'content': [
          if (text.trim().isNotEmpty) {'type': 'text', 'text': text.trim()},
        ],
      },
    ],
  };
}

String formatJiraStarted(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  String three(int n) => n.toString().padLeft(3, '0');
  final offset = date.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final hours = two(offset.inHours.abs());
  final minutes = two(offset.inMinutes.abs() % 60);
  return '${date.year.toString().padLeft(4, '0')}-'
      '${two(date.month)}-${two(date.day)}T'
      '${two(date.hour)}:${two(date.minute)}:${two(date.second)}.'
      '${three(date.millisecond)}$sign$hours$minutes';
}

String formatJiraDate(String raw) {
  if (raw.length < 16) return raw;
  return '${raw.substring(8, 10)}/${raw.substring(5, 7)}/${raw.substring(0, 4)} ${raw.substring(11, 16)}';
}

String jiraHttpErrorMessage(int statusCode) {
  final t = S.active;
  return switch (statusCode) {
    400 => t.jiraBadMove,
    401 || 403 => t.jiraBadAuth,
    404 => t.jiraNotFound,
    429 => t.jiraRateLimit,
    _ => t.jiraHttp(statusCode),
  };
}

Map<String, dynamic> _map(Object? value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}
