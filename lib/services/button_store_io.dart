import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../models/button_catalog.dart';
import '../models/launcher_button.dart';
import 'button_rules.dart';
import 'app_data_paths.dart';

class ButtonStore {
  ButtonStore(this.file);

  final File file;

  static ButtonStore create() => ButtonStore(AppDataPaths.buttonsFile());

  Directory get iconsDir => AppDataPaths.iconsDir();

  Future<void> ensureSeeded() async {
    await AppDataPaths.migrateFile(file, 'buttons.json');
    await AppDataPaths.migrateIcons();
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
