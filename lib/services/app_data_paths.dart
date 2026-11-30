import 'dart:io';

import 'package:path/path.dart' as p;

/// Données utilisateur hors du dossier de l’exe, pour survivre aux mises à jour
/// et rester locales à la machine / au compte Windows.
class AppDataPaths {
  static const folderName = 'Routine';

  static Directory root() {
    final appData = Platform.environment['APPDATA'];
    if (appData != null && appData.trim().isNotEmpty) {
      return Directory(p.join(appData, folderName));
    }
    return Directory(
      p.join(File(Platform.resolvedExecutable).parent.path, 'userdata'),
    );
  }

  static Directory legacyInstallData() {
    return Directory(
      p.join(File(Platform.resolvedExecutable).parent.path, 'data'),
    );
  }

  static File buttonsFile() => File(p.join(root().path, 'buttons.json'));
  static File sequencesFile() => File(p.join(root().path, 'sequences.json'));
  static File calendarFile() => File(p.join(root().path, 'calendar.json'));
  static File todosFile() => File(p.join(root().path, 'todos.json'));
  static File jiraFile() => File(p.join(root().path, 'jira.json'));
  static File settingsFile() => File(p.join(root().path, 'settings.json'));
  static Directory iconsDir() => Directory(p.join(root().path, 'icons'));
  static Directory notesDir() => Directory(p.join(root().path, 'notes'));

  /// Copie une ancienne sauvegarde collée à l’exe, puis la retire du dossier
  /// d’install pour qu’elle ne voyage plus avec un zip / une mise à jour.
  static Future<void> migrateFile(File dest, String fileName) async {
    if (await dest.exists()) return;
    final legacy = File(p.join(legacyInstallData().path, fileName));
    if (!await legacy.exists()) return;
    await dest.parent.create(recursive: true);
    await legacy.copy(dest.path);
    try {
      await legacy.delete();
    } catch (_) {}
  }

  static Future<void> migrateIcons() async {
    final dest = iconsDir();
    if (await dest.exists() && await dest.list().any((e) => e is File)) {
      return;
    }
    final legacy = Directory(p.join(legacyInstallData().path, 'icons'));
    if (!await legacy.exists()) return;
    await dest.create(recursive: true);
    await for (final entity in legacy.list()) {
      if (entity is File) {
        await entity.copy(p.join(dest.path, p.basename(entity.path)));
      }
    }
    try {
      await legacy.delete(recursive: true);
    } catch (_) {}
  }
}
