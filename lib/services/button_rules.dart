import 'package:uuid/uuid.dart';

import '../l10n/app_strings.dart';
import '../models/button_section.dart';
import '../models/launcher_button.dart';
import 'arg_slots.dart';

class ButtonRules {
  static const _uuid = Uuid();

  static LauncherButton sanitize(LauncherButton input, {String? existingId}) {
    final title = input.title.trim();
    if (title.isEmpty) {
      throw StateError(S.active.titleRequired);
    }
    final command = input.command.trim();
    if (command.isEmpty) {
      throw StateError(S.active.commandRequired);
    }
    const modes = {'auto', 'exe', 'script', 'shell'};
    const outputs = {'app', 'native'};
    final mode = modes.contains(input.mode) ? input.mode : 'auto';
    final output = outputs.contains(input.output) ? input.output : 'app';
    final color = input.color.trim().isEmpty ? '#c4d35a' : input.color.trim();
    final sectionId = input.sectionId.trim().isEmpty
        ? ButtonSection.generalId
        : input.sectionId.trim();
    return LauncherButton(
      id: existingId ?? _uuid.v4(),
      title: title,
      description: input.description.trim(),
      color: color,
      command: command,
      args: input.args.trim(),
      cwd: input.cwd.trim(),
      mode: mode,
      confirm: input.confirm,
      askArgs: input.askArgs,
      argSlots: ArgSlots.sanitizeSlots(input.argSlots),
      stdinPresets: ArgSlots.sanitizePresets(input.stdinPresets),
      sectionId: sectionId,
      sortIndex: input.sortIndex,
      iconPreset: input.iconPreset.trim(),
      iconPath: input.iconPath.trim(),
      output: output,
    );
  }
}
