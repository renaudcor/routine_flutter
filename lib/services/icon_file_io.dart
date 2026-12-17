import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

Future<String?> pickAndStoreIcon({
  required String iconsDirectory,
  required String buttonId,
}) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const [
      'png',
      'jpg',
      'jpeg',
      'ico',
      'webp',
      'gif',
      'bmp',
    ],
  );
  final path = result?.files.single.path;
  if (path == null) return null;
  final dir = Directory(iconsDirectory);
  await dir.create(recursive: true);
  final ext = p.extension(path).toLowerCase();
  final dest = File(p.join(dir.path, '$buttonId$ext'));
  await File(path).copy(dest.path);
  return dest.path;
}
