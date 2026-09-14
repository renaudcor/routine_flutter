import 'package:flutter/material.dart';

import '../models/jira_models.dart';
import '../services/jira_client.dart';
import '../services/jira_search.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class JiraIssueDetailDialog extends StatefulWidget {
  const JiraIssueDetailDialog({
    super.key,
    required this.settings,
    required this.client,
    required this.issue,
  });

  final JiraSettings settings;
  final JiraClient client;
  final JiraIssue issue;

  @override
  State<JiraIssueDetailDialog> createState() => _JiraIssueDetailDialogState();
}

class _JiraIssueDetailDialogState extends State<JiraIssueDetailDialog> {
  JiraIssueDetail? _detail;
  String? _error;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final detail = await widget.client.fetchIssue(widget.settings, widget.issue.key);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e'.replaceFirst('Bad state: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final issue = _detail?.issue ?? widget.issue;
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(issue.key, style: AppText.mono(fontSize: 13, color: AppColors.accent)),
          const SizedBox(height: 4),
          Text(issue.summary, style: AppText.display(fontSize: 22, color: AppColors.ink)),
        ],
      ),
      content: SizedBox(
        width: 560,
        child: _loading
            ? const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
              )
            : _error != null
                ? Text(_error!, style: const TextStyle(color: AppColors.danger))
                : _DetailBody(detail: _detail!),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer', style: TextStyle(color: AppColors.ink)),
        ),
      ],
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail});

  final JiraIssueDetail detail;

  @override
  Widget build(BuildContext context) {
    final issue = detail.issue;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 520),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(label: issue.status),
                if (issue.priority.isNotEmpty) _Chip(label: 'Priorité ${issue.priority}'),
                if (issue.type.isNotEmpty) _Chip(label: issue.type),
                if (detail.assignee.isNotEmpty) _Chip(label: detail.assignee),
                if (detail.parentKey.isNotEmpty) _Chip(label: 'Parent ${detail.parentKey}'),
              ],
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Description',
              child: Text(
                detail.description.isEmpty ? 'Pas de description.' : detail.description,
                style: AppText.outfit(
                  fontSize: 14,
                  color: detail.description.isEmpty ? AppColors.muted : AppColors.ink,
                  height: 1.45,
                ),
              ),
            ),
            _Section(
              title: 'Temps',
              child: Text(
                [
                  if (detail.originalEstimate.isNotEmpty) 'Estimé ${detail.originalEstimate}',
                  if (detail.timeSpent.isNotEmpty) 'passé ${detail.timeSpent}',
                  if (detail.remainingEstimate.isNotEmpty) 'reste ${detail.remainingEstimate}',
                ].isEmpty
                    ? 'Aucun temps saisi.'
                    : [
                        if (detail.originalEstimate.isNotEmpty) 'Estimé ${detail.originalEstimate}',
                        if (detail.timeSpent.isNotEmpty) 'passé ${detail.timeSpent}',
                        if (detail.remainingEstimate.isNotEmpty) 'reste ${detail.remainingEstimate}',
                      ].join(' · '),
                style: AppText.outfit(fontSize: 14, color: AppColors.ink),
              ),
            ),
            if (detail.worklogs.isNotEmpty)
              _Section(
                title: 'Journal de temps',
                child: Column(
                  children: [
                    for (final log in detail.worklogs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 64,
                              child: Text(
                                log.timeSpent,
                                style: AppText.mono(fontSize: 12, color: AppColors.accent),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                [
                                  log.author,
                                  if (log.started.isNotEmpty) formatJiraDate(log.started),
                                  if (log.comment.isNotEmpty) log.comment,
                                ].join(' — '),
                                style: AppText.outfit(fontSize: 13, color: AppColors.ink, height: 1.35),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            if (detail.labels.isNotEmpty)
              _Section(
                title: 'Labels',
                child: Text(detail.labels.join(' · '), style: AppText.outfit(fontSize: 14, color: AppColors.ink)),
              ),
            if (detail.reporter.isNotEmpty || detail.updated.isNotEmpty)
              _Section(
                title: 'Suivi',
                child: Text(
                  [
                    if (detail.reporter.isNotEmpty) 'Rapporté par ${detail.reporter}',
                    if (detail.created.isNotEmpty) 'créé ${formatJiraDate(detail.created)}',
                    if (detail.updated.isNotEmpty) 'modifié ${formatJiraDate(detail.updated)}',
                  ].join(' · '),
                  style: AppText.outfit(fontSize: 13, color: AppColors.muted),
                ),
              ),
            if (detail.comments.isNotEmpty)
              _Section(
                title: 'Derniers commentaires',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final comment in detail.comments) ...[
                      Text(
                        '${comment.author} · ${formatJiraDate(comment.created)}',
                        style: AppText.outfit(fontSize: 12, color: AppColors.muted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        comment.body.isEmpty ? '(vide)' : comment.body,
                        style: AppText.outfit(fontSize: 13, color: AppColors.ink, height: 1.35),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: AppText.outfit(fontSize: 11, letterSpacing: 1.4, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(label, style: AppText.outfit(fontSize: 12, color: AppColors.ink)),
    );
  }
}
