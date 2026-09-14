import 'package:flutter/material.dart';

import '../services/app_settings_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/lava_lamp_backdrop.dart';

class OptionsScreen extends StatelessWidget {
  const OptionsScreen({super.key, required this.settings});

  final AppSettingsStore settings;

  static const swatches = [
    Color(0xFFC4D35A),
    Color(0xFFE07A5F),
    Color(0xFF7EB8DA),
    Color(0xFFD4A373),
    Color(0xFFB08D57),
    Color(0xFF9BBF8A),
    Color(0xFFC9A7EB),
    Color(0xFFF3EAD8),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: ColoredBox(color: AppColors.bg)),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.9, -1.1),
                  radius: 1.2,
                  colors: [Color(0xFF2A2418), Color(0x0014120E)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 24, 28),
              child: ListenableBuilder(
                listenable: settings,
                builder: (context, _) {
                  final current = settings.current;
                  final color = AppColors.parseHex(current.lavaColor);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RÉGLAGES',
                        style: AppText.outfit(
                          fontSize: 11,
                          letterSpacing: 1.8,
                          color: AppColors.muted,
                        ),
                      ),
                      Text(
                        'Options',
                        style: AppText.display(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: 560,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.card.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Lampe à lave dans la console',
                                style: AppText.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              subtitle: Text(
                                'Bulles discrètes derrière le journal',
                                style: AppText.outfit(fontSize: 13, color: AppColors.muted),
                              ),
                              activeThumbColor: AppColors.accentInk,
                              activeTrackColor: AppColors.accent,
                              value: current.lavaLamp,
                              onChanged: (v) => settings.update(current.copyWith(lavaLamp: v)),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'COULEUR',
                              style: AppText.outfit(
                                fontSize: 11,
                                letterSpacing: 1.4,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (final swatch in swatches)
                                  GestureDetector(
                                    onTap: () => settings.update(
                                      current.copyWith(lavaColor: AppColors.toHex(swatch)),
                                    ),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: swatch,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: color.toARGB32() == swatch.toARGB32()
                                              ? AppColors.ink
                                              : Colors.transparent,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: SizedBox(
                                height: 120,
                                width: double.infinity,
                                child: Stack(
                                  children: [
                                    const Positioned.fill(child: ColoredBox(color: AppColors.logBg)),
                                    if (current.lavaLamp)
                                      Positioned.fill(child: LavaLampBackdrop(color: color)),
                                    Center(
                                      child: Text(
                                        current.lavaLamp ? 'Aperçu' : 'Effet désactivé',
                                        style: AppText.mono(fontSize: 12, color: AppColors.logInk),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
