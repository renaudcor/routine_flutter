import 'package:flutter/material.dart';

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
  const JiraScreen({
    super.key,
    required this.store,
    required this.client,
  });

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
      token: useSavedToken && _token.text.trim().isEmpty ? _saved.token : _token.text,
      boardId: _saved.boardId,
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
    final next = _saved.copyWith(boardId: boardId, clearBoardId: boardId == null);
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
      final snapshot = await widget.client.fetchBoard(_settings(useSavedToken: useSavedToken));
      if (!mounted) return;
      var saved = _saved;
      if (snapshot.selectedBoardId != null && snapshot.selectedBoardId != saved.boardId) {
        saved = saved.copyWith(boardId: snapshot.selectedBoardId);
        await widget.store.write(saved);
      }
      if (!mounted) return;
      setState(() {
        _saved = saved;
        _snapshot = snapshot;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _clean(e);
      });
    }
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_clean(e))));
    }
  }

  String _clean(Object e) => '$e'.replaceFirst('Bad state: ', '').replaceFirst('StateError: ', '');

  @override
  Widget build(BuildContext context) {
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'JIRA',
                              style: AppText.outfit(
                                fontSize: 11,
                                letterSpacing: 1.8,
                                color: AppColors.muted,
                              ),
                            ),
                            Text(
                              'Board assigné',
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
                        onPressed: _loading ? null : () => _refresh(useSavedToken: true),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.accentInk,
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('Actualiser'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ConnectionCard(
                    url: _url,
                    email: _email,
                    token: _token,
                    hasSavedToken: _saved.token.isNotEmpty,
                    boards: _snapshot.boards,
                    boardId: _snapshot.selectedBoardId ?? _saved.boardId,
                    onBoardChanged: _selectBoard,
                    onSubmit: _saveAndFetch,
                  ),
                  const SizedBox(height: 16),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
                    ),
                  Expanded(
                    child: !_loadedOnce || _loading
                        ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                        : _snapshot.issues.isEmpty
                            ? Center(
                                child: Text(
                                  _saved.isComplete
                                      ? 'Aucun ticket ouvert assigné sur ce board.'
                                      : 'Enregistre tes identifiants pour charger le board.',
                                  style: const TextStyle(color: AppColors.muted),
                                ),
                              )
                            : ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  for (final name in columnOrder)
                                    _BoardColumn(
                                      title: name,
                                      issues: grouped[name] ?? const [],
                                      column: _snapshot.columns.where((c) => c.name == name).firstOrNull,
                                      onOpen: _openIssue,
                                      onDrop: _dropOnColumn,
                                    ),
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
    required this.onOpen,
    required this.onDrop,
  });

  final String title;
  final List<JiraIssue> issues;
  final JiraColumn? column;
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
        return Container(
          width: 268,
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: candidate.isNotEmpty ? AppColors.accent : AppColors.line,
              width: candidate.isNotEmpty ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$title (${issues.length})',
                style: AppText.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.separated(
                  itemCount: issues.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final issue = issues[i];
                    return Draggable<String>(
                      data: issue.key,
                      feedback: Material(
                        color: Colors.transparent,
                        child: Opacity(
                          opacity: 0.92,
                          child: JiraIssueCard(issue: issue, onTap: () {}),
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
      },
    );
  }
}

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard({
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Glisse une carte vers une colonne pour changer son statut Jira.',
            style: AppText.outfit(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: DoubleOutlineFocus(
                  child: TextField(
                    controller: url,
                    style: const TextStyle(color: AppColors.ink),
                    decoration: _field('URL', 'https://tonespace.atlassian.net'),
                  ),
                ),
              ),
              SizedBox(
                width: 220,
                child: DoubleOutlineFocus(
                  child: TextField(
                    controller: email,
                    style: const TextStyle(color: AppColors.ink),
                    decoration: _field('E-mail Atlassian', 'toi@societe.com'),
                  ),
                ),
              ),
              SizedBox(
                width: 220,
                child: DoubleOutlineFocus(
                  child: TextField(
                    controller: token,
                    obscureText: true,
                    style: const TextStyle(color: AppColors.ink),
                    decoration: _field(
                      'Jeton API',
                      hasSavedToken ? 'Laisser vide pour garder le jeton' : 'Jeton API',
                    ),
                    onSubmitted: (_) => onSubmit(),
                  ),
                ),
              ),
              if (boards.isNotEmpty)
                SizedBox(
                  width: 260,
                  child: InputDecorator(
                    decoration: _field('Board', ''),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: boards.any((b) => b.id == boardId) ? boardId : boards.first.id,
                        isExpanded: true,
                        dropdownColor: AppColors.card,
                        style: const TextStyle(color: AppColors.ink),
                        items: [
                          for (final board in boards)
                            DropdownMenuItem(value: board.id, child: Text(board.name)),
                        ],
                        onChanged: onBoardChanged,
                      ),
                    ),
                  ),
                ),
              FilledButton(
                onPressed: onSubmit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.accentInk,
                  shape: const StadiumBorder(),
                ),
                child: const Text('Enregistrer'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _field(String label, String hint) {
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
}
