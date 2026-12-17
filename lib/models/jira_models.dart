class JiraSettings {
  const JiraSettings({
    this.baseUrl = '',
    this.email = '',
    this.token = '',
    this.boardId,
    this.collapsedColumns = const [],
  });

  final String baseUrl;
  final String email;
  final String token;
  final int? boardId;
  final List<String> collapsedColumns;

  bool get isComplete =>
      baseUrl.trim().isNotEmpty &&
      email.trim().isNotEmpty &&
      token.trim().isNotEmpty;

  JiraSettings copyWith({
    String? baseUrl,
    String? email,
    String? token,
    int? boardId,
    bool clearBoardId = false,
    List<String>? collapsedColumns,
  }) {
    return JiraSettings(
      baseUrl: baseUrl ?? this.baseUrl,
      email: email ?? this.email,
      token: token ?? this.token,
      boardId: clearBoardId ? null : (boardId ?? this.boardId),
      collapsedColumns: collapsedColumns ?? this.collapsedColumns,
    );
  }

  Map<String, dynamic> toJson() => {
    'baseUrl': baseUrl,
    'email': email,
    'token': token,
    if (boardId != null) 'boardId': boardId,
    'collapsedColumns': collapsedColumns,
  };

  factory JiraSettings.fromJson(Map<String, dynamic> json) {
    final rawBoard = json['boardId'];
    final collapsed = json['collapsedColumns'];
    return JiraSettings(
      baseUrl: json['baseUrl'] as String? ?? '',
      email: json['email'] as String? ?? '',
      token: json['token'] as String? ?? '',
      boardId: rawBoard is int
          ? rawBoard
          : (rawBoard is num ? rawBoard.toInt() : null),
      collapsedColumns: [
        for (final item in (collapsed is List ? collapsed : const []))
          if (item is String && item.isNotEmpty) item,
      ],
    );
  }
}

class JiraBoard {
  const JiraBoard({required this.id, required this.name, this.type = ''});

  final int id;
  final String name;
  final String type;
}

class JiraColumn {
  const JiraColumn({required this.name, required this.statusIds});

  final String name;
  final List<String> statusIds;

  bool containsStatus(String statusId) => statusIds.contains(statusId);
}

class JiraIssue {
  const JiraIssue({
    required this.key,
    required this.summary,
    required this.status,
    required this.statusId,
    this.type = '',
    this.priority = '',
    this.timeSpent = '',
  });

  final String key;
  final String summary;
  final String status;
  final String statusId;
  final String type;
  final String priority;
  final String timeSpent;

  JiraIssue copyWith({String? status, String? statusId, String? timeSpent}) {
    return JiraIssue(
      key: key,
      summary: summary,
      status: status ?? this.status,
      statusId: statusId ?? this.statusId,
      type: type,
      priority: priority,
      timeSpent: timeSpent ?? this.timeSpent,
    );
  }
}

class JiraTransition {
  const JiraTransition({
    required this.id,
    required this.name,
    required this.toStatusId,
    required this.toStatusName,
  });

  final String id;
  final String name;
  final String toStatusId;
  final String toStatusName;
}

class JiraWorklog {
  const JiraWorklog({
    required this.id,
    required this.author,
    required this.timeSpent,
    required this.started,
    this.comment = '',
  });

  final String id;
  final String author;
  final String timeSpent;
  final String started;
  final String comment;
}

class JiraComment {
  const JiraComment({
    required this.author,
    required this.created,
    required this.body,
  });

  final String author;
  final String created;
  final String body;
}

class JiraIssueDetail {
  const JiraIssueDetail({
    required this.issue,
    this.description = '',
    this.originalEstimate = '',
    this.remainingEstimate = '',
    this.timeSpent = '',
    this.originalEstimateSeconds = 0,
    this.remainingEstimateSeconds = 0,
    this.timeSpentSeconds = 0,
    this.assignee = '',
    this.reporter = '',
    this.labels = const [],
    this.parentKey = '',
    this.updated = '',
    this.created = '',
    this.worklogs = const [],
    this.comments = const [],
  });

  final JiraIssue issue;
  final String description;
  final String originalEstimate;
  final String remainingEstimate;
  final String timeSpent;
  final int originalEstimateSeconds;
  final int remainingEstimateSeconds;
  final int timeSpentSeconds;
  final String assignee;
  final String reporter;
  final List<String> labels;
  final String parentKey;
  final String updated;
  final String created;
  final List<JiraWorklog> worklogs;
  final List<JiraComment> comments;
}

class JiraBoardSnapshot {
  const JiraBoardSnapshot({
    required this.boards,
    required this.selectedBoardId,
    required this.columns,
    required this.issues,
  });

  final List<JiraBoard> boards;
  final int? selectedBoardId;
  final List<JiraColumn> columns;
  final List<JiraIssue> issues;
}
