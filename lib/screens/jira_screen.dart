import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_strings.dart';
import '../models/jira_models.dart';
import '../services/jira_client.dart';
import '../services/jira_search.dart';
import '../services/jira_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/double_outline.dart';
import '../widgets/jira_issue_card.dart';
import '../widgets/jira_issue_detail.dart';

class JiraScreen extends StatefulWidget {
  const JiraScreen({super.key, required this.store, required this.client});

  final JiraStore store;
  final JiraClient client;

  @override
  State<JiraScreen> createState() => _JiraScreenState();
}

class _JiraScreenState extends State<JiraScreen> {
  late final TextEditingController _url;
  late final TextEditingController _email;
  late final TextEditingController _token;
  JiraSettings _saved = const JiraSettings();
  JiraBoardSnapshot _snapshot = const JiraBoardSnapshot(
    boards: [],
    selectedBoardId: null,
    columns: [],
    issues: [],
  );
  String? _error;
  var _loading = false;
  var _loadedOnce = false;
  var _connected = false;

  @override
  void initState() {
    super.initState();
    _url = TextEditingController();
    _email = TextEditingController();
    _token = TextEditingController();
    _boot();
  }

  @override
  void dispose() {
    _url.dispose();
    _email.dispose();
    _token.dispose();
    super.dispose();
  }

  JiraSettings _settings({required bool useSavedToken}) {
    return JiraSettings(
      baseUrl: _url.text,
      email: _email.text,
      token: useSavedToken && _token.text.trim().isEmpty
          ? _saved.token
          : _token.text,
      boardId: _saved.boardId,
      collapsedColumns: _saved.collapsedColumns,
    );
  }

  Future<void> _boot() async {
    final saved = await widget.store.read();
    if (!mounted) return;
    setState(() {
      _saved = saved;
      _url.text = saved.baseUrl;
      _email.text = saved.email;
      _loadedOnce = true;
    });
    if (saved.isComplete) {
      await _refresh(useSavedToken: true);
    }
  }

  Future<void> _saveAndFetch() async {
    final next = _settings(useSavedToken: true);
    try {
      await widget.store.write(next);
      if (!mounted) return;
      setState(() => _saved = next);
      _token.clear();
      await _refresh(useSavedToken: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = _clean(e));
    }
  }

  Future<void> _selectBoard(int? boardId) async {
    final next = _saved.copyWith(
      boardId: boardId,
      clearBoardId: boardId == null,
    );
    await widget.store.write(next);
    if (!mounted) return;
    setState(() => _saved = next);
    await _refresh(useSavedToken: true);
  }

  Future<void> _refresh({required bool useSavedToken}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final snapshot = await widget.client.fetchBoard(
        _settings(useSavedToken: useSavedToken),
      );
      if (!mounted) return;
      var saved = _saved;
      if (snapshot.selectedBoardId != null &&
          snapshot.selectedBoardId != saved.boardId) {
        saved = saved.copyWith(boardId: snapshot.selectedBoardId);
        await widget.store.write(saved);
      }
      if (!mounted) return;
      setState(() {
        _saved = saved;
        _snapshot = snapshot;
        _loading = false;
        _connected = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _clean(e);
        if (_isAuthError(e)) _connected = false;
      });
    }
  }

  Future<void> _toggleColumn(String name) async {
    final collapsed = {..._saved.collapsedColumns};
    if (!collapsed.add(name)) collapsed.remove(name);
    final next = _saved.copyWith(collapsedColumns: collapsed.toList()..sort());
    await widget.store.write(next);
    if (!mounted) return;
    setState(() => _saved = next);
  }

  Future<void> _openIssue(JiraIssue issue) async {
    await showDialog<void>(
      context: context,
      builder: (_) => JiraIssueDetailDialog(
        settings: _settings(useSavedToken: true),
        client: widget.client,
        issue: issue,
      ),
    );
  }

  Future<void> _dropOnColumn(String key, JiraColumn column) async {
    final issue = _snapshot.issues.where((i) => i.key == key).firstOrNull;
    if (issue == null || column.containsStatus(issue.statusId)) return;
    try {
      final moved = await widget.client.moveToColumn(
        settings: _settings(useSavedToken: true),
        issue: issue,
        column: column,
      );
      if (!mounted) return;
      setState(() {
        _snapshot = JiraBoardSnapshot(
          boards: _snapshot.boards,
          selectedBoardId: _snapshot.selectedBoardId,
          columns: _snapshot.columns,
          issues: [
            for (final item in _snapshot.issues)
              if (item.key == moved.key) moved else item,
          ],
        );
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_clean(e))));
    }
  }

  String _clean(Object e) =>
      '$e'.replaceFirst('Bad state: ', '').replaceFirst('StateError: ', '');

  bool _isAuthError(Object e) {
    final text = _clean(e).toLowerCase();
    return text.contains('identifiant') ||
        text.contains('jeton') ||
        text.contains('credential') ||
        text.contains('token') ||
        text.contains('401') ||
        text.contains('403') ||
        text.contains('url');
  }

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final grouped = groupIssuesByColumn(_snapshot.columns, _snapshot.issues);
    final columnOrder = [
      ..._snapshot.columns.map((c) => c.name),
      if (grouped.containsKey('Autres')) 'Autres',
    ];
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: ColoredBox(color: AppColors.bg)),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.9, -1.1),
                  radius: 1.2,
                  colors: [Color(0xFF2A2418), Color(0x0014120E)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 24, 28),
              child: !_loadedOnce
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    )
                  : !_connected
                  ? _SetupPane(
                      url: _url,
                      email: _email,
                      token: _token,
                      hasSavedToken: _saved.token.isNotEmpty,
                      error: _error,
                      loading: _loading,
                      onSubmit: _saveAndFetch,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Jira',
                                    style: AppText.outfit(
                                      fontSize: 11,
                                      letterSpacing: 1.8,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  Text(
                                    t.assignedBoard,
                                    style: AppText.display(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.ink,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              onPressed: _loading
                                  ? null
                                  : () => _refresh(useSavedToken: true),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                foregroundColor: AppColors.accentInk,
                                shape: const StadiumBorder(),
                              ),
                              child: Text(t.refresh),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _SettingsSection(
                          url: _url,
                          email: _email,
                          token: _token,
                          hasSavedToken: _saved.token.isNotEmpty,
                          boards: _snapshot.boards,
                          boardId: _snapshot.selectedBoardId ?? _saved.boardId,
                          onBoardChanged: _selectBoard,
                          onSubmit: _saveAndFetch,
                        ),
                        const SizedBox(height: 12),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: AppColors.danger),
                            ),
                          ),
                        Expanded(
                          child: _loading
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.accent,
                                  ),
                                )
                              : _snapshot.issues.isEmpty
                              ? Center(
                                  child: Text(
                                    t.noIssues,
                                    style: const TextStyle(color: AppColors.muted),
                                  ),
                                )
                              : Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (
                                      var i = 0;
                                      i < columnOrder.length;
                                      i++
                                    ) ...[
                                      if (i > 0) const SizedBox(width: 12),
                                      if (_saved.collapsedColumns.contains(
                                        columnOrder[i],
                                      ))
                                        _BoardColumn(
                                          title: columnOrder[i] == 'Autres'
                                              ? t.others
                                              : columnOrder[i],
                                          issues:
                                              grouped[columnOrder[i]] ??
                                              const [],
                                          column: _snapshot.columns
                                              .where(
                                                (c) => c.name == columnOrder[i],
                                              )
                                              .firstOrNull,
                                          collapsed: true,
                                          onToggle: () =>
                                              _toggleColumn(columnOrder[i]),
                                          onOpen: _openIssue,
                                          onDrop: _dropOnColumn,
                                        )
                                      else
                                        Expanded(
                                          child: _BoardColumn(
                                            title: columnOrder[i] == 'Autres'
                                                ? t.others
                                                : columnOrder[i],
                                            issues:
                                                grouped[columnOrder[i]] ??
                                                const [],
                                            column: _snapshot.columns
                                                .where(
                                                  (c) =>
                                                      c.name == columnOrder[i],
                                                )
                                                .firstOrNull,
                                            collapsed: false,
                                            onToggle: () =>
                                                _toggleColumn(columnOrder[i]),
                                            onOpen: _openIssue,
                                            onDrop: _dropOnColumn,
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
      ),
    );
  }
}

class _BoardColumn extends StatelessWidget {
  const _BoardColumn({
    required this.title,
    required this.issues,
    required this.column,
    required this.collapsed,
    required this.onToggle,
    required this.onOpen,
    required this.onDrop,
  });

  final String title;
  final List<JiraIssue> issues;
  final JiraColumn? column;
  final bool collapsed;
  final VoidCallback onToggle;
  final ValueChanged<JiraIssue> onOpen;
  final void Function(String key, JiraColumn column) onDrop;

  @override
  Widget build(BuildContext context) {
    final target = column;
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) => target != null,
      onAcceptWithDetails: (details) {
        if (target != null) onDrop(details.data, target);
      },
      builder: (context, candidate, _) {
        final body = Container(
          width: collapsed ? 56 : null,
          padding: collapsed
              ? const EdgeInsets.fromLTRB(8, 12, 8, 12)
              : const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: candidate.isNotEmpty ? AppColors.accent : AppColors.line,
              width: candidate.isNotEmpty ? 2 : 1,
            ),
          ),
          child: collapsed
              ? InkWell(
                  onTap: onToggle,
                  borderRadius: BorderRadius.circular(14),
                  child: Column(
                    children: [
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.muted,
                        size: 20,
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: RotatedBox(
                          quarterTurns: 3,
                          child: Text(
                            '$title (${issues.length})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$title (${issues.length})',
                            style: AppText.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: S.of(context).collapseColumn,
                          onPressed: onToggle,
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(
                            Icons.chevron_left,
                            color: AppColors.muted,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: ListView.separated(
                        itemCount: issues.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final issue = issues[i];
                          return Draggable<String>(
                            data: issue.key,
                            feedback: Material(
                              color: Colors.transparent,
                              child: Opacity(
                                opacity: 0.92,
                                child: SizedBox(
                                  width: 240,
                                  child: JiraIssueCard(
                                    issue: issue,
                                    onTap: () {},
                                  ),
                                ),
                              ),
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.35,
                              child: JiraIssueCard(issue: issue, onTap: () {}),
                            ),
                            child: JiraIssueCard(
                              issue: issue,
                              onTap: () => onOpen(issue),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        );
        return body;
      },
    );
  }
}

class _SetupPane extends StatelessWidget {
  const _SetupPane({
    required this.url,
    required this.email,
    required this.token,
    required this.hasSavedToken,
    required this.error,
    required this.loading,
    required this.onSubmit,
  });

  final TextEditingController url;
  final TextEditingController email;
  final TextEditingController token;
  final bool hasSavedToken;
  final String? error;
  final bool loading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
            decoration: BoxDecoration(
              color: AppColors.card.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  S.of(context).jiraConnectTitle,
                  textAlign: TextAlign.center,
                  style: AppText.display(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  S.of(context).jiraConnectBody,
                  textAlign: TextAlign.center,
                  style: AppText.outfit(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: InkWell(
                    onTap: openJiraApiTokenPage,
                    child: Text(
                      S.of(context).createToken,
                      style:
                          AppText.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ).copyWith(
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.accent,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _ConnectionFields(
                  url: url,
                  email: email,
                  token: token,
                  hasSavedToken: hasSavedToken,
                  onSubmit: onSubmit,
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: loading ? null : onSubmit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.accentInk,
                    minimumSize: const Size.fromHeight(46),
                    shape: const StadiumBorder(),
                  ),
                  child: loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accentInk,
                          ),
                        )
                      : Text(S.of(context).connect),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.url,
    required this.email,
    required this.token,
    required this.hasSavedToken,
    required this.boards,
    required this.boardId,
    required this.onBoardChanged,
    required this.onSubmit,
  });

  final TextEditingController url;
  final TextEditingController email;
  final TextEditingController token;
  final bool hasSavedToken;
  final List<JiraBoard> boards;
  final int? boardId;
  final ValueChanged<int?> onBoardChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.card.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            iconColor: AppColors.muted,
            collapsedIconColor: AppColors.muted,
            title: Text(
              S.of(context).jiraSettings,
              style: AppText.outfit(
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            subtitle: Text(
              S.of(context).connectionAndBoard,
              style: AppText.outfit(fontSize: 12, color: AppColors.muted),
            ),
            children: [
              _ConnectionFields(
                url: url,
                email: email,
                token: token,
                hasSavedToken: hasSavedToken,
                onSubmit: onSubmit,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: openJiraApiTokenPage,
                  child: Text(
                    S.of(context).createToken,
                    style: AppText.outfit(fontSize: 12, color: AppColors.accent)
                        .copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.accent,
                        ),
                  ),
                ),
              ),
              if (boards.isNotEmpty) ...[
                const SizedBox(height: 12),
                InputDecorator(
                  decoration: jiraFieldDecoration(S.of(context).board, ''),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: boards.any((b) => b.id == boardId)
                          ? boardId
                          : boards.first.id,
                      isExpanded: true,
                      dropdownColor: AppColors.card,
                      style: const TextStyle(color: AppColors.ink),
                      items: [
                        for (final board in boards)
                          DropdownMenuItem(
                            value: board.id,
                            child: Text(board.name),
                          ),
                      ],
                      onChanged: onBoardChanged,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: onSubmit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.accentInk,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(S.of(context).save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectionFields extends StatelessWidget {
  const _ConnectionFields({
    required this.url,
    required this.email,
    required this.token,
    required this.hasSavedToken,
    required this.onSubmit,
  });

  final TextEditingController url;
  final TextEditingController email;
  final TextEditingController token;
  final bool hasSavedToken;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DoubleOutlineFocus(
          child: TextField(
            controller: url,
            style: const TextStyle(color: AppColors.ink),
            decoration: jiraFieldDecoration(
              'URL',
              'https://tonespace.atlassian.net',
            ),
          ),
        ),
        const SizedBox(height: 10),
        DoubleOutlineFocus(
          child: TextField(
            controller: email,
            style: const TextStyle(color: AppColors.ink),
            decoration: jiraFieldDecoration(
              S.of(context).atlassianEmail,
              'toi@societe.com',
            ),
          ),
        ),
        const SizedBox(height: 10),
        DoubleOutlineFocus(
          child: TextField(
            controller: token,
            obscureText: true,
            style: const TextStyle(color: AppColors.ink),
            decoration: jiraFieldDecoration(
              S.of(context).apiToken,
              hasSavedToken ? S.of(context).keepToken : S.of(context).apiToken,
            ),
            onSubmitted: (_) => onSubmit(),
          ),
        ),
      ],
    );
  }
}

InputDecoration jiraFieldDecoration(String label, String hint) {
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

Future<void> openJiraApiTokenPage() async {
  final uri = Uri.parse(jiraApiTokenUrl);
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
