import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/launcher_button.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'button_glyph.dart';

class ButtonTile extends StatefulWidget {
  const ButtonTile({
    super.key,
    required this.button,
    required this.onLaunch,
    required this.onEdit,
    this.onReveal,
    this.dragHandle,
    this.hoverEnabled = true,
  });

  final LauncherButton button;
  final VoidCallback onLaunch;
  final VoidCallback onEdit;
  final VoidCallback? onReveal;
  final Widget? dragHandle;
  final bool hoverEnabled;

  @override
  State<ButtonTile> createState() => _ButtonTileState();
}

class _ButtonTileState extends State<ButtonTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final swatch = AppColors.parseHex(widget.button.color);
    final hovered = widget.hoverEnabled && _hover;
    return MouseRegion(
      onEnter: (_) {
        if (widget.hoverEnabled) setState(() => _hover = true);
      },
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, hovered ? -2 : 0, 0),
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: AppColors.bg2,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: hovered
                ? Color.lerp(swatch, AppColors.line, 0.45)!
                : AppColors.line,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: widget.dragHandle ?? const TileDragHandle()),
              Expanded(
                child: InkWell(
                  onTap: widget.onLaunch,
                  hoverColor: widget.hoverEnabled ? null : Colors.transparent,
                  highlightColor: widget.hoverEnabled
                      ? null
                      : Colors.transparent,
                  splashColor: widget.hoverEnabled ? null : Colors.transparent,
                  overlayColor: widget.hoverEnabled
                      ? null
                      : const WidgetStatePropertyAll(Colors.transparent),
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 32,
                          child: Row(
                            children: [
                              SizedBox(
                                width: 28,
                                height: 28,
                                child: ButtonGlyph(button: widget.button),
                              ),
                              const Spacer(),
                              if (widget.onReveal != null) ...[
                                IconButton(
                                  tooltip: S.of(context).openLocation,
                                  onPressed: widget.onReveal,
                                  icon: const Icon(
                                    Icons.folder_open,
                                    size: 18,
                                    color: AppColors.muted,
                                  ),
                                  style: IconButton.styleFrom(
                                    backgroundColor: const Color(0x0AFFFFFF),
                                    minimumSize: const Size(32, 32),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.all(6),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              IconButton(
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
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.all(6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.button.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Text(
                            widget.button.description.isEmpty
                                ? 'Cliquer pour lancer'
                                : widget.button.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.outfit(
                              fontSize: 13,
                              height: 1.3,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                        Text(
                          widget.button.command,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.mono(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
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

class TileDragHandle extends StatelessWidget {
  const TileDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(8, 16, 4, 16),
      child: Icon(Icons.drag_indicator, size: 22, color: AppColors.muted),
    );
  }
}
