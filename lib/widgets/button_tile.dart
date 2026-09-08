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
  });

  final LauncherButton button;
  final VoidCallback onLaunch;
  final VoidCallback onEdit;
  final Widget? dragHandle;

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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.dragHandle != null)
                Center(child: widget.dragHandle),
              Expanded(
                child: InkWell(
                  onTap: widget.onLaunch,
                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 16, 16, 18),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ButtonGlyph(button: widget.button),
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
            ],
          ),
        ),
      ),
    );
  }
}
