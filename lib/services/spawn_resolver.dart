import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/launcher_button.dart';
import 'arg_parser.dart';

export 'arg_parser.dart';

class SpawnResolver {
  static SpawnSpec resolve(LauncherButton button, String extraArgs) {
    final allArgs = [
      ...ArgParser.parse(button.args),
      ...ArgParser.parse(extraArgs),
    ];
    final cmd = button.command;
    final ext = p.extension(cmd).toLowerCase();
    final cwd = button.cwd.trim().isNotEmpty && Directory(button.cwd).existsSync()
        ? button.cwd
        : null;

    var mode = const {'auto', 'exe', 'script', 'shell'}.contains(button.mode)
        ? button.mode
        : 'auto';

    if (mode == 'auto') {
      if (const {'.exe', '.com', '.msc'}.contains(ext)) {
        mode = 'exe';
      } else if (const {'.ps1', '.bat', '.cmd', '.py', '.js', '.mjs', '.vbs'}
          .contains(ext)) {
        mode = 'script';
      } else {
        mode = 'shell';
      }
    }

    if (mode == 'exe') {
      return SpawnSpec(fileName: cmd, arguments: allArgs, workingDirectory: cwd);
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
        return SpawnSpec(
          fileName: Platform.environment['ComSpec'] ?? 'cmd.exe',
          arguments: ['/c', cmd, ...allArgs],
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

  static String commandLine(SpawnSpec spec) {
    return [
      ArgParser.quoteIfNeeded(spec.fileName),
      ...spec.arguments.map(ArgParser.quoteIfNeeded),
    ].join(' ');
  }
}
