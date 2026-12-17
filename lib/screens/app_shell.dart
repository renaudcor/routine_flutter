import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/app_settings_store.dart';
import '../services/button_store.dart';
import '../services/calendar_store.dart';
import '../services/jira_client.dart';
import '../services/jira_store.dart';
import '../services/notes_navigator.dart';
import '../services/process_launcher.dart';
import '../services/sequence_store.dart';
import '../services/todo_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'calendar_screen.dart';
import 'home_screen.dart';
import 'jira_screen.dart';
import 'notes_screen.dart';
import 'options_screen.dart';
import 'todo_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.store,
    required this.sequences,
    required this.launcher,
    required this.calendar,
    required this.todos,
    required this.settings,
    this.jira,
    this.jiraClient,
  });

  final ButtonStore store;
  final SequenceStore sequences;
  final ProcessLauncher launcher;
  final CalendarStore calendar;
  final TodoStore todos;
  final AppSettingsStore settings;
  final JiraStore? jira;
  final JiraClient? jiraClient;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final _notesNav = NotesNavigator();

  @override
  void dispose() {
    _notesNav.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Row(
        children: [
          Material(
            color: AppColors.bg2,
            child: SafeArea(
              right: false,
              child: SizedBox(
                width: 92,
                child: Column(
                  children: [
                    const SizedBox(height: 18),
                    Text(
                      'R',
                      style: AppText.display(
                        fontSize: 26,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _SideTab(
                      icon: Icons.apps_rounded,
                      label: s.navRoutines,
                      selected: _index == 0,
                      onTap: () => setState(() => _index = 0),
                    ),
                    const SizedBox(height: 8),
                    _SideTab(
                      icon: Icons.calendar_view_week_rounded,
                      label: s.navAgenda,
                      selected: _index == 1,
                      onTap: () => setState(() => _index = 1),
                    ),
                    const SizedBox(height: 8),
                    _SideTab(
                      icon: Icons.view_kanban_outlined,
                      label: 'Jira',
                      selected: _index == 2,
                      onTap: () => setState(() => _index = 2),
                    ),
                    const SizedBox(height: 8),
                    _SideTab(
                      icon: Icons.sticky_note_2_outlined,
                      label: s.notes,
                      selected: _index == 3,
                      onTap: () => setState(() => _index = 3),
                    ),
                    const SizedBox(height: 8),
                    _SideTab(
                      icon: Icons.check_box_outlined,
                      label: 'ToDo',
                      selected: _index == 4,
                      onTap: () => setState(() => _index = 4),
                    ),
                    const Spacer(),
                    _SideTab(
                      icon: Icons.tune_rounded,
                      label: s.navOptions,
                      selected: _index == 5,
                      onTap: () => setState(() => _index = 5),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
          Expanded(
            child: IndexedStack(
              index: _index,
              children: [
                HomeScreen(
                  store: widget.store,
                  sequences: widget.sequences,
                  launcher: widget.launcher,
                  settings: widget.settings,
                ),
                CalendarScreen(
                  store: widget.calendar,
                  settings: widget.settings,
                  notesNav: _notesNav,
                  onOpenJournal: () => setState(() => _index = 3),
                ),
                JiraScreen(
                  store: widget.jira ?? JiraStore.create(),
                  client: widget.jiraClient ?? JiraClient(),
                ),
                NotesScreen(settings: widget.settings, notesNav: _notesNav),
                TodoScreen(store: widget.todos),
                OptionsScreen(settings: widget.settings),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SideTab extends StatelessWidget {
  const _SideTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.accent.withValues(alpha: 0.16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? AppColors.accent.withValues(alpha: 0.45)
                    : Colors.transparent,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: selected ? AppColors.accent : AppColors.muted,
                ),
                const SizedBox(height: 6),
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
