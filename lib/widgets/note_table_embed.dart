import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../l10n/app_strings.dart';
import '../services/note_table.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class NoteTableEmbed extends Embeddable {
  const NoteTableEmbed(Map<String, dynamic> data) : super('table', data);
}

class NoteTableEmbedBuilder extends EmbedBuilder {
  NoteTableEmbedBuilder({
    required this.onEditingChanged,
    required this.editorFocus,
  });

  final ValueChanged<bool> onEditingChanged;
  final FocusNode editorFocus;

  @override
  String get key => 'table';

  @override
  bool get expanded => true;

  @override
  Widget build(BuildContext context, EmbedContext embedContext) {
    final data =
        NoteTableData.fromEmbed(
          embedContext.node.value.data is Map
              ? embedContext.node.value.data
              : null,
        ) ??
        NoteTableData.empty();
    return _NoteTablePreview(
      data: data,
      node: embedContext.node,
      controller: embedContext.controller,
      readOnly: embedContext.readOnly,
      editorFocus: editorFocus,
      onEditingChanged: onEditingChanged,
    );
  }
}

class _NoteTablePreview extends StatelessWidget {
  const _NoteTablePreview({
    required this.data,
    required this.node,
    required this.controller,
    required this.readOnly,
    required this.editorFocus,
    required this.onEditingChanged,
  });

  final NoteTableData data;
  final Embed node;
  final QuillController controller;
  final bool readOnly;
  final FocusNode editorFocus;
  final ValueChanged<bool> onEditingChanged;

  Future<void> _open(BuildContext context) async {
    if (readOnly) return;
    editorFocus.unfocus();
    onEditingChanged(true);
    final next = await showDialog<NoteTableData>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (context) => NoteTableEditorDialog(initial: data),
    );
    onEditingChanged(false);
    if (next == null || !context.mounted) return;
    if (node.parent == null) return;
    controller.skipRequestKeyboard = true;
    controller.replaceText(
      node.documentOffset,
      1,
      NoteTableEmbed(next.toEmbed()),
      null,
      ignoreFocus: true,
    );
  }

  void _delete() {
    if (readOnly || node.parent == null) return;
    controller.replaceText(
      node.documentOffset,
      1,
      '',
      TextSelection.collapsed(offset: node.documentOffset),
      ignoreFocus: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = data.columnCount;
    final headers = data.padded(data.headers);
    final rows = [for (final row in data.rows) data.padded(row)];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: readOnly ? null : () => _open(context),
              borderRadius: BorderRadius.circular(8),
              child: Table(
                border: TableBorder.all(color: AppColors.line, width: 1),
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: AppColors.bg2),
                    children: [
                      for (var col = 0; col < width; col++)
                        _previewCell(headers[col], header: true),
                    ],
                  ),
                  for (final row in rows)
                    TableRow(
                      children: [
                        for (var col = 0; col < width; col++)
                          _previewCell(row[col]),
                      ],
                    ),
                ],
              ),
            ),
          ),
          if (!readOnly)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      S.of(context).clickToEditTable,
                      style: AppText.outfit(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _delete,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: Text(
                      S.of(context).delete,
                      style: AppText.outfit(
                        fontSize: 12,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _previewCell(String value, {bool header = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Text(
        value.isEmpty ? ' ' : value,
        style: AppText.outfit(
          fontSize: 13,
          fontWeight: header ? FontWeight.w700 : FontWeight.w400,
          color: value.isEmpty ? AppColors.muted : AppColors.ink,
        ),
      ),
    );
  }
}

class NoteTableEditorDialog extends StatefulWidget {
  const NoteTableEditorDialog({super.key, required this.initial});

  final NoteTableData initial;

  @override
  State<NoteTableEditorDialog> createState() => _NoteTableEditorDialogState();
}

class _NoteTableEditorDialogState extends State<NoteTableEditorDialog> {
  late List<String> _headers;
  late List<List<String>> _rows;
  late List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _headers = widget.initial.padded(widget.initial.headers);
    _rows = [for (final row in widget.initial.rows) widget.initial.padded(row)];
    if (_rows.isEmpty) {
      _rows = [List.filled(_headers.length, '')];
    }
    _controllers = _makeControllers();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> _makeControllers() {
    return [
      for (final header in _headers) TextEditingController(text: header),
      for (final row in _rows)
        for (final cell in row) TextEditingController(text: cell),
    ];
  }

  NoteTableData _snapshot() {
    final width = _headers.length;
    return NoteTableData(
      id: widget.initial.id,
      headers: [for (var col = 0; col < width; col++) _controllers[col].text],
      rows: [
        for (var row = 0; row < _rows.length; row++)
          [
            for (var col = 0; col < width; col++)
              _controllers[(row + 1) * width + col].text,
          ],
      ],
    );
  }

  void _rebuildFrom(NoteTableData data) {
    for (final controller in _controllers) {
      controller.dispose();
    }
    setState(() {
      _headers = data.padded(data.headers);
      _rows = [for (final row in data.rows) data.padded(row)];
      _controllers = _makeControllers();
    });
  }

  void _addRow() {
    final current = _snapshot();
    _rebuildFrom(
      current.copyWith(
        rows: [...current.rows, List.filled(current.columnCount, '')],
      ),
    );
  }

  void _addColumn() {
    final current = _snapshot();
    _rebuildFrom(
      current.copyWith(
        headers: [
          ...current.headers,
          S.active.columnName(current.columnCount + 1),
        ],
        rows: [
          for (final row in current.rows) [...row, ''],
        ],
      ),
    );
  }

  void _removeRow() {
    if (_rows.length <= 1) return;
    final current = _snapshot();
    _rebuildFrom(
      current.copyWith(rows: current.rows.sublist(0, current.rows.length - 1)),
    );
  }

  void _removeColumn() {
    if (_headers.length <= 1) return;
    final current = _snapshot();
    _rebuildFrom(
      current.copyWith(
        headers: current.headers.sublist(0, current.headers.length - 1),
        rows: [
          for (final row in current.rows)
            row.isEmpty ? row : row.sublist(0, row.length - 1),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final width = _headers.length;
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(
        t.editTable,
        style: AppText.outfit(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Table(
                border: TableBorder.all(color: AppColors.line, width: 1),
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: AppColors.bg2),
                    children: [
                      for (var col = 0; col < width; col++)
                        _field(_controllers[col], header: true),
                    ],
                  ),
                  for (var row = 0; row < _rows.length; row++)
                    TableRow(
                      children: [
                        for (var col = 0; col < width; col++)
                          _field(_controllers[(row + 1) * width + col]),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: [
                  _mini(t.columnPlus, _addColumn),
                  _mini(t.rowPlus, _addRow),
                  if (_headers.length > 1) _mini(t.columnMinus, _removeColumn),
                  if (_rows.length > 1) _mini(t.rowMinus, _removeRow),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _snapshot()),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.accentInk,
          ),
          child: Text(t.save),
        ),
      ],
    );
  }

  Widget _field(TextEditingController controller, {bool header = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
            return KeyEventResult.ignored;
          }
          final sel = controller.selection;
          final atStart = sel.isCollapsed && sel.baseOffset <= 0;
          final atEnd =
              sel.isCollapsed && sel.baseOffset >= controller.text.length;
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft && atStart) {
            FocusScope.of(context).previousFocus();
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.backspace && atStart) {
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowRight && atEnd) {
            FocusScope.of(context).nextFocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: TextField(
          controller: controller,
          autofocus: header && controller == _controllers.first,
          maxLines: 1,
          textInputAction: TextInputAction.next,
          style: AppText.outfit(
            fontSize: 13,
            fontWeight: header ? FontWeight.w700 : FontWeight.w400,
            color: AppColors.ink,
          ),
          decoration: const InputDecoration(
            isDense: true,
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 8),
          ),
        ),
      ),
    );
  }

  Widget _mini(String label, VoidCallback onTap) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.muted,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(
        label,
        style: AppText.outfit(fontSize: 12, color: AppColors.muted),
      ),
    );
  }
}
