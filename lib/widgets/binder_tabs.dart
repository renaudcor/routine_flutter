import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

import '../models/note_binder.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

const binderCover = Color(0xFF2EC4D6);

Color binderInk(Color background) {
  return background.computeLuminance() > 0.55
      ? AppColors.accentInk
      : Colors.white;
}

class BinderRail extends StatelessWidget {
  const BinderRail({
    super.key,
    required this.binder,
    required this.selectedId,
    required this.onSelect,
    required this.onCreate,
    required this.onEdit,
  });

  final NoteBinder binder;
  final String? selectedId;
  final ValueChanged<String?> onSelect;
  final VoidCallback onCreate;
  final ValueChanged<NoteTab> onEdit;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final entries =
        <
          ({
            String label,
            Color color,
            bool selected,
            VoidCallback onTap,
            VoidCallback? onEdit,
            bool outlined,
          })
        >[
          (
            label: t.allTabs,
            color: binderCover,
            selected: selectedId == null,
            onTap: () => onSelect(null),
            onEdit: null,
            outlined: false,
          ),
          for (final tab in binder.tabs)
            (
              label: tab.name,
              color: AppColors.parseHex(tab.color, fallback: binderCover),
              selected: tab.id == selectedId,
              onTap: () => onSelect(tab.id),
              onEdit: () => onEdit(tab),
              outlined: false,
            ),
          (
            label: '+',
            color: AppColors.card,
            selected: false,
            onTap: onCreate,
            onEdit: null,
            outlined: true,
          ),
        ];
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return _BinderTab(
          label: entry.label,
          color: entry.color,
          selected: entry.selected,
          onTap: entry.onTap,
          onEdit: entry.onEdit,
          outlined: entry.outlined,
        );
      },
    );
  }
}

class _BinderTab extends StatelessWidget {
  const _BinderTab({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.onEdit,
    this.outlined = false,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final ink = binderInk(color);
    final fill = color.withValues(alpha: selected ? 0.72 : 0.46);
    return Tooltip(
      message: label == '+' ? S.of(context).newTab : label,
      child: GestureDetector(
        onTap: onTap,
        onSecondaryTap: onEdit,
        onLongPress: onEdit,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          height: 72,
          decoration: BoxDecoration(
            color: outlined ? AppColors.ink.withValues(alpha: 0.08) : fill,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              bottomLeft: Radius.circular(10),
            ),
            border: Border.all(
              color: outlined
                  ? AppColors.line
                  : ink.withValues(alpha: selected ? 0.35 : 0.12),
            ),
          ),
          alignment: Alignment.center,
          clipBehavior: Clip.hardEdge,
          child: label == '+'
              ? Text(
                  '+',
                  style: AppText.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    return RotatedBox(
                      quarterTurns: 3,
                      child: SizedBox(
                        width: (constraints.maxHeight - 10).clamp(0, 200),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppText.outfit(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: ink.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

Future<({String name, String color})?> showBinderTabDialog(
  BuildContext context, {
  String? title,
  String name = '',
  String color = '#F4E04D',
  String? confirm,
}) {
  final t = S.of(context);
  final resolvedTitle = title ?? t.newTab;
  final resolvedConfirm = confirm ?? t.create;
  return showDialog<({String name, String color})>(
    context: context,
    builder: (context) => _BinderTabDialog(
      title: resolvedTitle,
      name: name,
      color: color,
      confirm: resolvedConfirm,
    ),
  );
}

class _BinderTabDialog extends StatefulWidget {
  const _BinderTabDialog({
    required this.title,
    required this.name,
    required this.color,
    required this.confirm,
  });

  final String title;
  final String name;
  final String color;
  final String confirm;

  @override
  State<_BinderTabDialog> createState() => _BinderTabDialogState();
}

class _BinderTabDialogState extends State<_BinderTabDialog> {
  late final TextEditingController _name;
  late String _color;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.name);
    _color = widget.color;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(
        widget.title,
        style: AppText.outfit(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            style: AppText.outfit(color: AppColors.ink),
            decoration: InputDecoration(
              labelText: S.of(context).name,
              labelStyle: AppText.outfit(color: AppColors.muted),
              filled: true,
              fillColor: AppColors.bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.line),
              ),
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          Text(
            S.of(context).color,
            style: AppText.outfit(color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final hex in NoteBinder.palette) _swatch(hex)],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(S.of(context).cancel),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.accentInk,
          ),
          child: Text(widget.confirm),
        ),
      ],
    );
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(context, (name: name, color: _color));
  }

  Widget _swatch(String hex) {
    final color = AppColors.parseHex(hex);
    final selected = hex.toLowerCase() == _color.toLowerCase();
    return InkWell(
      onTap: () => setState(() => _color = hex),
      customBorder: const CircleBorder(),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.ink : Colors.transparent,
            width: 2,
          ),
        ),
      ),
    );
  }
}

Future<String?> showAssignTabDialog(
  BuildContext context, {
  required NoteBinder binder,
  required String? currentId,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(
        S.of(context).classifyNote,
        style: AppText.outfit(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _assignTile(
              context,
              label: S.of(context).noTab,
              color: AppColors.muted,
              selected: currentId == null,
              value: '',
            ),
            for (final tab in binder.tabs)
              _assignTile(
                context,
                label: tab.name,
                color: AppColors.parseHex(tab.color, fallback: binderCover),
                selected: tab.id == currentId,
                value: tab.id,
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(S.of(context).cancel),
        ),
      ],
    ),
  );
}

Widget _assignTile(
  BuildContext context, {
  required String label,
  required Color color,
  required bool selected,
  required String value,
}) {
  return ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Container(
      width: 18,
      height: 28,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(6),
          right: Radius.circular(2),
        ),
      ),
    ),
    title: Text(label, style: AppText.outfit(color: AppColors.ink)),
    trailing: selected
        ? const Icon(Icons.check, color: AppColors.accent, size: 18)
        : null,
    onTap: () => Navigator.pop(context, value),
  );
}
