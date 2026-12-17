import 'package:flutter/material.dart';

import '../models/launcher_button.dart';
import '../theme/app_colors.dart';
import '../theme/preset_icons.dart';
import 'button_glyph_src.dart';

class ButtonGlyph extends StatelessWidget {
  const ButtonGlyph({super.key, required this.button, this.size = 28});

  final LauncherButton button;
  final double size;

  @override
  Widget build(BuildContext context) {
    final swatch = AppColors.parseHex(button.color);
    final fileImage = localFileImage(button.iconPath);
    if (fileImage != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image(
          image: fileImage,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    final preset = PresetIcons.names[button.iconPreset];
    if (preset != null) {
      return Icon(preset, size: size, color: swatch);
    }
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Container(
          width: size,
          height: 6,
          decoration: BoxDecoration(
            color: swatch,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ),
    );
  }
}
