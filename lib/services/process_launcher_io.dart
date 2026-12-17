import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../l10n/app_strings.dart';
import '../models/action_sequence.dart';
import '../models/launcher_button.dart';
import 'arg_slots.dart';
import 'log_line.dart';
import 'reveal_path.dart';
import 'spawn_resolver.dart';

export 'log_line.dart';

class ProcessLauncher extends ChangeNotifier {
  final _processes = <String, Process>{};
  final _uuid = const Uuid();
  bool _cancelled = false;

  String? currentRunId;
  String consoleTitle = '';
  bool running = false;
  bool canSendInput = false;
  bool stdinUnavailableNative = false;
  List<StdinPreset> currentStdinPresets = const [];
  final List<LogLine> lines = [];

  Future<int?> launch(
    LauncherButton button, {
    String extraArgs = '',
    bool resetLog = true,
    bool endRunning = true,
  }) async {
    _cancelled = false;
    final spec = SpawnResolver.resolve(button, extraArgs);
    final runId = _uuid.v4();
    currentRunId = runId;
    if (endRunning) consoleTitle = button.title;
    running = true;
    canSendInput = !button.usesNativeTerminal && !spec.openAssociated;
    stdinUnavailableNative = !canSendInput;
    currentStdinPresets = canSendInput ? button.stdinPresets : const [];
    if (resetLog) lines.clear();

    if (button.usesNativeTerminal && !spec.openAssociated) {
      return _launchNative(
        button,
        spec,
        runId,
        endRunning: endRunning,
        waitForExit: !endRunning,
      );
    }

    lines.add(
      LogLine(
        stream: 'system',
        text: '\$ ${spec.fileName} ${spec.arguments.join(' ')}\n',
      ),
    );
    notifyListeners();

    late final Process process;
    try {
      process = await Process.start(
        spec.fileName,
        spec.arguments,
        workingDirectory: spec.workingDirectory,
        runInShell: false,
      );
    } catch (e) {
      lines.add(LogLine(stream: 'stderr', text: '$e\n'));
      canSendInput = false;
      if (endRunning) running = false;
      notifyListeners();
      return 1;
    }

    _processes[runId] = process;
    _listen(process.stdout, runId, 'stdout');
    _listen(process.stderr, runId, 'stderr');
    final code = await process.exitCode;
    _processes.remove(runId);
    if (currentRunId == runId) {
      canSendInput = false;
      _append(runId, 'system', '\n[terminé, code $code]\n');
      if (endRunning) {
        running = false;
        notifyListeners();
      } else {
        notifyListeners();
      }
    }
    return _cancelled ? null : code;
  }

  Future<int?> _launchNative(
    LauncherButton button,
    SpawnSpec spec,
    String runId, {
    required bool endRunning,
    required bool waitForExit,
  }) async {
    final shell = Platform.environment['ComSpec'] ?? 'cmd.exe';
    final line = SpawnResolver.commandLine(spec);
    lines.add(LogLine(stream: 'system', text: 'Terminal Windows : $line\n'));
    notifyListeners();
    try {
      if (!waitForExit) {
        await Process.start(
          shell,
          ['/c', 'start', button.title, shell, '/k', line],
          workingDirectory: spec.workingDirectory,
          mode: ProcessStartMode.detached,
          runInShell: false,
        );
        lines.add(
          const LogLine(
            stream: 'system',
            text: '[ouvert dans un terminal Windows]\n',
          ),
        );
        canSendInput = false;
        if (endRunning) running = false;
        notifyListeners();
        return 0;
      }
      final process = await Process.start(
        shell,
        ['/k', line],
        workingDirectory: spec.workingDirectory,
        runInShell: false,
      );
      _processes[runId] = process;
      final code = await process.exitCode;
      _processes.remove(runId);
      canSendInput = false;
      lines.add(LogLine(stream: 'system', text: '\n[terminé, code $code]\n'));
      if (endRunning) running = false;
      notifyListeners();
      return _cancelled ? null : code;
    } catch (e) {
      lines.add(LogLine(stream: 'stderr', text: '$e\n'));
      canSendInput = false;
      if (endRunning) running = false;
      notifyListeners();
      return 1;
    }
  }

  Future<void> runSequence(
    ActionSequence sequence,
    List<LauncherButton> buttons,
  ) async {
    _cancelled = false;
    currentRunId = _uuid.v4();
    consoleTitle = sequence.title;
    running = true;
    lines
      ..clear()
      ..add(
        LogLine(
          stream: 'system',
          text:
              'Séquence « ${sequence.title} » — ${sequence.steps.length} étape(s)\n',
        ),
      );
    notifyListeners();

    int? previousCode;
    final byId = {for (final b in buttons) b.id: b};

    for (var i = 0; i < sequence.steps.length; i++) {
      if (_cancelled) {
        lines.add(
          const LogLine(stream: 'system', text: '\n[séquence arrêtée]\n'),
        );
        break;
      }
      final step = sequence.steps[i];
      if (i > 0 && !step.matches(previousCode)) {
        lines.add(
          LogLine(
            stream: 'system',
            text:
                '\n— étape ${i + 1} ignorée (${step.whenLabel}, code précédent $previousCode)\n',
          ),
        );
        notifyListeners();
        continue;
      }
      final button = byId[step.buttonId];
      if (button == null) {
        lines.add(
          LogLine(
            stream: 'stderr',
            text: '\n— étape ${i + 1} : bouton introuvable\n',
          ),
        );
        previousCode = 1;
        notifyListeners();
        continue;
      }
      lines.add(
        LogLine(
          stream: 'system',
          text:
              '\n— étape ${i + 1}/${sequence.steps.length} : ${button.title}\n',
        ),
      );
      notifyListeners();
      previousCode = await launch(
        button,
        extraArgs: ArgSlots.defaultExtra(button),
        resetLog: false,
        endRunning: false,
      );
      if (_cancelled) {
        lines.add(
          const LogLine(stream: 'system', text: '\n[séquence arrêtée]\n'),
        );
        break;
      }
    }

    if (!_cancelled) {
      lines.add(
        LogLine(
          stream: 'system',
          text: '\n[séquence terminée, dernier code $previousCode]\n',
        ),
      );
    }
    running = false;
    canSendInput = false;
    notifyListeners();
  }

  bool sendInput(String text) {
    final runId = currentRunId;
    if (!canSendInput || runId == null) return false;
    final process = _processes[runId];
    if (process == null) return false;
    try {
      process.stdin.writeln(text);
      process.stdin.flush();
      _append(runId, 'system', '> $text\n');
      return true;
    } catch (e) {
      _append(runId, 'stderr', 'Impossible d’envoyer la saisie : $e\n');
      return false;
    }
  }

  Future<void> revealInExplorer(LauncherButton button) async {
    var target = RevealPath.unquote(button.command);
    if (target.toLowerCase().endsWith('.lnk')) {
      target = await _shortcutTarget(target) ?? target;
    }
    if (target.isNotEmpty && await Directory(target).exists()) {
      await Process.start('explorer.exe', [target]);
      return;
    }
    if (target.isNotEmpty && await File(target).exists()) {
      await Process.start('explorer.exe', ['/select,', target]);
      return;
    }
    final cwd = RevealPath.unquote(button.cwd);
    if (cwd.isNotEmpty && await Directory(cwd).exists()) {
      await Process.start('explorer.exe', [cwd]);
      return;
    }
    throw StateError(S.active.cannotOpenLocation(button.title));
  }

  Future<String?> _shortcutTarget(String lnk) async {
    final escaped = lnk.replaceAll("'", "''");
    final result = await Process.run('powershell.exe', [
      '-NoProfile',
      '-Command',
      "(New-Object -ComObject WScript.Shell).CreateShortcut('$escaped').TargetPath",
    ]);
    if (result.exitCode != 0) return null;
    final out = '${result.stdout}'.trim();
    return out.isEmpty ? null : out;
  }

  Future<void> stop() async {
    _cancelled = true;
    canSendInput = false;
    final runId = currentRunId;
    if (runId == null) return;
    final process = _processes[runId];
    if (process == null) return;
    try {
      await Process.run('taskkill', [
        '/pid',
        '${process.pid}',
        '/t',
        '/f',
      ], runInShell: false);
    } catch (_) {
      process.kill(ProcessSignal.sigkill);
    }
  }

  void _listen(Stream<List<int>> stream, String runId, String name) {
    stream
        .transform(systemEncoding.decoder)
        .listen((text) => _append(runId, name, text), onError: (_) {});
  }

  void _append(String runId, String stream, String text) {
    if (currentRunId != runId) return;
    lines.add(LogLine(stream: stream, text: text));
    notifyListeners();
  }
}
