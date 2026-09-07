import 'dart:io';

import 'package:flutter/material.dart';

ImageProvider? localFileImage(String path) {
  if (path.trim().isEmpty) return null;
  final file = File(path);
  if (!file.existsSync()) return null;
  return FileImage(file);
}
