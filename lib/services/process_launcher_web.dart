import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../l10n/app_strings.dart';
import '../models/action_sequence.dart';
import '../models/launcher_button.dart';
import 'arg_slots.dart';
import 'log_line.dart';

export 'log_line.dart';

class ProcessLauncher extends ChangeNotifier {
  final _uuid = const Uuid();
  Timer? _fakeDone;
  Completer<int?>? _waiting;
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
    _fakeDone?.cancel();
    _waiting?.complete(null);
    _cancelled = false;
    final runId = _uuid.v4();
    currentRunId = runId;
    if (endRunning) consoleTitle = button.title;
    running = true;
    canSendInput = !button.usesNativeTerminal;
    stdinUnavailableNative = !canSendInput;
    currentStdinPresets = canSendInput ? button.stdinPresets : const [];
    final extra = extraArgs.trim().isEmpty ? '' : ' $extraArgs';
    if (resetLog) lines.clear();
    if (resetLog) {
      lines.add(
        const LogLine(
          stream: 'system',
          text: '[preview web] Les processus ne sont lancés que dans l’app Windows.\n',
        ),
      );
    }
    lines.add(
      LogLine(
        stream: 'stdout',
        text: button.usesNativeTerminal
            ? 'Simulation terminal Windows : ${button.command}$extra\n'
            : 'Simulation : ${button.command}$extra\n',
      ),
    );
    notifyListeners();

    final waiting = Completer<int?>();
    _waiting = waiting;
    _fakeDone = Timer(const Duration(milliseconds: 500), () {
      if (currentRunId != runId) return;
      lines.add(const LogLine(stream: 'system', text: '\n[simulé, code 0]\n'));
      canSendInput = false;
      if (endRunning) running = false;
      notifyListeners();
      if (!waiting.isCompleted) waiting.complete(_cancelled ? null : 0);
    });
    return waiting.future;
  }

  Future<void> runSequence(
    ActionSequence sequence,
    List<LauncherButton> buttons,
  ) async {
    _cancelled = false;
    consoleTitle = sequence.title;
    running = true;
    lines
      ..clear()
      ..add(
        const LogLine(
          stream: 'system',
          text: '[preview web] Séquence simulée (toujours code 0).\n',
        ),
      );
    notifyListeners();

    int? previousCode;
    final byId = {for (final b in buttons) b.id: b};
    for (var i = 0; i < sequence.steps.length; i++) {
      if (_cancelled) break;
      final step = sequence.steps[i];
      if (i > 0 && !step.matches(previousCode)) {
        lines.add(
          LogLine(
            stream: 'system',
            text: '\n— étape ${i + 1} ignorée (${step.whenLabel})\n',
          ),
        );
        notifyListeners();
        continue;
      }
      final button = byId[step.buttonId];
      if (button == null) {
        previousCode = 1;
        continue;
      }
      lines.add(
        LogLine(
          stream: 'system',
          text: '\n— étape ${i + 1} : ${button.title}\n',
        ),
      );
      notifyListeners();
      previousCode = await launch(
        button,
        extraArgs: ArgSlots.defaultExtra(button),
        resetLog: false,
        endRunning: false,
      );
      if (_cancelled) break;
    }
    running = false;
    canSendInput = false;
    notifyListeners();
  }

  bool sendInput(String text) {
    if (!canSendInput) return false;
    lines.add(LogLine(stream: 'system', text: '> $text\n'));
    notifyListeners();
    return true;
  }

  Future<void> revealInExplorer(LauncherButton button) async {
    throw StateError(S.active.explorerDesktopOnly);
  }

  Future<void> stop() async {
    _cancelled = true;
    _fakeDone?.cancel();
    running = false;
    canSendInput = false;
    if (_waiting != null && !_waiting!.isCompleted) {
      _waiting!.complete(null);
    }
    lines.add(const LogLine(stream: 'system', text: '\n[arrêté]\n'));
    notifyListeners();
  }
}
