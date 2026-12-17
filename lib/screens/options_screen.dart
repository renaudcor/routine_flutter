import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/app_settings_store.dart';
import '../services/notes_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/lava_lamp_backdrop.dart';
import '../widgets/update_card.dart';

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
                  final s = S.of(context);
                  final current = settings.current;
                  final color = AppColors.parseHex(current.lavaColor);
                  final notesFolder = NotesStore.resolveFolder(current);
                  final customFolder = current.notesFolder.trim().isNotEmpty;
                  final language = AppLanguage.normalize(current.language);
                  return ListView(
                    children: [
                      Text(
                        s.settingsKicker,
                        style: AppText.outfit(
                          fontSize: 11,
                          letterSpacing: 1.8,
                          color: AppColors.muted,
                        ),
                      ),
                      Text(
                        s.navOptions,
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
                            Text(
                              s.language,
                              style: AppText.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (final code in AppLanguage.codes)
                                  _FlagButton(
                                    flag: AppLanguage.flags[code]!,
                                    label: AppLanguage.names[code]!,
                                    selected: language == code,
                                    onTap: () => settings.update(
                                      current.copyWith(language: code),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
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
                            Material(
                              color: Colors.transparent,
                              child: SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  s.lavaTitle,
                                  style: AppText.outfit(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                                subtitle: Text(
                                  s.lavaSubtitle,
                                  style: AppText.outfit(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                                activeThumbColor: AppColors.accentInk,
                                activeTrackColor: AppColors.accent,
                                value: current.lavaLamp,
                                onChanged: (v) => settings.update(
                                  current.copyWith(lavaLamp: v),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.colorKicker,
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
                                      current.copyWith(
                                        lavaColor: AppColors.toHex(swatch),
                                      ),
                                    ),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: swatch,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color:
                                              color.toARGB32() ==
                                                  swatch.toARGB32()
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
                                    const Positioned.fill(
                                      child: ColoredBox(color: AppColors.logBg),
                                    ),
                                    if (current.lavaLamp)
                                      Positioned.fill(
                                        child: LavaLampBackdrop(color: color),
                                      ),
                                    Center(
                                      child: Text(
                                        current.lavaLamp
                                            ? s.preview
                                            : s.effectOff,
                                        style: AppText.mono(
                                          fontSize: 12,
                                          color: AppColors.logInk,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const UpdateCard(),
                      const SizedBox(height: 18),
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
                            Text(
                              s.notes,
                              style: AppText.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.notesHint,
                              style: AppText.outfit(
                                fontSize: 13,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SelectableText(
                              notesFolder,
                              style: AppText.mono(
                                fontSize: 12,
                                color: AppColors.logInk,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (!kIsWeb)
                              Row(
                                children: [
                                  FilledButton(
                                    onPressed: () async {
                                      final dir = await FilePicker.platform
                                          .getDirectoryPath(
                                            dialogTitle: s.notesFolderDialog,
                                            initialDirectory: notesFolder,
                                          );
                                      if (dir == null || dir.trim().isEmpty) {
                                        return;
                                      }
                                      await settings.update(
                                        current.copyWith(
                                          notesFolder: dir.trim(),
                                        ),
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.accent,
                                      foregroundColor: AppColors.accentInk,
                                      shape: const StadiumBorder(),
                                    ),
                                    child: Text(s.browse),
                                  ),
                                  const SizedBox(width: 10),
                                  TextButton(
                                    onPressed: customFolder
                                        ? () => settings.update(
                                            current.copyWith(notesFolder: ''),
                                          )
                                        : null,
                                    child: Text(s.defaultFolder),
                                  ),
                                ],
                              )
                            else
                              Text(
                                s.webFolderUnavailable,
                                style: AppText.outfit(
                                  fontSize: 13,
                                  color: AppColors.muted,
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

class _FlagButton extends StatelessWidget {
  const _FlagButton({
    required this.flag,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String flag;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 72,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.accent.withValues(alpha: 0.18)
                  : AppColors.bg2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.accent : AppColors.line,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                Text(flag, style: const TextStyle(fontSize: 28, height: 1.1)),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: AppText.outfit(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.ink : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
