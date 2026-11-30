import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../services/notes_rich.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

const _fontSizes = <(String, String)>[
  ('12', 'Petit'),
  ('14', 'Petit +'),
  ('16', 'Normal'),
  ('18', 'Moyen'),
  ('20', 'Grand'),
  ('24', 'Très grand'),
  ('32', 'Énorme'),
];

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

  bool get _hasChecklist => _has(Attribute.unchecked) || _has(Attribute.checked);

  void _toggleChecklist() {
    _controller.formatSelection(
      _hasChecklist ? Attribute.clone(Attribute.unchecked, null) : Attribute.unchecked,
    );
    _focus.requestFocus();
  }

  String _currentSize() {
    final value = _controller.getSelectionStyle().attributes[Attribute.size.key]?.value;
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
      _controller.replaceText(index, 0, 'lien', null);
      _controller.updateSelection(
        TextSelection(baseOffset: index, extentOffset: index + 4),
        ChangeSource.local,
      );
    }
    _controller.formatSelection(LinkAttribute(url.trim()));
    _focus.requestFocus();
  }

  DefaultStyles _styles(BuildContext context) {
    const spacing = HorizontalSpacing(0, 0);
    const vSpace = VerticalSpacing(0, 6);
    final base = AppText.outfit(fontSize: 16, color: AppColors.ink, height: 1.45);
    return DefaultStyles.getInstance(context).merge(
      DefaultStyles(
        paragraph: DefaultTextBlockStyle(base, spacing, vSpace, VerticalSpacing.zero, null),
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
                    tooltip: 'Gras (Ctrl+B)',
                    active: _has(Attribute.bold),
                    onTap: () => _toggle(Attribute.bold),
                  ),
                  _Tool(
                    icon: Icons.format_italic,
                    tooltip: 'Italique (Ctrl+I)',
                    active: _has(Attribute.italic),
                    onTap: () => _toggle(Attribute.italic),
                  ),
                  _Tool(
                    icon: Icons.format_underlined,
                    tooltip: 'Souligné',
                    active: _has(Attribute.underline),
                    onTap: () => _toggle(Attribute.underline),
                  ),
                  _Tool(
                    icon: Icons.strikethrough_s,
                    tooltip: 'Barré',
                    active: _has(Attribute.strikeThrough),
                    onTap: () => _toggle(Attribute.strikeThrough),
                  ),
                  _Tool(
                    icon: Icons.code,
                    tooltip: 'Code',
                    active: _has(Attribute.inlineCode),
                    onTap: () => _toggle(Attribute.inlineCode),
                  ),
                  const _Sep(),
                  _SizeMenu(value: _currentSize(), onSelected: _setSize),
                  const _Sep(),
                  _Tool(
                    icon: Icons.title,
                    tooltip: 'Titre',
                    active: _has(Attribute.h1),
                    onTap: () => _toggle(Attribute.h1),
                  ),
                  _Tool(
                    icon: Icons.text_fields,
                    tooltip: 'Sous-titre',
                    active: _has(Attribute.h2),
                    onTap: () => _toggle(Attribute.h2),
                  ),
                  const _Sep(),
                  _Tool(
                    icon: Icons.format_list_bulleted,
                    tooltip: 'Liste',
                    active: _has(Attribute.ul),
                    onTap: () => _toggle(Attribute.ul),
                  ),
                  _Tool(
                    icon: Icons.format_list_numbered,
                    tooltip: 'Liste numérotée',
                    active: _has(Attribute.ol),
                    onTap: () => _toggle(Attribute.ol),
                  ),
                  _Tool(
                    icon: Icons.check_box_outlined,
                    tooltip: 'Case à cocher',
                    active: _hasChecklist,
                    onTap: _toggleChecklist,
                  ),
                  _Tool(
                    icon: Icons.format_quote,
                    tooltip: 'Citation',
                    active: _has(Attribute.blockQuote),
                    onTap: () => _toggle(Attribute.blockQuote),
                  ),
                  _Tool(
                    icon: Icons.link,
                    tooltip: 'Lien',
                    active: _has(Attribute.link),
                    onTap: _link,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Material(
                color: AppColors.card.withValues(alpha: 0.55),
                child: DefaultTextStyle(
                  style: AppText.outfit(fontSize: 16, color: AppColors.ink, height: 1.45),
                  child: QuillEditor.basic(
                    controller: _controller,
                    focusNode: _focus,
                    scrollController: _scroll,
                    config: QuillEditorConfig(
                      expands: true,
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                      placeholder: 'Écrivez votre note…',
                      customStyles: _styles(context),
                      textSelectionThemeData: TextSelectionThemeData(
                        cursorColor: AppColors.accent,
                        selectionColor: AppColors.accent.withValues(alpha: 0.28),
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
    return PopupMenuButton<String>(
      tooltip: 'Taille du texte',
      color: AppColors.card,
      initialValue: value,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final entry in _fontSizes)
          PopupMenuItem(
            value: entry.$1,
            child: Text(
              '${entry.$2} · ${entry.$1}',
              style: AppText.outfit(
                color: AppColors.ink,
                fontWeight: entry.$1 == value ? FontWeight.w700 : FontWeight.w400,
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
            Text(value, style: AppText.outfit(fontSize: 12, color: AppColors.muted)),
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
      text: widget.initialText.startsWith('http') ? widget.initialText : 'https://',
    );
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text('Lien', style: AppText.outfit(color: AppColors.ink, fontWeight: FontWeight.w600)),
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
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _url.text),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.accentInk,
          ),
          child: const Text('Insérer'),
        ),
      ],
    );
  }
}
