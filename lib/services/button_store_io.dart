import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../models/launcher_button.dart';

class ButtonStore {
  ButtonStore(this.file);

  final File file;
  static const _uuid = Uuid();

  static ButtonStore create() => ButtonStore(defaultFile());

  static File defaultFile() {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    return File(p.join(exeDir, 'data', 'buttons.json'));
  }

  Future<void> ensureSeeded() async {
    if (await file.exists()) return;
    await file.parent.create(recursive: true);
    final seed = await rootBundle.loadString('assets/buttons.example.json');
    await file.writeAsString(seed);
  }

  Future<List<LauncherButton>> read() async {
    await ensureSeeded();
    final json = jsonDecode(await file.readAsString());
    if (json is! List) return [];
    return json
        .whereType<Map>()
        .map((e) => LauncherButton.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> write(List<LauncherButton> buttons) async {
    await file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(
      encoder.convert(buttons.map((b) => b.toJson()).toList()),
    );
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
