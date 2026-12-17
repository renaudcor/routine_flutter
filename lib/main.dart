import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';

import 'l10n/app_strings.dart';
import 'screens/app_shell.dart';
import 'services/app_settings_store.dart';
import 'services/button_store.dart';
import 'services/calendar_store.dart';
import 'services/process_launcher.dart';
import 'services/sequence_store.dart';
import 'services/todo_store.dart';
import 'theme/app_colors.dart';
import 'theme/app_text.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettingsStore.create();
  settings.load();
  runApp(
    RoutineApp(
      store: ButtonStore.create(),
      sequences: SequenceStore.create(),
      calendar: CalendarStore.create(),
      todos: TodoStore.create(),
      settings: settings,
      launcher: ProcessLauncher(),
    ),
  );
}

class RoutineApp extends StatelessWidget {
  const RoutineApp({
    super.key,
    required this.store,
    required this.sequences,
    required this.calendar,
    required this.todos,
    required this.settings,
    required this.launcher,
  });

  final ButtonStore store;
  final SequenceStore sequences;
  final CalendarStore calendar;
  final TodoStore todos;
  final AppSettingsStore settings;
  final ProcessLauncher launcher;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final strings = S(settings.current.language);
        S.active = strings;
        return SScope(
          strings: strings,
          child: MaterialApp(
            title: 'Routine',
            debugShowCheckedModeBanner: false,
            locale: Locale(strings.code),
            supportedLocales: [
              for (final code in AppLanguage.codes) Locale(code),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              FlutterQuillLocalizations.delegate,
            ],
            theme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: AppColors.bg,
              fontFamily: 'Segoe UI',
              colorScheme: const ColorScheme.dark(
                primary: AppColors.accent,
                onPrimary: AppColors.accentInk,
                surface: AppColors.card,
              ),
              useMaterial3: true,
            ),
            home: ColoredBox(
              color: AppColors.bg,
              child: Column(
                children: [
                  if (kIsWeb)
                    Material(
                      color: const Color(0xFF2A2418),
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Text(
                            strings.webPreview,
                            style: AppText.outfit(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: AppShell(
                      store: store,
                      sequences: sequences,
                      calendar: calendar,
                      todos: todos,
                      settings: settings,
                      launcher: launcher,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
