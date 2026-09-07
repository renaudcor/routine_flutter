import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/button_catalog.dart';
import '../models/launcher_button.dart';
import 'button_rules.dart';

class ButtonStore {
  ButtonStore();

  ButtonCatalog? _memory;

  static ButtonStore create() => ButtonStore();

  Future<ButtonCatalog> read() async {
    if (_memory != null) return _memory!;
    final seed = await rootBundle.loadString('assets/buttons.example.json');
    _memory = ButtonCatalog.fromJson(jsonDecode(seed));
    return _memory!;
  }

  Future<void> write(ButtonCatalog catalog) async {
    catalog.normalize();
    _memory = catalog;
  }

  String? iconsDirectory() => null;

  static LauncherButton sanitize(LauncherButton input, {String? existingId}) {
    return ButtonRules.sanitize(input, existingId: existingId);
  }
}
