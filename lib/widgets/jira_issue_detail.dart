import 'package:flutter/material.dart';

import '../models/jira_models.dart';
import '../services/jira_client.dart';
import '../services/jira_search.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'double_outline.dart';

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
  late final TextEditingController _duration;
  late final TextEditingController _comment;
  late final TextEditingController _remaining;
  JiraIssueDetail? _detail;
  String? _error;
  String? _logError;
  var _loading = true;
  var _logging = false;

  @override
  void initState() {
    super.initState();
    _duration = TextEditingController();
    _comment = TextEditingController();
    _remaining = TextEditingController();
    _load(initial: true);
  }

  @override
  void dispose() {
    _duration.dispose();
    _comment.dispose();
    _remaining.dispose();
    super.dispose();
  }

  Future<void> _load({bool initial = false}) async {
    if (initial) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final detail = await widget.client.fetchIssue(
        widget.settings,
        widget.issue.key,
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e'.replaceFirst('Bad state: ', '');
      });
    }
  }

  Future<void> _logTime() async {
    if (_logging) return;
    setState(() => _logError = null);
    if (!isJiraDuration(_duration.text)) {
      setState(
        () => _logError = 'Indique une durée Jira, par exemple 15m ou 1h 30m.',
      );
      return;
    }
    setState(() => _logging = true);
    try {
      await widget.client.addWorklog(
        settings: widget.settings,
        issueKey: widget.issue.key,
        timeSpent: _duration.text,
        comment: _comment.text,
        remainingEstimate: _remaining.text,
      );
      if (!mounted) return;
      _duration.clear();
      _comment.clear();
      _remaining.clear();
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _logError = '$e'
            .replaceFirst('Bad state: ', '')
            .replaceFirst('StateError: ', ''),
      );
    } finally {
      if (mounted) setState(() => _logging = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final issue = _detail?.issue ?? widget.issue;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.line),
      ),
      child: SizedBox(
        width: 720,
        height: maxHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TicketHeader(issue: issue, detail: _detail),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accent,
                        ),
                      )
                    : _error != null
                    ? Center(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: AppColors.danger),
                        ),
                      )
                    : SingleChildScrollView(
                        child: _DetailBody(
                          detail: _detail!,
                          duration: _duration,
                          comment: _comment,
                          remaining: _remaining,
                          logging: _logging,
                          logError: _logError,
                          onPreset: (value) =>
                              setState(() => _duration.text = value),
                          onSubmit: _logTime,
                        ),
                      ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Fermer',
                    style: TextStyle(color: AppColors.ink),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketHeader extends StatelessWidget {
  const _TicketHeader({required this.issue, required this.detail});

  final JiraIssue issue;
  final JiraIssueDetail? detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.bg.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            issue.key,
            style: AppText.mono(fontSize: 13, color: AppColors.accent),
          ),
          const SizedBox(height: 6),
          Text(
            issue.summary,
            style: AppText.display(
              fontSize: 22,
              color: AppColors.ink,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(label: issue.status),
              if (issue.priority.isNotEmpty) _Chip(label: issue.priority),
              if (issue.type.isNotEmpty) _Chip(label: issue.type),
              if (detail != null && detail!.assignee.isNotEmpty)
                _Chip(label: detail!.assignee),
              if (detail != null && detail!.parentKey.isNotEmpty)
                _Chip(label: 'Parent ${detail!.parentKey}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.detail,
    required this.duration,
    required this.comment,
    required this.remaining,
    required this.logging,
    required this.logError,
    required this.onPreset,
    required this.onSubmit,
  });

  final JiraIssueDetail detail;
  final TextEditingController duration;
  final TextEditingController comment;
  final TextEditingController remaining;
  final bool logging;
  final String? logError;
  final ValueChanged<String> onPreset;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Panel(
          title: 'Description',
          child: Text(
            detail.description.isEmpty
                ? 'Pas de description.'
                : detail.description,
            style: AppText.outfit(
              fontSize: 14,
              color: detail.description.isEmpty
                  ? AppColors.muted
                  : AppColors.ink,
              height: 1.5,
            ),
          ),
        ),
        _Panel(
          title: 'Temps',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _StatBox(
                      label: 'Estimé',
                      value: _orDash(detail.originalEstimate),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatBox(
                      label: 'Passé',
                      value: _orDash(detail.timeSpent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatBox(
                      label: 'Reste',
                      value: _orDash(detail.remainingEstimate),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Logger du temps',
                style: AppText.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Durée au format Jira : 15m, 1h, 1h 30m, 1j…',
                style: AppText.outfit(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in const ['15m', '30m', '1h', '2h', '4h', '1j'])
                    ActionChip(
                      label: Text(preset),
                      onPressed: () => onPreset(preset),
                      backgroundColor: AppColors.bg,
                      side: const BorderSide(color: AppColors.line),
                      labelStyle: AppText.outfit(
                        fontSize: 12,
                        color: AppColors.ink,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DoubleOutlineFocus(
                      child: TextField(
                        controller: duration,
                        style: const TextStyle(color: AppColors.ink),
                        decoration: jiraDetailFieldDecoration(
                          'Durée',
                          '1h 30m',
                        ),
                        onSubmitted: (_) => onSubmit(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DoubleOutlineFocus(
                      child: TextField(
                        controller: remaining,
                        style: const TextStyle(color: AppColors.ink),
                        decoration: jiraDetailFieldDecoration(
                          'Nouveau reste',
                          'optionnel',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DoubleOutlineFocus(
                child: TextField(
                  controller: comment,
                  minLines: 2,
                  maxLines: 4,
                  style: const TextStyle(color: AppColors.ink),
                  decoration: jiraDetailFieldDecoration(
                    'Commentaire',
                    'Ce que tu as fait',
                  ),
                ),
              ),
              if (logError != null) ...[
                const SizedBox(height: 8),
                Text(
                  logError!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 13),
                ),
              ],
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: logging ? null : onSubmit,
                  icon: logging
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accentInk,
                          ),
                        )
                      : const Icon(Icons.timer_outlined, size: 18),
                  label: Text(logging ? 'Envoi…' : 'Enregistrer le temps'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.accentInk,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
              if (detail.worklogs.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Divider(color: AppColors.line, height: 1),
                const SizedBox(height: 12),
                Text(
                  'Journal',
                  style: AppText.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                for (final log in detail.worklogs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      decoration: BoxDecoration(
                        color: AppColors.bg.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 72,
                            child: Text(
                              log.timeSpent,
                              style: AppText.mono(
                                fontSize: 12,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  [
                                    log.author,
                                    if (log.started.isNotEmpty)
                                      formatJiraDate(log.started),
                                  ].join(' · '),
                                  style: AppText.outfit(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                                if (log.comment.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    log.comment,
                                    style: AppText.outfit(
                                      fontSize: 13,
                                      color: AppColors.ink,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (detail.comments.isNotEmpty)
          _Panel(
            title: 'Commentaires',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final comment in detail.comments) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: AppColors.bg.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${comment.author} · ${formatJiraDate(comment.created)}',
                          style: AppText.outfit(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          comment.body.isEmpty ? '(vide)' : comment.body,
                          style: AppText.outfit(
                            fontSize: 13,
                            color: AppColors.ink,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (detail.labels.isNotEmpty ||
            detail.reporter.isNotEmpty ||
            detail.updated.isNotEmpty)
          _Panel(
            title: 'Suivi',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (detail.labels.isNotEmpty) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final label in detail.labels) _Chip(label: label),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  [
                    if (detail.reporter.isNotEmpty)
                      'Rapporté par ${detail.reporter}',
                    if (detail.created.isNotEmpty)
                      'créé ${formatJiraDate(detail.created)}',
                    if (detail.updated.isNotEmpty)
                      'modifié ${formatJiraDate(detail.updated)}',
                  ].join('\n'),
                  style: AppText.outfit(
                    fontSize: 13,
                    color: AppColors.muted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  String _orDash(String value) => value.isEmpty ? '—' : value;
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: AppText.outfit(
                fontSize: 11,
                letterSpacing: 1.4,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bg.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: AppText.outfit(
              fontSize: 10,
              letterSpacing: 1.1,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: AppText.mono(fontSize: 14, color: AppColors.ink)),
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
      child: Text(
        label,
        style: AppText.outfit(fontSize: 12, color: AppColors.ink),
      ),
    );
  }
}

InputDecoration jiraDetailFieldDecoration(String label, String hint) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(color: AppColors.muted),
    hintStyle: const TextStyle(color: AppColors.muted),
    filled: true,
    fillColor: AppColors.bg,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.line),
    ),
  );
}
