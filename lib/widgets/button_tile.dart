import 'package:flutter/material.dart';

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
    this.dragHandle,
    this.onMoveUp,
    this.onMoveDown,
  });

  final LauncherButton button;
  final VoidCallback onLaunch;
  final VoidCallback onEdit;
  final Widget? dragHandle;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  @override
  State<ButtonTile> createState() => _ButtonTileState();
}

class _ButtonTileState extends State<ButtonTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final swatch = AppColors.parseHex(widget.button.color);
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
            color: _hover ? Color.lerp(swatch, AppColors.line, 0.45)! : AppColors.line,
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
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (widget.dragHandle != null) widget.dragHandle!,
                          ButtonGlyph(button: widget.button),
                          if (widget.onMoveUp != null || widget.onMoveDown != null) ...[
                            const SizedBox(width: 4),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _NudgeButton(
                                  icon: Icons.keyboard_arrow_up,
                                  tooltip: 'Monter',
                                  onPressed: widget.onMoveUp,
                                ),
                                _NudgeButton(
                                  icon: Icons.keyboard_arrow_down,
                                  tooltip: 'Descendre',
                                  onPressed: widget.onMoveDown,
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.button.title,
                        style: AppText.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.button.description.isEmpty
                            ? 'Cliquer pour lancer'
                            : widget.button.description,
                        style: AppText.outfit(
                          fontSize: 13,
                          height: 1.4,
                          color: AppColors.muted,
                        ),
                      ),
                      const Spacer(),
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
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      tooltip: 'Paramétrer',
                      onPressed: widget.onEdit,
                      icon: const Icon(Icons.settings, size: 18, color: AppColors.muted),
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

class _NudgeButton extends StatelessWidget {
  const _NudgeButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: onPressed == null ? AppColors.line : AppColors.muted),
      style: IconButton.styleFrom(
        minimumSize: const Size(22, 18),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
