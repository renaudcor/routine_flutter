import 'arg_slot.dart';
import 'button_section.dart';

export 'arg_slot.dart';

class LauncherButton {
  const LauncherButton({
    required this.id,
    required this.title,
    this.description = '',
    this.color = '#c4d35a',
    required this.command,
    this.args = '',
    this.cwd = '',
    this.mode = 'auto',
    this.confirm = false,
    this.askArgs = false,
    this.argSlots = const [],
    this.stdinPresets = const [],
    this.sectionId = ButtonSection.generalId,
    this.sortIndex = 0,
    this.iconPreset = '',
    this.iconPath = '',
    this.output = 'app',
  });

  final String id;
  final String title;
  final String description;
  final String color;
  final String command;
  final String args;
  final String cwd;
  final String mode;
  final bool confirm;
  final bool askArgs;
  final List<ArgSlot> argSlots;
  final List<StdinPreset> stdinPresets;
  final String sectionId;
  final int sortIndex;
  final String iconPreset;
  final String iconPath;
  /// app = journal intégré, native = terminal Windows
  final String output;

  bool get usesNativeTerminal => output == 'native';

  LauncherButton copyWith({
    String? id,
    String? title,
    String? description,
    String? color,
    String? command,
    String? args,
    String? cwd,
    String? mode,
    bool? confirm,
    bool? askArgs,
    List<ArgSlot>? argSlots,
    List<StdinPreset>? stdinPresets,
    String? sectionId,
    int? sortIndex,
    String? iconPreset,
    String? iconPath,
    String? output,
  }) {
    return LauncherButton(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      color: color ?? this.color,
      command: command ?? this.command,
      args: args ?? this.args,
      cwd: cwd ?? this.cwd,
      mode: mode ?? this.mode,
      confirm: confirm ?? this.confirm,
      askArgs: askArgs ?? this.askArgs,
      argSlots: argSlots ?? this.argSlots,
      stdinPresets: stdinPresets ?? this.stdinPresets,
      sectionId: sectionId ?? this.sectionId,
      sortIndex: sortIndex ?? this.sortIndex,
      iconPreset: iconPreset ?? this.iconPreset,
      iconPath: iconPath ?? this.iconPath,
      output: output ?? this.output,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'color': color,
        'command': command,
        'args': args,
        'cwd': cwd,
        'mode': mode,
        'confirm': confirm,
        'askArgs': askArgs,
        'argSlots': [for (final slot in argSlots) slot.toJson()],
        'stdinPresets': [for (final preset in stdinPresets) preset.toJson()],
        'sectionId': sectionId,
        'sortIndex': sortIndex,
        'iconPreset': iconPreset,
        'iconPath': iconPath,
        'output': output,
      };

  factory LauncherButton.fromJson(Map<String, dynamic> json) {
    return LauncherButton(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      color: json['color'] as String? ?? '#c4d35a',
      command: json['command'] as String? ?? '',
      args: json['args'] as String? ?? '',
      cwd: json['cwd'] as String? ?? '',
      mode: json['mode'] as String? ?? 'auto',
      confirm: json['confirm'] as bool? ?? false,
      askArgs: json['askArgs'] as bool? ?? false,
      argSlots: _slotsFromJson(json['argSlots']),
      stdinPresets: _presetsFromJson(json['stdinPresets']),
      sectionId: json['sectionId'] as String? ?? ButtonSection.generalId,
      sortIndex: json['sortIndex'] as int? ?? 0,
      iconPreset: json['iconPreset'] as String? ?? '',
      iconPath: json['iconPath'] as String? ?? '',
      output: json['output'] as String? ?? 'app',
    );
  }
}

List<ArgSlot> _slotsFromJson(dynamic raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map) ArgSlot.fromJson(Map<String, dynamic>.from(item)),
  ];
}

List<StdinPreset> _presetsFromJson(dynamic raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map) StdinPreset.fromJson(Map<String, dynamic>.from(item)),
  ];
}
