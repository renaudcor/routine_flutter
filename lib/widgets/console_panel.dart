import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/process_launcher.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'lava_lamp_backdrop.dart';

class ConsolePanel extends StatelessWidget {
  const ConsolePanel({
    super.key,
    required this.launcher,
    required this.logKey,
    this.lavaLamp = true,
    this.lavaColor = AppColors.accent,
  });

  final ProcessLauncher launcher;
  final GlobalKey logKey;
  final bool lavaLamp;
  final Color lavaColor;

  Color _color(String stream) {
    return switch (stream) {
      'stderr' => AppColors.danger,
      'system' => AppColors.system,
      _ => AppColors.logInk,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final title = launcher.consoleTitle.trim().isEmpty
        ? t.waiting
        : launcher.consoleTitle;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            blurRadius: 60,
            offset: Offset(0, 24),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.logKicker,
                      style: AppText.outfit(
                        fontSize: 11,
                        letterSpacing: 1.8,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: AppText.display(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              if (launcher.running)
                OutlinedButton(
                  onPressed: launcher.stop,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: Color(0x59E07A5F)),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(t.stop),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: ColoredBox(color: AppColors.logBg),
                  ),
                  if (lavaLamp)
                    Positioned.fill(child: LavaLampBackdrop(color: lavaColor)),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: SingleChildScrollView(
                        key: logKey,
                        reverse: false,
                        child: SelectableText.rich(
                          TextSpan(
                            children: [
                              for (final line in launcher.lines)
                                TextSpan(
                                  text: line.text,
                                  style: AppText.mono(
                                    fontSize: 12,
                                    height: 1.55,
                                    color: _color(line.stream),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (launcher.running) ...[
            const SizedBox(height: 10),
            if (launcher.canSendInput)
              _StdinBar(launcher: launcher)
            else if (launcher.stdinUnavailableNative)
              Text(
                t.nativeInputUnavailable,
                style: AppText.outfit(fontSize: 12, color: AppColors.muted),
              ),
          ],
        ],
      ),
    );
  }
}

class _StdinBar extends StatefulWidget {
  const _StdinBar({required this.launcher});

  final ProcessLauncher launcher;

  @override
  State<_StdinBar> createState() => _StdinBarState();
}

class _StdinBarState extends State<_StdinBar> {
  late final TextEditingController _input;

  @override
  void initState() {
    super.initState();
    _input = TextEditingController();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send([String? value]) {
    final text = (value ?? _input.text);
    widget.launcher.sendInput(text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final presets = widget.launcher.currentStdinPresets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (presets.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final preset in presets)
                ActionChip(
                  label: Text(preset.display),
                  backgroundColor: AppColors.bg,
                  side: const BorderSide(color: AppColors.line),
                  labelStyle: const TextStyle(color: AppColors.ink),
                  onPressed: () => _send(preset.value),
                ),
            ],
          ),
        if (presets.isNotEmpty) const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                style: AppText.mono(fontSize: 13, color: AppColors.logInk),
                decoration: InputDecoration(
                  hintText: t.replyHint,
                  hintStyle: AppText.mono(fontSize: 13, color: AppColors.muted),
                  filled: true,
                  fillColor: AppColors.logBg,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                ),
                onSubmitted: _send,
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => _send(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.accentInk,
              ),
              child: Text(t.send),
            ),
          ],
        ),
      ],
    );
  }
}
