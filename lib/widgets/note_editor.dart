import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../l10n/app_strings.dart';
import '../services/note_table.dart';
import '../services/notes_rich.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'note_table_embed.dart';

const _fontSizeValues = ['12', '14', '16', '18', '20', '24', '32'];

class NoteEditor extends StatefulWidget {
  const NoteEditor({
    super.key,
    required this.content,
    required this.onChanged,
    this.onSave,
  });

  final String content;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSave;

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final QuillController _controller;
  late final FocusNode _focus;
  late final ScrollController _scroll;
  StreamSubscription<DocChange>? _changes;
  var _lastEmitted = '';
  var _applyingExternal = false;
  var _tableEditing = false;

  @override
  void initState() {
    super.initState();
    _focus = FocusNode();
    _scroll = ScrollController();
    _controller = QuillController(
      document: documentFromMarkdown(widget.content),
      selection: const TextSelection.collapsed(offset: 0),
    );
    _lastEmitted = widget.content;
    _controller.addListener(_onControllerTick);
    _listenDocument();
  }

  @override
  void didUpdateWidget(covariant NoteEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.content != _lastEmitted) {
      FocusManager.instance.primaryFocus?.unfocus();
      _tableEditing = false;
      _load(widget.content);
    }
  }

  @override
  void dispose() {
    _changes?.cancel();
    _controller.removeListener(_onControllerTick);
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onControllerTick() {
    if (mounted) setState(() {});
  }

  void _listenDocument() {
    _changes?.cancel();
    _changes = _controller.document.changes.listen((_) {
      if (_applyingExternal) return;
      _lastEmitted = markdownFromDocument(_controller.document);
      widget.onChanged(_lastEmitted);
    });
  }

  void _load(String markdown) {
    _applyingExternal = true;
    _controller.document = documentFromMarkdown(markdown);
    _lastEmitted = markdown;
    _applyingExternal = false;
    _listenDocument();
  }

  bool _has(Attribute attribute) {
    final current = _controller.getSelectionStyle().attributes[attribute.key];
    if (current == null || current.value == null) return false;
    if (attribute.value == null) return true;
    return current.value == attribute.value;
  }

  void _toggle(Attribute attribute) {
    _controller.formatSelection(
      _has(attribute) ? Attribute.clone(attribute, null) : attribute,
    );
    _focus.requestFocus();
  }

  bool get _hasChecklist =>
      _has(Attribute.unchecked) || _has(Attribute.checked);

  void _toggleChecklist() {
    _controller.formatSelection(
      _hasChecklist
          ? Attribute.clone(Attribute.unchecked, null)
          : Attribute.unchecked,
    );
    _focus.requestFocus();
  }

  String _currentSize() {
    final value = _controller
        .getSelectionStyle()
        .attributes[Attribute.size.key]
        ?.value;
    if (value == null || '$value' == '0') return '16';
    switch ('$value') {
      case 'small':
        return '12';
      case 'large':
        return '18';
      case 'huge':
        return '24';
      default:
        return '$value'.replaceAll('px', '');
    }
  }

  void _setSize(String size) {
    if (size == '16') {
      _controller.formatSelection(Attribute.clone(Attribute.size, null));
    } else {
      _controller.formatSelection(SizeAttribute(size));
    }
    _focus.requestFocus();
  }

  Future<void> _link() async {
    final selected = _controller.plainTextEditingValue.selection.textInside(
      _controller.plainTextEditingValue.text,
    );
    final url = await showDialog<String>(
      context: context,
      builder: (context) => _LinkDialog(initialText: selected),
    );
    if (url == null || url.trim().isEmpty || !mounted) return;
    if (_controller.selection.isCollapsed) {
      final index = _controller.selection.baseOffset;
      _controller.replaceText(index, 0, S.of(context).linkWord, null);
      _controller.updateSelection(
        TextSelection(baseOffset: index, extentOffset: index + 4),
        ChangeSource.local,
      );
    }
    _controller.formatSelection(LinkAttribute(url.trim()));
    _focus.requestFocus();
  }

  KeyEventResult? _onKey(KeyEvent event, Node? node) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return null;
    if (_tableEditing) {
      return KeyEventResult.handled;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.delete) {
      if (_blocksTableDeletion(key)) {
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.arrowLeft &&
        _controller.selection.isCollapsed) {
      final table = noteTableLeafAt(
        _controller.document,
        _controller.selection.baseOffset - 1,
      );
      if (table != null) {
        _controller.updateSelection(
          TextSelection.collapsed(offset: table.documentOffset),
          ChangeSource.local,
        );
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.arrowRight &&
        _controller.selection.isCollapsed) {
      final table = noteTableLeafAt(
        _controller.document,
        _controller.selection.baseOffset,
      );
      if (table != null) {
        _controller.updateSelection(
          TextSelection.collapsed(offset: table.documentOffset + 1),
          ChangeSource.local,
        );
        return KeyEventResult.handled;
      }
    }
    if (key != LogicalKeyboardKey.tab) return null;
    if (HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isAltPressed ||
        HardwareKeyboard.instance.isMetaPressed) {
      return null;
    }
    if (_isListLineStart(node)) return null;
    if (HardwareKeyboard.instance.isShiftPressed) {
      _removeTab();
    } else {
      _insertTab();
    }
    return KeyEventResult.handled;
  }

  bool _blocksTableDeletion(LogicalKeyboardKey key) {
    final selection = _controller.selection;
    if (!selection.isCollapsed) {
      return noteTableLeafAt(_controller.document, selection.start) != null ||
          noteTableLeafAt(_controller.document, selection.end - 1) != null;
    }
    final offset = selection.baseOffset;
    if (key == LogicalKeyboardKey.backspace) {
      return noteTableLeafAt(_controller.document, offset - 1) != null;
    }
    return noteTableLeafAt(_controller.document, offset) != null;
  }

  bool _isListLineStart(Node? node) {
    if (node is! Line) return false;
    final parent = node.parent;
    if (parent is! Block) return false;
    if (!parent.style.containsKey(Attribute.list.key)) return false;
    return _controller.selection.isCollapsed &&
        _controller.selection.baseOffset <= node.documentOffset;
  }

  void _insertTab() {
    final selection = _controller.selection;
    final start = selection.start;
    final length = (selection.end - start).clamp(0, 1 << 20);
    final plain = _controller.document.toPlainText();
    final safeStart = start.clamp(0, plain.length);
    final lineStart = safeStart == 0
        ? 0
        : plain.lastIndexOf('\n', safeStart - 1) + 1;
    final snippet = noteTabSnippet(plain.substring(lineStart, safeStart));
    _controller.replaceText(
      start,
      length,
      snippet,
      TextSelection.collapsed(offset: start + snippet.length),
    );
    _focus.requestFocus();
  }

  void _removeTab() {
    final selection = _controller.selection;
    if (!selection.isCollapsed) {
      _controller.replaceText(
        selection.start,
        selection.end - selection.start,
        '',
        TextSelection.collapsed(offset: selection.start),
      );
      return;
    }
    final start = selection.start;
    final plain = _controller.document.toPlainText();
    if (start <= 0 || start > plain.length) return;
    var remove = 0;
    while (remove < noteTabSize &&
        start - remove - 1 >= 0 &&
        plain[start - remove - 1] == noteTabChar) {
      remove++;
    }
    if (remove == 0) return;
    _controller.replaceText(
      start - remove,
      remove,
      '',
      TextSelection.collapsed(offset: start - remove),
    );
    _focus.requestFocus();
  }

  Future<void> _insertTable() async {
    final size = await showDialog<(int, int)>(
      context: context,
      builder: (context) => const _TableDialog(),
    );
    if (size == null || !mounted) return;
    final table = NoteTableData.empty(columns: size.$1, rows: size.$2);
    var index = _controller.selection.baseOffset;
    if (index < 0) index = 0;
    final plain = _controller.document.toPlainText();
    if (index > 0 && index <= plain.length && plain[index - 1] != '\n') {
      _controller.replaceText(index, 0, '\n', null, ignoreFocus: true);
      index += 1;
    }
    _controller.skipRequestKeyboard = true;
    _controller.replaceText(
      index,
      0,
      NoteTableEmbed(table.toEmbed()),
      TextSelection.collapsed(offset: index + 1),
      ignoreFocus: true,
    );
  }

  static HorizontalSpacing _wideIndent(
    Block block,
    BuildContext context,
    int count,
    LeadingBlockNumberPointWidth numberPoint,
  ) {
    final defaults = TextBlockUtils.defaultIndentWidthBuilder(
      block,
      context,
      count,
      numberPoint,
    );
    final indent = block.style.attributes[Attribute.indent.key]?.value;
    if (indent is! num) return defaults;
    final extra = (indent.toDouble()) * 24;
    return HorizontalSpacing(defaults.left + extra, defaults.right);
  }

  DefaultStyles _styles(BuildContext context) {
    const spacing = HorizontalSpacing(0, 0);
    const vSpace = VerticalSpacing(0, 6);
    final base = AppText.outfit(
      fontSize: 16,
      color: AppColors.ink,
      height: 1.45,
    );
    final defaults = DefaultStyles.getInstance(context);
    return defaults.merge(
      DefaultStyles(
        lists: defaults.lists?.copyWith(indentWidthBuilder: _wideIndent),
        paragraph: DefaultTextBlockStyle(
          base,
          spacing,
          vSpace,
          VerticalSpacing.zero,
          null,
        ),
        h1: DefaultTextBlockStyle(
          AppText.display(fontSize: 28, color: AppColors.ink, height: 1.2),
          spacing,
          const VerticalSpacing(12, 6),
          VerticalSpacing.zero,
          null,
        ),
        h2: DefaultTextBlockStyle(
          AppText.display(fontSize: 22, color: AppColors.ink, height: 1.25),
          spacing,
          const VerticalSpacing(10, 4),
          VerticalSpacing.zero,
          null,
        ),
        placeHolder: DefaultTextBlockStyle(
          AppText.outfit(fontSize: 16, color: AppColors.muted, height: 1.45),
          spacing,
          VerticalSpacing.zero,
          VerticalSpacing.zero,
          null,
        ),
        quote: DefaultTextBlockStyle(
          AppText.outfit(fontSize: 16, color: AppColors.muted, height: 1.45),
          spacing,
          vSpace,
          const VerticalSpacing(6, 2),
          const BoxDecoration(
            border: Border(left: BorderSide(width: 3, color: AppColors.accent)),
          ),
        ),
        code: DefaultTextBlockStyle(
          AppText.mono(fontSize: 13, color: AppColors.logInk, height: 1.4),
          spacing,
          vSpace,
          VerticalSpacing.zero,
          BoxDecoration(
            color: AppColors.logBg,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        inlineCode: InlineCodeStyle(
          backgroundColor: AppColors.logBg,
          radius: const Radius.circular(4),
          style: AppText.mono(fontSize: 14, color: AppColors.accent),
        ),
        link: const TextStyle(
          color: AppColors.accent,
          decoration: TextDecoration.underline,
        ),
        bold: const TextStyle(fontWeight: FontWeight.w700),
        italic: const TextStyle(fontStyle: FontStyle.italic),
        underline: const TextStyle(decoration: TextDecoration.underline),
        strikeThrough: const TextStyle(decoration: TextDecoration.lineThrough),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyB, control: true): () =>
            _toggle(Attribute.bold),
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): () =>
            _toggle(Attribute.italic),
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): () =>
            widget.onSave?.call(),
      },
      child: SizedBox.expand(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.line)),
              ),
              child: Wrap(
                spacing: 2,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _Tool(
                    icon: Icons.format_bold,
                    tooltip: t.bold,
                    active: _has(Attribute.bold),
                    onTap: () => _toggle(Attribute.bold),
                  ),
                  _Tool(
                    icon: Icons.format_italic,
                    tooltip: t.italic,
                    active: _has(Attribute.italic),
                    onTap: () => _toggle(Attribute.italic),
                  ),
                  _Tool(
                    icon: Icons.format_underlined,
                    tooltip: t.underline,
                    active: _has(Attribute.underline),
                    onTap: () => _toggle(Attribute.underline),
                  ),
                  _Tool(
                    icon: Icons.strikethrough_s,
                    tooltip: t.strike,
                    active: _has(Attribute.strikeThrough),
                    onTap: () => _toggle(Attribute.strikeThrough),
                  ),
                  _Tool(
                    icon: Icons.code,
                    tooltip: t.inlineCode,
                    active: _has(Attribute.inlineCode),
                    onTap: () => _toggle(Attribute.inlineCode),
                  ),
                  const _Sep(),
                  _SizeMenu(value: _currentSize(), onSelected: _setSize),
                  const _Sep(),
                  _Tool(
                    icon: Icons.title,
                    tooltip: t.heading,
                    active: _has(Attribute.h1),
                    onTap: () => _toggle(Attribute.h1),
                  ),
                  _Tool(
                    icon: Icons.text_fields,
                    tooltip: t.subheading,
                    active: _has(Attribute.h2),
                    onTap: () => _toggle(Attribute.h2),
                  ),
                  const _Sep(),
                  _Tool(
                    icon: Icons.format_list_bulleted,
                    tooltip: t.bulletList,
                    active: _has(Attribute.ul),
                    onTap: () => _toggle(Attribute.ul),
                  ),
                  _Tool(
                    icon: Icons.format_list_numbered,
                    tooltip: t.numberedList,
                    active: _has(Attribute.ol),
                    onTap: () => _toggle(Attribute.ol),
                  ),
                  _Tool(
                    icon: Icons.check_box_outlined,
                    tooltip: t.checkbox,
                    active: _hasChecklist,
                    onTap: _toggleChecklist,
                  ),
                  _Tool(
                    icon: Icons.format_quote,
                    tooltip: t.quote,
                    active: _has(Attribute.blockQuote),
                    onTap: () => _toggle(Attribute.blockQuote),
                  ),
                  _Tool(
                    icon: Icons.link,
                    tooltip: t.link,
                    active: _has(Attribute.link),
                    onTap: _link,
                  ),
                  _Tool(
                    icon: Icons.table_chart_outlined,
                    tooltip: t.table,
                    onTap: _insertTable,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Material(
                color: AppColors.card.withValues(alpha: 0.55),
                child: DefaultTextStyle(
                  style: AppText.outfit(
                    fontSize: 16,
                    color: AppColors.ink,
                    height: 1.45,
                  ),
                  child: QuillEditor.basic(
                    controller: _controller,
                    focusNode: _focus,
                    scrollController: _scroll,
                    config: QuillEditorConfig(
                      expands: true,
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                      placeholder: t.writeNote,
                      customStyles: _styles(context),
                      showCursor: !_tableEditing,
                      embedBuilders: [
                        NoteTableEmbedBuilder(
                          editorFocus: _focus,
                          onEditingChanged: (editing) {
                            if (!mounted) return;
                            _controller.readOnly = editing;
                            if (editing) {
                              _focus.unfocus();
                            }
                            if (_tableEditing == editing) return;
                            setState(() => _tableEditing = editing);
                          },
                        ),
                      ],
                      // ignore: experimental_member_use
                      onKeyPressed: _onKey,
                      textSelectionThemeData: TextSelectionThemeData(
                        cursorColor: AppColors.accent,
                        selectionColor: AppColors.accent.withValues(
                          alpha: 0.28,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SizeMenu extends StatelessWidget {
  const _SizeMenu({required this.value, required this.onSelected});

  final String value;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final labels = [
      t.sizeSmall,
      t.sizeSmallPlus,
      t.sizeNormal,
      t.sizeMedium,
      t.sizeLarge,
      t.sizeHuge,
      t.sizeGiant,
    ];
    return PopupMenuButton<String>(
      tooltip: t.textSize,
      color: AppColors.card,
      initialValue: value,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (var i = 0; i < _fontSizeValues.length; i++)
          PopupMenuItem(
            value: _fontSizeValues[i],
            child: Text(
              '${labels[i]} · ${_fontSizeValues[i]}',
              style: AppText.outfit(
                color: AppColors.ink,
                fontWeight: _fontSizeValues[i] == value
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.format_size, size: 20, color: AppColors.ink),
            const SizedBox(width: 4),
            Text(
              value,
              style: AppText.outfit(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      color: active ? AppColors.accentInk : AppColors.ink,
      style: IconButton.styleFrom(
        backgroundColor: active ? AppColors.accent : Colors.transparent,
      ),
      icon: Icon(icon, size: 20),
    );
  }
}

class _Sep extends StatelessWidget {
  const _Sep();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: SizedBox(
        height: 18,
        child: VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
      ),
    );
  }
}

class _TableDialog extends StatefulWidget {
  const _TableDialog();

  @override
  State<_TableDialog> createState() => _TableDialogState();
}

class _TableDialogState extends State<_TableDialog> {
  var _columns = 3;
  var _rows = 2;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(
        t.insertTable,
        style: AppText.outfit(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stepper(
            label: t.columns,
            value: _columns,
            onChanged: (value) => setState(() => _columns = value.clamp(1, 12)),
          ),
          const SizedBox(height: 12),
          _stepper(
            label: t.rows,
            value: _rows,
            onChanged: (value) => setState(() => _rows = value.clamp(1, 30)),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, (_columns, _rows)),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.accentInk,
          ),
          child: Text(t.insert),
        ),
      ],
    );
  }

  Widget _stepper({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: AppText.outfit(color: AppColors.ink)),
        ),
        IconButton(
          onPressed: () => onChanged(value - 1),
          icon: const Icon(Icons.remove, color: AppColors.ink),
        ),
        Text(
          '$value',
          style: AppText.outfit(
            color: AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        IconButton(
          onPressed: () => onChanged(value + 1),
          icon: const Icon(Icons.add, color: AppColors.ink),
        ),
      ],
    );
  }
}

class _LinkDialog extends StatefulWidget {
  const _LinkDialog({required this.initialText});

  final String initialText;

  @override
  State<_LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends State<_LinkDialog> {
  late final TextEditingController _url;

  @override
  void initState() {
    super.initState();
    _url = TextEditingController(
      text: widget.initialText.startsWith('http')
          ? widget.initialText
          : 'https://',
    );
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(
        t.link,
        style: AppText.outfit(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: TextField(
        controller: _url,
        autofocus: true,
        style: AppText.outfit(color: AppColors.ink),
        decoration: InputDecoration(
          hintText: 'https://',
          hintStyle: AppText.outfit(color: AppColors.muted),
          filled: true,
          fillColor: AppColors.bg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.line),
          ),
        ),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _url.text),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.accentInk,
          ),
          child: Text(t.insert),
        ),
      ],
    );
  }
}
