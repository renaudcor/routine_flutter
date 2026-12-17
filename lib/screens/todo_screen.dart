import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/todo_item.dart';
import '../services/todo_rules.dart';
import '../services/todo_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key, required this.store});

  final TodoStore store;

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  TodoList _list = TodoList();
  String? _error;
  String? _editingId;
  final _composer = TextEditingController();
  final _composerFocus = FocusNode();
  final _edit = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _composer.dispose();
    _composerFocus.dispose();
    _edit.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await widget.store.read();
      if (!mounted) return;
      setState(() {
        _list = list;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    }
  }

  Future<void> _persist() async {
    try {
      await widget.store.write(_list);
      if (mounted) setState(() => _error = null);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _add() async {
    final title = _composer.text.trim();
    if (title.isEmpty) return;
    try {
      final item = TodoRules.sanitize(
        TodoItem(id: '', title: title, created: DateTime.now()),
      );
      setState(() {
        _list.items.insert(0, item);
        _composer.clear();
      });
      _composerFocus.requestFocus();
      await _persist();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _toggle(TodoItem item) async {
    final index = _list.items.indexWhere((e) => e.id == item.id);
    if (index < 0) return;
    setState(() {
      _list.items[index] = item.copyWith(done: !item.done);
    });
    await _persist();
  }

  Future<void> _delete(TodoItem item) async {
    setState(() {
      _list.items.removeWhere((e) => e.id == item.id);
      if (_editingId == item.id) _editingId = null;
    });
    await _persist();
  }

  Future<void> _commitEdit() async {
    final id = _editingId;
    if (id == null) return;
    final index = _list.items.indexWhere((e) => e.id == id);
    if (index < 0) {
      setState(() => _editingId = null);
      return;
    }
    final title = _edit.text.trim();
    if (title.isEmpty) {
      setState(() => _editingId = null);
      return;
    }
    setState(() {
      _list.items[index] = _list.items[index].copyWith(title: title);
      _editingId = null;
    });
    await _persist();
  }

  Future<void> _clearDone() async {
    if (_list.items.every((item) => !item.done)) return;
    setState(() {
      _list.items.removeWhere((item) => item.done);
      if (_editingId != null &&
          _list.items.every((item) => item.id != _editingId)) {
        _editingId = null;
      }
    });
    await _persist();
  }

  void _startEdit(TodoItem item) {
    setState(() {
      _editingId = item.id;
      _edit.text = item.title;
    });
  }

  int get _openCount => _list.items.where((item) => !item.done).length;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.listKicker,
                          style: AppText.outfit(
                            fontSize: 11,
                            letterSpacing: 1.8,
                            color: AppColors.muted,
                          ),
                        ),
                        Text(
                          'ToDo',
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
                  Text(
                    _openCount == 0
                        ? t.nothingPending
                        : t.pendingCount(_openCount),
                    style: AppText.outfit(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: _list.items.any((item) => item.done)
                        ? _clearDone
                        : null,
                    child: Text(
                      t.clearChecked,
                      style: AppText.outfit(
                        color: _list.items.any((item) => item.done)
                            ? AppColors.danger
                            : AppColors.muted.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.card.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.add_task_rounded,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _composer,
                          focusNode: _composerFocus,
                          style: AppText.outfit(
                            fontSize: 16,
                            color: AppColors.ink,
                          ),
                          decoration: InputDecoration(
                            hintText: t.newTaskHint,
                            hintStyle: AppText.outfit(color: AppColors.muted),
                            border: InputBorder.none,
                          ),
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _add(),
                        ),
                      ),
                      FilledButton(
                        onPressed: _add,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.accentInk,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(t.add),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    style: AppText.outfit(color: AppColors.danger),
                  ),
                ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.card.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: _list.items.isEmpty
                      ? Center(
                          child: Text(
                            t.noTaskYet,
                            textAlign: TextAlign.center,
                            style: AppText.outfit(
                              color: AppColors.muted,
                              height: 1.4,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _list.items.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, color: AppColors.line),
                          itemBuilder: (context, index) {
                            final item = _list.items[index];
                            final editing = item.id == _editingId;
                            return Material(
                              color: Colors.transparent,
                              child: ListTile(
                                leading: Checkbox(
                                  value: item.done,
                                  activeColor: AppColors.accent,
                                  checkColor: AppColors.accentInk,
                                  side: const BorderSide(
                                    color: AppColors.muted,
                                  ),
                                  onChanged: (_) => _toggle(item),
                                ),
                                title: editing
                                    ? TextField(
                                        controller: _edit,
                                        autofocus: true,
                                        style: AppText.outfit(
                                          fontSize: 16,
                                          color: AppColors.ink,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          border: InputBorder.none,
                                        ),
                                        onSubmitted: (_) => _commitEdit(),
                                        onTapOutside: (_) => _commitEdit(),
                                      )
                                    : Text(
                                        item.title,
                                        style:
                                            AppText.outfit(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: item.done
                                                  ? AppColors.muted
                                                  : AppColors.ink,
                                            ).copyWith(
                                              decoration: item.done
                                                  ? TextDecoration.lineThrough
                                                  : TextDecoration.none,
                                              decorationColor: AppColors.accent,
                                            ),
                                      ),
                                onTap: editing ? null : () => _toggle(item),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: t.rename,
                                      onPressed: () => editing
                                          ? _commitEdit()
                                          : _startEdit(item),
                                      icon: Icon(
                                        editing
                                            ? Icons.check
                                            : Icons.edit_outlined,
                                        size: 18,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: t.delete,
                                      onPressed: () => _delete(item),
                                      icon: const Icon(
                                        Icons.close,
                                        size: 18,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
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
