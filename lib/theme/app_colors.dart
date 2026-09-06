import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF14120E);
  static const bg2 = Color(0xFF1C1914);
  static const ink = Color(0xFFF3EAD8);
  static const muted = Color(0xFFA39882);
  static const line = Color(0x1AF3EAD8);
  static const accent = Color(0xFFC4D35A);
  static const outlineRetroIn = Color.fromARGB(255, 224, 135, 18);
  static const outlineRetroOut = Color.fromARGB(255, 246, 247, 244);
  static const accentInk = Color(0xFF1A1C10);
  static const danger = Color(0xFFE07A5F);
  static const card = Color(0xFF221E17);
  static const logBg = Color(0xFF0E0D0A);
  static const logInk = Color(0xFFD9D0BB);
  static const system = Color(0xFF8EA05A);

  static Color parseHex(String value, {Color fallback = accent}) {
    var hex = value.trim();
    if (hex.startsWith('#')) hex = hex.substring(1);
    if (hex.length == 6) hex = 'FF$hex';
    if (hex.length != 8) return fallback;
    final n = int.tryParse(hex, radix: 16);
    return n == null ? fallback : Color(n);
  }

  static String toHex(Color color) {
    final v = color.toARGB32() & 0xFFFFFF;
    return '#${v.toRadixString(16).padLeft(6, '0')}';
  }
}
