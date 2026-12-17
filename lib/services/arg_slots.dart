import 'package:uuid/uuid.dart';

import '../models/launcher_button.dart';
import 'arg_parser.dart';

class ArgSlots {
  static String joinValues(Iterable<String> values) {
    return values
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .map(ArgParser.quoteIfNeeded)
        .join(' ');
  }

  static String defaultExtra(LauncherButton button) {
    return joinValues(button.argSlots.map((slot) => slot.defaultValue));
  }

  static List<ArgSlot> sanitizeSlots(List<ArgSlot> slots) {
    const uuid = Uuid();
    return [
      for (final slot in slots)
        ArgSlot(
          id: slot.id.trim().isEmpty ? uuid.v4() : slot.id.trim(),
          label: slot.label.trim(),
          allowCustom: slot.allowCustom || slot.choices.isEmpty,
          defaultIndex: slot.defaultIndex < 0 ? 0 : slot.defaultIndex,
          choices: [
            for (final choice in slot.choices)
              if (choice.label.trim().isNotEmpty ||
                  choice.value.trim().isNotEmpty)
                ArgChoice(
                  label: choice.label.trim(),
                  value: choice.value.trim(),
                ),
          ],
        ),
    ];
  }

  static List<StdinPreset> sanitizePresets(List<StdinPreset> presets) {
    return [
      for (final preset in presets)
        if (preset.label.trim().isNotEmpty || preset.value.trim().isNotEmpty)
          StdinPreset(label: preset.label.trim(), value: preset.value.trim()),
    ];
  }
}
