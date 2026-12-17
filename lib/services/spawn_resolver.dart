import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/launcher_button.dart';
import 'arg_parser.dart';
import 'reveal_path.dart';

export 'arg_parser.dart';

class SpawnResolver {
  static const _runExtensions = {
    '.exe',
    '.com',
    '.bat',
    '.cmd',
    '.ps1',
    '.py',
    '.js',
    '.mjs',
    '.vbs',
  };

  static SpawnSpec resolve(LauncherButton button, String extraArgs) {
    final allArgs = [
      ...ArgParser.parse(button.args),
      ...ArgParser.parse(extraArgs),
    ];
    final cmd = RevealPath.unquote(button.command);
    final ext = p.extension(cmd).toLowerCase();
    final cwd =
        button.cwd.trim().isNotEmpty && Directory(button.cwd).existsSync()
        ? button.cwd
        : null;

    var mode = const {'auto', 'exe', 'script', 'shell'}.contains(button.mode)
        ? button.mode
        : 'auto';

    if (_useFileAssociation(cmd, ext)) {
      return _startAssociated(cmd, allArgs, cwd);
    }

    if (mode == 'auto') {
      if (const {'.exe', '.com'}.contains(ext)) {
        mode = 'exe';
      } else if (_runExtensions.contains(ext)) {
        mode = 'script';
      } else {
        mode = 'shell';
      }
    }

    if (mode == 'exe') {
      return SpawnSpec(
        fileName: cmd,
        arguments: allArgs,
        workingDirectory: cwd,
      );
    }

    if (mode == 'script') {
      if (ext == '.ps1') {
        return SpawnSpec(
          fileName: 'powershell.exe',
          arguments: [
            '-NoProfile',
            '-ExecutionPolicy',
            'Bypass',
            '-File',
            cmd,
            ...allArgs,
          ],
          workingDirectory: cwd,
        );
      }
      if (ext == '.bat' || ext == '.cmd') {
        final line = [
          ArgParser.quoteIfNeeded(cmd),
          ...allArgs.map(ArgParser.quoteIfNeeded),
        ].join(' ');
        return SpawnSpec(
          fileName: Platform.environment['ComSpec'] ?? 'cmd.exe',
          arguments: ['/d', '/s', '/c', line],
          workingDirectory: cwd,
        );
      }
      if (ext == '.py') {
        return SpawnSpec(
          fileName: 'python',
          arguments: [cmd, ...allArgs],
          workingDirectory: cwd,
        );
      }
      if (ext == '.js' || ext == '.mjs') {
        return SpawnSpec(
          fileName: 'node',
          arguments: [cmd, ...allArgs],
          workingDirectory: cwd,
        );
      }
      if (ext == '.vbs') {
        return SpawnSpec(
          fileName: 'wscript.exe',
          arguments: [cmd, ...allArgs],
          workingDirectory: cwd,
        );
      }
    }

    final line = [
      ArgParser.quoteIfNeeded(cmd),
      ...allArgs.map(ArgParser.quoteIfNeeded),
    ].join(' ');
    return SpawnSpec(
      fileName: Platform.environment['ComSpec'] ?? 'cmd.exe',
      arguments: ['/d', '/s', '/c', line],
      workingDirectory: cwd,
    );
  }

  static bool _isUrl(String value) {
    return RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(value);
  }

  static bool _useFileAssociation(String path, String ext) {
    if (path.isEmpty) return false;
    if (_runExtensions.contains(ext)) return false;
    if (_isUrl(path)) return true;
    if (ext.isNotEmpty) return true;
    try {
      return Directory(path).existsSync() || File(path).existsSync();
    } catch (_) {
      return false;
    }
  }

  static SpawnSpec _startAssociated(
    String path,
    List<String> args,
    String? cwd,
  ) {
    if (_isUrl(path)) {
      return SpawnSpec(
        fileName: Platform.environment['ComSpec'] ?? 'cmd.exe',
        arguments: ['/c', 'start', 'Routine', path, ...args],
        workingDirectory: cwd,
        openAssociated: true,
      );
    }
    return SpawnSpec(
      fileName: 'explorer.exe',
      arguments: [path],
      workingDirectory: cwd,
      openAssociated: true,
    );
  }

  static String commandLine(SpawnSpec spec) {
    return [
      ArgParser.quoteIfNeeded(spec.fileName),
      ...spec.arguments.map(ArgParser.quoteIfNeeded),
    ].join(' ');
  }
}
