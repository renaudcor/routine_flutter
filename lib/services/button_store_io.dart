import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../models/button_catalog.dart';
import '../models/launcher_button.dart';
import 'button_rules.dart';

class ButtonStore {
  ButtonStore(this.file);

  final File file;

  static ButtonStore create() => ButtonStore(defaultFile());

  static File defaultFile() {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    return File(p.join(exeDir, 'data', 'buttons.json'));
  }

  Directory get iconsDir => Directory(p.join(file.parent.path, 'icons'));

  Future<void> ensureSeeded() async {
    if (await file.exists()) return;
    await file.parent.create(recursive: true);
    final seed = await rootBundle.loadString('assets/buttons.example.json');
    await file.writeAsString(seed);
  }

  Future<ButtonCatalog> read() async {
    await ensureSeeded();
    return ButtonCatalog.fromJson(jsonDecode(await file.readAsString()));
  }

  Future<void> write(ButtonCatalog catalog) async {
    catalog.normalize();
    await file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(catalog.toJson()));
  }

  String? iconsDirectory() => iconsDir.path;

  static LauncherButton sanitize(LauncherButton input, {String? existingId}) {
    return ButtonRules.sanitize(input, existingId: existingId);
  }
}
