import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../models/launcher_button.dart';

class ButtonStore {
  ButtonStore();

  static const _uuid = Uuid();
  List<LauncherButton>? _memory;

  static ButtonStore create() => ButtonStore();

  Future<List<LauncherButton>> read() async {
    if (_memory != null) return _memory!;
    final seed = await rootBundle.loadString('assets/buttons.example.json');
    _memory = _parse(seed);
    return _memory!;
  }

  Future<void> write(List<LauncherButton> buttons) async {
    _memory = buttons;
  }

  static List<LauncherButton> _parse(String raw) {
    final json = jsonDecode(raw);
    if (json is! List) return [];
    return json
        .whereType<Map>()
        .map((e) => LauncherButton.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static LauncherButton sanitize(LauncherButton input, {String? existingId}) {
    final title = input.title.trim();
    if (title.isEmpty) {
      throw StateError('Le titre est obligatoire.');
    }
    final command = input.command.trim();
    if (command.isEmpty) {
      throw StateError('La commande ou le chemin est obligatoire.');
    }
    const modes = {'auto', 'exe', 'script', 'shell'};
    final mode = modes.contains(input.mode) ? input.mode : 'auto';
    final color =
        input.color.trim().isEmpty ? '#c4d35a' : input.color.trim();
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
    );
  }
}
