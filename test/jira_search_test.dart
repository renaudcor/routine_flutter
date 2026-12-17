import 'package:flutter_test/flutter_test.dart';
import 'package:routine/models/jira_models.dart';
import 'package:routine/services/jira_search.dart';

void main() {
  test('le lien du jeton API pointe vers Atlassian', () {
    expect(jiraApiTokenUrl, contains('api-tokens'));
    expect(jiraApiTokenUrl, startsWith('https://id.atlassian.com'));
  });

  test('normalise l’URL Jira', () {
    expect(
      normalizeJiraBaseUrl('espace.atlassian.net/'),
      'https://espace.atlassian.net',
    );
  });

  test('parse une recherche Jira', () {
    final issues = parseJiraSearchIssues({
      'issues': [
        {
          'key': 'ABC-12',
          'fields': {
            'summary': 'Corriger le login',
            'status': {'id': '3', 'name': 'En cours'},
            'issuetype': {'name': 'Bug'},
            'priority': {'name': 'High'},
          },
        },
      ],
    });
    expect(issues, hasLength(1));
    expect(issues.first.key, 'ABC-12');
    expect(issues.first.statusId, '3');
    expect(issues.first.priority, 'High');
  });

  test('groupe les tickets selon les colonnes du board', () {
    const columns = [
      JiraColumn(name: 'À faire', statusIds: ['1']),
      JiraColumn(name: 'En cours', statusIds: ['3']),
    ];
    const issues = [
      JiraIssue(key: 'A-1', summary: 'x', status: 'À faire', statusId: '1'),
      JiraIssue(key: 'A-2', summary: 'y', status: 'En cours', statusId: '3'),
      JiraIssue(key: 'A-3', summary: 'z', status: 'Review', statusId: '9'),
    ];
    final grouped = groupIssuesByColumn(columns, issues);
    expect(grouped['À faire']!.single.key, 'A-1');
    expect(grouped['En cours']!.single.key, 'A-2');
    expect(grouped['Autres']!.single.key, 'A-3');
  });

  test('choisit une transition vers la colonne cible', () {
    const transitions = [
      JiraTransition(
        id: '11',
        name: 'Start',
        toStatusId: '3',
        toStatusName: 'En cours',
      ),
      JiraTransition(
        id: '21',
        name: 'Done',
        toStatusId: '5',
        toStatusName: 'Terminé',
      ),
    ];
    expect(
      pickTransitionId(transitions: transitions, targetStatusIds: ['5']),
      '21',
    );
    expect(
      pickTransitionId(transitions: transitions, targetStatusIds: ['9']),
      isNull,
    );
  });

  test('valide une durée Jira', () {
    expect(isJiraDuration('15m'), isTrue);
    expect(isJiraDuration('1h 30m'), isTrue);
    expect(isJiraDuration('1d'), isTrue);
    expect(isJiraDuration('1j'), isTrue);
    expect(normalizeJiraDuration('1j'), '1d');
    expect(isJiraDuration('abc'), isFalse);
    expect(isJiraDuration('1'), isFalse);
    expect(jiraDurationToSeconds('1h 30m'), 5400);
    expect(jiraDurationToSeconds('1d'), 8 * 3600);
    expect(jiraDurationToSeconds('1j'), 8 * 3600);
    expect(formatJiraSeconds(5400), '1h 30m');
  });

  test('lit les secondes de timetracking Jira', () {
    final detail = parseJiraIssueDetail({
      'key': 'ABC-1',
      'fields': {
        'summary': 'x',
        'status': {'id': '1', 'name': 'À faire'},
        'timetracking': {
          'originalEstimate': '1d',
          'timeSpent': '5h',
          'originalEstimateSeconds': 28800,
          'timeSpentSeconds': 18000,
        },
      },
    });
    expect(detail.originalEstimateSeconds, 28800);
    expect(detail.timeSpentSeconds, 18000);
    expect(detail.timeSpentSeconds > detail.originalEstimateSeconds, isFalse);
  });

  test('parse un worklog avec son identifiant', () {
    final log = parseJiraWorklog({
      'id': '10042',
      'author': {'displayName': 'Renaud'},
      'timeSpent': '1h 30m',
      'started': '2026-12-08T10:00:00.000+0100',
      'comment': {
        'type': 'doc',
        'content': [
          {
            'type': 'paragraph',
            'content': [
              {'type': 'text', 'text': 'Revue'},
            ],
          },
        ],
      },
    });
    expect(log.id, '10042');
    expect(log.author, 'Renaud');
    expect(log.timeSpent, '1h 30m');
    expect(log.comment, 'Revue');
  });

  test('formate une date de worklog Jira', () {
    final formatted = formatJiraStarted(DateTime(2026, 11, 26, 10, 5, 3, 40));
    expect(formatted, startsWith('2026-11-26T10:05:03.040'));
    expect(formatted, matches(RegExp(r'[+-]\d{4}$')));
  });

  test('conserve les colonnes repliées dans les réglages', () {
    final settings = JiraSettings.fromJson({
      'baseUrl': 'https://espace.atlassian.net',
      'email': 'a@b.c',
      'token': 'secret',
      'collapsedColumns': ['Terminé', ''],
    });
    expect(settings.collapsedColumns, ['Terminé']);
    expect(settings.toJson()['collapsedColumns'], ['Terminé']);
  });

  test('extrait le texte d’une description ADF', () {
    final text = adfToText({
      'type': 'doc',
      'content': [
        {
          'type': 'paragraph',
          'content': [
            {'type': 'text', 'text': 'Bonjour '},
            {'type': 'text', 'text': 'Jira'},
          ],
        },
      ],
    });
    expect(text.trim(), 'Bonjour Jira');
  });
}
