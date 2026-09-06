import 'package:flutter/material.dart';

import '../services/process_launcher.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class ConsolePanel extends StatelessWidget {
  const ConsolePanel({
    super.key,
    required this.launcher,
    required this.logKey,
  });

  final ProcessLauncher launcher;
  final GlobalKey logKey;

  Color _color(String stream) {
    return switch (stream) {
      'stderr' => AppColors.danger,
      'system' => AppColors.system,
      _ => AppColors.logInk,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(color: Color(0x59000000), blurRadius: 60, offset: Offset(0, 24)),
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
                      'JOURNAL',
                      style: AppText.outfit(
                        fontSize: 11,
                        letterSpacing: 1.8,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      launcher.consoleTitle,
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
                  child: const Text('Arrêter'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              key: logKey,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.logBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: SingleChildScrollView(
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
    );
  }
}
