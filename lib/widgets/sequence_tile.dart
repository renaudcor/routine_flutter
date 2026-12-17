import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/action_sequence.dart';
import '../models/launcher_button.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class SequenceTile extends StatefulWidget {
  const SequenceTile({
    super.key,
    required this.sequence,
    required this.buttons,
    required this.onLaunch,
    required this.onEdit,
  });

  final ActionSequence sequence;
  final List<LauncherButton> buttons;
  final VoidCallback onLaunch;
  final VoidCallback onEdit;

  @override
  State<SequenceTile> createState() => _SequenceTileState();
}

class _SequenceTileState extends State<SequenceTile> {
  bool _hover = false;

  String get _summary {
    final byId = {for (final b in widget.buttons) b.id: b.title};
    if (widget.sequence.steps.isEmpty) return 'Aucune étape';
    return widget.sequence.steps
        .asMap()
        .entries
        .map((e) {
          final name = byId[e.value.buttonId] ?? '?';
          if (e.key == 0) return name;
          return '${e.value.whenLabel} → $name';
        })
        .join('  ·  ');
  }

  @override
  Widget build(BuildContext context) {
    final swatch = AppColors.parseHex(
      widget.sequence.color,
      fallback: const Color(0xFF7EB8DA),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _hover ? -2 : 0, 0),
        decoration: BoxDecoration(
          color: AppColors.bg2,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hover
                ? Color.lerp(swatch, AppColors.line, 0.45)!
                : AppColors.line,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onLaunch,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 6,
                        decoration: BoxDecoration(
                          color: swatch,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.sequence.title,
                        style: AppText.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.sequence.description.isEmpty
                            ? '${widget.sequence.steps.length} étape(s) — cliquer pour lancer'
                            : widget.sequence.description,
                        style: AppText.outfit(
                          fontSize: 13,
                          height: 1.4,
                          color: AppColors.muted,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.mono(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      tooltip: S.of(context).configure,
                      onPressed: widget.onEdit,
                      icon: const Icon(
                        Icons.settings,
                        size: 18,
                        color: AppColors.muted,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0x0AFFFFFF),
                        minimumSize: const Size(32, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
