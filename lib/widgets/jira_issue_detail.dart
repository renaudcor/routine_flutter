import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/jira_models.dart';
import '../services/jira_client.dart';
import '../services/jira_search.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'double_outline.dart';
import 'jira_log_motion.dart';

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
  JiraWorklog? _editing;
  String? _error;
  String? _logError;
  var _loading = true;
  var _logging = false;
  var _burstId = 0;
  var _burstLabel = '';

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
      setState(() => _logError = S.of(context).badDuration);
      return;
    }
    final editing = _editing;
    final logged = _duration.text.trim();
    setState(() => _logging = true);
    try {
      if (editing != null) {
        await widget.client.updateWorklog(
          settings: widget.settings,
          issueKey: widget.issue.key,
          worklogId: editing.id,
          timeSpent: logged,
          comment: _comment.text,
        );
      } else {
        await widget.client.addWorklog(
          settings: widget.settings,
          issueKey: widget.issue.key,
          timeSpent: logged,
          comment: _comment.text,
          remainingEstimate: _remaining.text,
        );
      }
      if (!mounted) return;
      _duration.clear();
      _comment.clear();
      _remaining.clear();
      setState(() {
        _editing = null;
        _burstLabel = editing == null ? '+$logged' : logged;
        _burstId++;
      });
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

  void _startEdit(JiraWorklog log) {
    setState(() {
      _editing = log;
      _duration.text = log.timeSpent;
      _comment.text = log.comment;
      _logError = null;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editing = null;
      _duration.clear();
      _comment.clear();
      _remaining.clear();
      _logError = null;
    });
  }

  Future<void> _deleteWorklog(JiraWorklog log) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(
          S.of(context).deleteEntry,
          style: AppText.outfit(
            color: AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          '${log.timeSpent}${log.comment.isEmpty ? '' : ' — ${log.comment}'}',
          style: AppText.outfit(color: AppColors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: Text(S.of(context).delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _logging = true);
    try {
      await widget.client.deleteWorklog(
        settings: widget.settings,
        issueKey: widget.issue.key,
        worklogId: log.id,
      );
      if (!mounted) return;
      if (_editing?.id == log.id) _cancelEdit();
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: 720,
          height: maxHeight,
          child: Stack(
            children: [
              Padding(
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
                                editing: _editing,
                                onPreset: (value) =>
                                    setState(() => _duration.text = value),
                                onSubmit: _logTime,
                                onEdit: _startEdit,
                                onCancelEdit: _cancelEdit,
                                onDelete: _deleteWorklog,
                              ),
                            ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          S.of(context).close,
                          style: const TextStyle(color: AppColors.ink),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              JiraLogMotionOverlay(burstId: _burstId, label: _burstLabel),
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
                _Chip(label: S.of(context).parentOf(detail!.parentKey)),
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
    required this.editing,
    required this.onPreset,
    required this.onSubmit,
    required this.onEdit,
    required this.onCancelEdit,
    required this.onDelete,
  });

  final JiraIssueDetail detail;
  final TextEditingController duration;
  final TextEditingController comment;
  final TextEditingController remaining;
  final bool logging;
  final String? logError;
  final JiraWorklog? editing;
  final ValueChanged<String> onPreset;
  final VoidCallback onSubmit;
  final ValueChanged<JiraWorklog> onEdit;
  final VoidCallback onCancelEdit;
  final ValueChanged<JiraWorklog> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Panel(
          title: S.of(context).description,
          child: Text(
            detail.description.isEmpty
                ? S.of(context).noDescription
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
          title: S.of(context).time,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _StatBox(
                      label: S.of(context).estimated,
                      value: _orDash(detail.originalEstimate),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatBox(
                      label: S.of(context).spent,
                      value: _orDash(detail.timeSpent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatBox(
                      label: S.of(context).remaining,
                      value: _orDash(detail.remainingEstimate),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _TimeProgress(
                spentSeconds: detail.timeSpentSeconds,
                originalSeconds: detail.originalEstimateSeconds,
                spentLabel: detail.timeSpent,
                originalLabel: detail.originalEstimate,
              ),
              const SizedBox(height: 16),
              Text(
                editing == null
                    ? S.of(context).logTime
                    : S.of(context).editEntry,
                style: AppText.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                S.of(context).durationHelp,
                style: AppText.outfit(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in const [
                    '15m',
                    '30m',
                    '1h',
                    '2h',
                    '4h',
                    '1j',
                  ])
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
                          S.of(context).duration,
                          '1h 30m',
                        ),
                        onSubmitted: (_) => onSubmit(),
                      ),
                    ),
                  ),
                  if (editing == null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: DoubleOutlineFocus(
                        child: TextField(
                          controller: remaining,
                          style: const TextStyle(color: AppColors.ink),
                          decoration: jiraDetailFieldDecoration(
                            S.of(context).newRemaining,
                            'optionnel',
                          ),
                        ),
                      ),
                    ),
                  ],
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
                    S.of(context).comment,
                    S.of(context).whatYouDid,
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
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (editing != null)
                      TextButton(
                        onPressed: logging ? null : onCancelEdit,
                        child: Text(
                          S.of(context).cancel,
                          style: const TextStyle(color: AppColors.ink),
                        ),
                      ),
                    FilledButton.icon(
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
                          : Icon(
                              editing == null
                                  ? Icons.timer_outlined
                                  : Icons.save_outlined,
                              size: 18,
                            ),
                      label: Text(
                        logging
                            ? S.of(context).sending
                            : editing == null
                            ? S.of(context).saveTime
                            : S.of(context).updateEntry,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.accentInk,
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              if (detail.worklogs.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Divider(color: AppColors.line, height: 1),
                const SizedBox(height: 12),
                Text(
                  S.of(context).worklog,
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
                      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                      decoration: BoxDecoration(
                        color: AppColors.bg.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: editing?.id == log.id
                              ? AppColors.accent
                              : AppColors.line,
                        ),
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
                          if (log.id.isNotEmpty) ...[
                            IconButton(
                              tooltip: S.of(context).edit,
                              visualDensity: VisualDensity.compact,
                              onPressed: logging ? null : () => onEdit(log),
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: AppColors.muted,
                              ),
                            ),
                            IconButton(
                              tooltip: S.of(context).delete,
                              visualDensity: VisualDensity.compact,
                              onPressed: logging ? null : () => onDelete(log),
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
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
            title: S.of(context).comments,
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
                          comment.body.isEmpty
                              ? S.of(context).empty
                              : comment.body,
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
            title: S.of(context).tracking,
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
                      S.of(context).reportedBy(detail.reporter),
                    if (detail.created.isNotEmpty)
                      S.of(context).createdOn(formatJiraDate(detail.created)),
                    if (detail.updated.isNotEmpty)
                      S.of(context).modifiedOn(formatJiraDate(detail.updated)),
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

class _TimeProgress extends StatefulWidget {
  const _TimeProgress({
    required this.spentSeconds,
    required this.originalSeconds,
    required this.spentLabel,
    required this.originalLabel,
  });

  final int spentSeconds;
  final int originalSeconds;
  final String spentLabel;
  final String originalLabel;

  @override
  State<_TimeProgress> createState() => _TimeProgressState();
}

class _TimeProgressState extends State<_TimeProgress> {
  var _fromSpent = 0;

  @override
  void didUpdateWidget(covariant _TimeProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spentSeconds != widget.spentSeconds) {
      _fromSpent = oldWidget.spentSeconds;
    }
  }

  @override
  Widget build(BuildContext context) {
    final original = widget.originalSeconds;
    final over = original > 0 && widget.spentSeconds > original;
    final scale = original > 0
        ? (over ? widget.spentSeconds : original)
        : (widget.spentSeconds == 0 ? 1 : widget.spentSeconds);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(
            begin: _fromSpent.toDouble(),
            end: widget.spentSeconds.toDouble(),
          ),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, spent, _) {
            final overflow = original > 0
                ? (spent - original).clamp(0, double.infinity)
                : 0.0;
            final within = original > 0
                ? spent.clamp(0, original.toDouble())
                : spent;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 12,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        return Stack(
                          children: [
                            ColoredBox(
                              color: AppColors.bg,
                              child: SizedBox(width: w, height: 12),
                            ),
                            if (original > 0)
                              Positioned(
                                left: 0,
                                width: (original / scale) * w,
                                height: 12,
                                child: ColoredBox(
                                  color: AppColors.line.withValues(alpha: 0.85),
                                ),
                              ),
                            Positioned(
                              left: 0,
                              width: (within / scale) * w,
                              height: 12,
                              child: const ColoredBox(color: AppColors.accent),
                            ),
                            if (overflow > 0)
                              Positioned(
                                left: (original / scale) * w,
                                width: (overflow / scale) * w,
                                height: 12,
                                child: const ColoredBox(
                                  color: AppColors.danger,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _caption(
                    spent: spent.round(),
                    original: original,
                    over: original > 0 && spent > original,
                  ),
                  style: AppText.outfit(
                    fontSize: 12,
                    color: original > 0 && spent > original
                        ? AppColors.danger
                        : AppColors.muted,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  String _caption({
    required int spent,
    required int original,
    required bool over,
  }) {
    final spentText = widget.spentLabel.isNotEmpty
        ? widget.spentLabel
        : formatJiraSeconds(spent);
    if (original <= 0) {
      return spent <= 0 ? S.active.noEstimate : S.active.spentOnly(spentText);
    }
    final originalText = widget.originalLabel.isNotEmpty
        ? widget.originalLabel
        : formatJiraSeconds(original);
    if (over) {
      final extra = formatJiraSeconds(spent - original);
      return S.active.spentOverflow(spentText, originalText, extra);
    }
    return S.active.spentOf(spentText, originalText);
  }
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
