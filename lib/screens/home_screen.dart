import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/action_sequence.dart';
import '../models/button_catalog.dart';
import '../models/button_section.dart';
import '../models/launcher_button.dart';
import '../services/app_settings_store.dart';
import '../services/button_store.dart';
import '../services/process_launcher.dart';
import '../services/sequence_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/button_tile.dart';
import '../widgets/console_panel.dart';
import '../widgets/double_outline.dart';
import '../widgets/editor_dialog.dart';
import '../widgets/sequence_editor_dialog.dart';
import '../widgets/sequence_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.sequences,
    required this.launcher,
    required this.settings,
  });

  final ButtonStore store;
  final SequenceStore sequences;
  final ProcessLauncher launcher;
  final AppSettingsStore settings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  ButtonCatalog _catalog = ButtonCatalog();
  List<ActionSequence> _sequences = [];
  String? _error;
  final _logKey = GlobalKey();
  late final AnimationController _newButtonGlow;
  late final Animation<double> _newButtonGlowT;

  @override
  void initState() {
    super.initState();
    _newButtonGlow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _newButtonGlowT = CurvedAnimation(
      parent: _newButtonGlow,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    widget.launcher.addListener(_onLauncher);
    _load();
  }

  @override
  void dispose() {
    _newButtonGlow.dispose();
    widget.launcher.removeListener(_onLauncher);
    super.dispose();
  }

  void _onLauncher() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    try {
      final catalog = await widget.store.read();
      final sequences = await widget.sequences.read();
      setState(() {
        _catalog = catalog;
        _sequences = sequences;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = '$e');
    }
  }

  Future<void> _launch(LauncherButton button, {String extraArgs = ''}) async {
    if (button.confirm) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(
            'Lancer « ${button.title} » ?',
            style: AppText.display(color: AppColors.ink),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler', style: TextStyle(color: AppColors.ink)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.accentInk,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Lancer'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }

    var extra = extraArgs;
    if (button.askArgs && extra.isEmpty) {
      final asked = await _askExtraArgs(button);
      if (asked == null || !mounted) return;
      extra = asked;
    }

    try {
      await widget.launcher.launch(button, extraArgs: extra);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<String?> _askExtraArgs(LauncherButton button) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(
          'Arguments supplémentaires',
          style: AppText.display(color: AppColors.ink),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(button.title, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              style: const TextStyle(color: AppColors.ink),
              decoration: InputDecoration(
                hintText: 'arguments…',
                hintStyle: const TextStyle(color: AppColors.muted),
                filled: true,
                fillColor: AppColors.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.line),
                ),
              ),
              onSubmitted: (v) => Navigator.pop(ctx, v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler', style: TextStyle(color: AppColors.ink)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.accentInk,
            ),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Lancer'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _edit(LauncherButton? existing) async {
    final result = await showDialog<Object>(
      context: context,
      builder: (_) => EditorDialog(
        existing: existing,
        sections: _catalog.sections,
        iconsDirectory: widget.store.iconsDirectory(),
      ),
    );
    if (!mounted || result == null) return;
    try {
      if (result == 'delete' && existing != null) {
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.card,
            title: Text(
              'Supprimer ce bouton ?',
              style: AppText.display(color: AppColors.ink),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler', style: TextStyle(color: AppColors.ink)),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Supprimer'),
              ),
            ],
          ),
        );
        if (ok != true) return;
        if (!mounted) return;
        _catalog.remove(existing.id);
      } else if (result is LauncherButton) {
        _catalog.upsert(result);
      }
      await widget.store.write(_catalog);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _persistCatalog() async {
    try {
      await widget.store.write(_catalog);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _newSection() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text('Nouvelle section', style: AppText.display(color: AppColors.ink)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.ink),
          decoration: InputDecoration(
            hintText: 'Nom de la section',
            hintStyle: const TextStyle(color: AppColors.muted),
            filled: true,
            fillColor: AppColors.bg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.line),
            ),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler', style: TextStyle(color: AppColors.ink)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.accentInk,
            ),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Créer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty || !mounted) return;
    _catalog.addSection(ButtonSection(id: const Uuid().v4(), title: name.trim()));
    await _persistCatalog();
  }

  Future<void> _renameSection(ButtonSection section) async {
    final controller = TextEditingController(text: section.title);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text('Renommer la section', style: AppText.display(color: AppColors.ink)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.ink),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler', style: TextStyle(color: AppColors.ink)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.accentInk,
            ),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty || !mounted) return;
    _catalog.renameSection(section.id, name);
    await _persistCatalog();
  }

  Future<void> _deleteSection(ButtonSection section) async {
    if (section.id == ButtonSection.generalId) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(
          'Supprimer « ${section.title} » ? Les boutons iront dans Général.',
          style: AppText.display(color: AppColors.ink, fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler', style: TextStyle(color: AppColors.ink)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _catalog.removeSection(section.id);
    await _persistCatalog();
  }

  Future<void> _runSequence(ActionSequence sequence) async {
    if (sequence.confirm) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(
            'Lancer la séquence « ${sequence.title} » ?',
            style: AppText.display(color: AppColors.ink),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler', style: TextStyle(color: AppColors.ink)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.accentInk,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Lancer'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    try {
      await widget.launcher.runSequence(sequence, _catalog.buttons);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _editSequence(ActionSequence? existing) async {
    final result = await showDialog<Object>(
      context: context,
      builder: (_) => SequenceEditorDialog(existing: existing, buttons: _catalog.buttons),
    );
    if (!mounted || result == null) return;
    try {
      final sequences = [..._sequences];
      if (result == 'delete' && existing != null) {
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.card,
            title: Text(
              'Supprimer cette séquence ?',
              style: AppText.display(color: AppColors.ink),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler', style: TextStyle(color: AppColors.ink)),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Supprimer'),
              ),
            ],
          ),
        );
        if (ok != true) return;
        if (!mounted) return;
        sequences.removeWhere((s) => s.id == existing.id);
      } else if (result is ActionSequence) {
        final index = sequences.indexWhere((s) => s.id == result.id);
        if (index >= 0) {
          sequences[index] = result;
        } else {
          sequences.add(result);
        }
      }
      await widget.sequences.write(sequences);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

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
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _newButtonGlowT,
              builder: (context, _) => _GreenCornerGlow(t: _newButtonGlowT.value),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 920;
                  final header = _Header(
                    onRefresh: _load,
                    onNew: () => _edit(null),
                    onNewHover: (hovered) {
                      if (hovered) {
                        _newButtonGlow.forward();
                      } else {
                        _newButtonGlow.reverse();
                      }
                    },
                  );
                  final board = _Board(
                    catalog: _catalog,
                    sequences: _sequences,
                    error: _error,
                    onLaunch: _launch,
                    onEdit: (b) => _edit(b),
                    onRunSequence: _runSequence,
                    onEditSequence: (s) => _editSequence(s),
                    onNewSequence: () => _editSequence(null),
                    onNewSection: _newSection,
                    onToggleSection: (s) async {
                      _catalog.toggleCollapsed(s.id);
                      await _persistCatalog();
                    },
                    onRenameSection: _renameSection,
                    onDeleteSection: _deleteSection,
                    onDropButton: (id, sectionId, index) async {
                      _catalog.moveButton(id, sectionId: sectionId, toIndex: index);
                      await _persistCatalog();
                    },
                  );
                  final console = ListenableBuilder(
                    listenable: widget.settings,
                    builder: (context, _) {
                      final opts = widget.settings.current;
                      return ConsolePanel(
                        launcher: widget.launcher,
                        logKey: _logKey,
                        lavaLamp: opts.lavaLamp,
                        lavaColor: AppColors.parseHex(opts.lavaColor),
                      );
                    },
                  );
                  if (wide) {
                    return Column(
                      children: [
                        header,
                        const SizedBox(height: 28),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 14, child: board),
                              const SizedBox(width: 18),
                              Expanded(flex: 9, child: console),
                            ],
                          ),
                        ),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      header,
                      const SizedBox(height: 20),
                      Expanded(flex: 3, child: board),
                      const SizedBox(height: 18),
                      Expanded(flex: 2, child: console),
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

class _GreenCornerGlow extends StatelessWidget {
  const _GreenCornerGlow({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    final glow = Color.lerp(
      const Color.fromARGB(255, 48, 63, 32),
      const Color(0xFF5A6E28),
      t,
    )!;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(1.12 + 0.01 * t, -1.02 - 0.01 * t),
          radius: 1.0 - 0.35 * t,
          colors: [glow, const Color(0x0014120E)],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.onRefresh,
    required this.onNew,
    required this.onNewHover,
  });

  final VoidCallback onRefresh;
  final VoidCallback onNew;
  final ValueChanged<bool> onNewHover;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LANCEUR LOCAL',
                style: AppText.outfit(
                  fontSize: 11,
                  letterSpacing: 1.8,
                  color: AppColors.muted,
                ),
              ),
              Text(
                'Routine',
                style: AppText.display(
                  fontSize: 42,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.8,
                  color: AppColors.ink,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
        DoubleOutlineHover(
          child: OutlinedButton(
            onPressed: onRefresh,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ink,
              side: const BorderSide(color: AppColors.line),
              shape: const StadiumBorder(),
            ),
            child: const Text('Actualiser'),
          ),
        ),
        const SizedBox(width: 10),
        MouseRegion(
          onEnter: (_) => onNewHover(true),
          onExit: (_) => onNewHover(false),
          child: FilledButton(
            onPressed: onNew,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.accentInk,
              shape: const StadiumBorder(),
            ),
            child: const Text('Nouveau bouton'),
          ),
        ),
      ],
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({
    required this.catalog,
    required this.sequences,
    required this.error,
    required this.onLaunch,
    required this.onEdit,
    required this.onRunSequence,
    required this.onEditSequence,
    required this.onNewSequence,
    required this.onNewSection,
    required this.onToggleSection,
    required this.onRenameSection,
    required this.onDeleteSection,
    required this.onDropButton,
  });

  final ButtonCatalog catalog;
  final List<ActionSequence> sequences;
  final String? error;
  final void Function(LauncherButton) onLaunch;
  final void Function(LauncherButton) onEdit;
  final void Function(ActionSequence) onRunSequence;
  final void Function(ActionSequence) onEditSequence;
  final VoidCallback onNewSequence;
  final VoidCallback onNewSection;
  final void Function(ButtonSection) onToggleSection;
  final void Function(ButtonSection) onRenameSection;
  final void Function(ButtonSection) onDeleteSection;
  final void Function(String id, String sectionId, int index) onDropButton;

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
      child: error != null
          ? Center(
              child: Text(error!, style: const TextStyle(color: AppColors.danger)),
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'BOUTONS',
                          style: AppText.outfit(
                            fontSize: 11,
                            letterSpacing: 1.8,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: onNewSection,
                        child: Text(
                          'Nouvelle section',
                          style: AppText.outfit(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final section in catalog.sections) ..._sectionSlivers(section),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'SÉQUENCES',
                          style: AppText.outfit(
                            fontSize: 11,
                            letterSpacing: 1.8,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: onNewSequence,
                        child: Text(
                          'Nouvelle séquence',
                          style: AppText.outfit(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                if (sequences.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Text(
                        catalog.buttons.isEmpty
                            ? 'Créez d’abord des boutons, puis enchaînez-les ici.'
                            : 'Aucune séquence. Reliez plusieurs boutons : le suivant ne part que lorsque le précédent est terminé.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ),
                  )
                else
                  SliverGrid(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 280,
                      mainAxisExtent: 148,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final s = sequences[i];
                        return SequenceTile(
                          sequence: s,
                          buttons: catalog.buttons,
                          onLaunch: () => onRunSequence(s),
                          onEdit: () => onEditSequence(s),
                        );
                      },
                      childCount: sequences.length,
                    ),
                  ),
              ],
            ),
    );
  }

  List<Widget> _sectionSlivers(ButtonSection section) {
    final items = catalog.inSection(section.id);
    return [
      SliverToBoxAdapter(
        child: DragTarget<String>(
          onWillAcceptWithDetails: (details) => true,
          onAcceptWithDetails: (details) =>
              onDropButton(details.data, section.id, items.length),
          builder: (context, candidate, _) {
            return Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: candidate.isNotEmpty
                    ? Border.all(color: AppColors.accent)
                    : null,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => onToggleSection(section),
                    icon: Icon(
                      section.collapsed ? Icons.expand_more : Icons.expand_less,
                      color: AppColors.ink,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${section.title} (${items.length})',
                      style: AppText.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Renommer',
                    onPressed: () => onRenameSection(section),
                    icon: const Icon(Icons.edit, size: 18, color: AppColors.muted),
                  ),
                  if (section.id != ButtonSection.generalId)
                    IconButton(
                      tooltip: 'Supprimer la section',
                      onPressed: () => onDeleteSection(section),
                      icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      if (!section.collapsed)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ButtonReorderGrid(
              sectionId: section.id,
              items: items,
              onLaunch: onLaunch,
              onEdit: onEdit,
              onDropButton: onDropButton,
            ),
          ),
        ),
    ];
  }
}

class _ButtonReorderGrid extends StatefulWidget {
  const _ButtonReorderGrid({
    required this.sectionId,
    required this.items,
    required this.onLaunch,
    required this.onEdit,
    required this.onDropButton,
  });

  final String sectionId;
  final List<LauncherButton> items;
  final void Function(LauncherButton) onLaunch;
  final void Function(LauncherButton) onEdit;
  final void Function(String id, String sectionId, int index) onDropButton;

  @override
  State<_ButtonReorderGrid> createState() => _ButtonReorderGridState();
}

class _ButtonReorderGridState extends State<_ButtonReorderGrid> {
  String? _draggingId;
  int? _gap;

  void _dropAtGap(String id, int gap) {
    final from = widget.items.indexWhere((b) => b.id == id);
    final to = ButtonCatalog.insertIndex(from: from, gap: gap);
    widget.onDropButton(id, widget.sectionId, to);
    if (!mounted) return;
    setState(() {
      _draggingId = null;
      _gap = null;
    });
  }

  Widget _handle(LauncherButton button) {
    return Draggable<String>(
      data: button.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      onDragStarted: () => setState(() {
        _draggingId = button.id;
        _gap = null;
      }),
      onDraggableCanceled: (_, __) {
        if (!mounted) return;
        setState(() {
          _draggingId = null;
          _gap = null;
        });
      },
      feedback: Material(
        color: Colors.transparent,
        child: Transform.translate(
          offset: const Offset(-12, -24),
          child: SizedBox(
            width: 220,
            height: 140,
            child: Opacity(
              opacity: 0.9,
              child: ButtonTile(button: button, onLaunch: () {}, onEdit: () {}),
            ),
          ),
        ),
      ),
      childWhenDragging: const SizedBox(width: 22, height: 48),
      child: const Tooltip(
        message: 'Glisser pour réordonner',
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, 16, 4, 16),
            child: Icon(Icons.drag_indicator, size: 22, color: AppColors.muted),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final dragging = _draggingId != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        const runSpacing = 12.0;
        const minTile = 220.0;
        final gapW = dragging ? 24.0 : 14.0;
        final columns =
            ((constraints.maxWidth - gapW) / (minTile + gapW)).floor().clamp(1, 8);
        final rows = <List<int>>[];
        for (var i = 0; i < items.length; i += columns) {
          rows.add([
            for (var j = i; j < i + columns && j < items.length; j++) j,
          ]);
        }
        if (rows.isEmpty) return const SizedBox.shrink();
        return Column(
          children: [
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: runSpacing),
                child: SizedBox(
                  height: 156,
                  child: Row(
                    children: [
                      for (final i in row) ...[
                        _InsertSlot(
                          width: gapW,
                          active: dragging && _gap == i,
                          onHover: () {
                            if (_gap == i) return;
                            setState(() => _gap = i);
                          },
                          onDrop: (id) => _dropAtGap(id, i),
                        ),
                        Expanded(
                          child: Opacity(
                            opacity: items[i].id == _draggingId ? 0.35 : 1,
                            child: ButtonTile(
                              button: items[i],
                              onLaunch: () => widget.onLaunch(items[i]),
                              onEdit: () => widget.onEdit(items[i]),
                              dragHandle: _handle(items[i]),
                            ),
                          ),
                        ),
                      ],
                      _InsertSlot(
                        width: gapW,
                        active: dragging && _gap == row.last + 1,
                        onHover: () {
                          if (_gap == row.last + 1) return;
                          setState(() => _gap = row.last + 1);
                        },
                        onDrop: (id) => _dropAtGap(id, row.last + 1),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _InsertSlot extends StatelessWidget {
  const _InsertSlot({
    required this.width,
    required this.active,
    required this.onHover,
    required this.onDrop,
  });

  final double width;
  final bool active;
  final VoidCallback onHover;
  final void Function(String id) onDrop;

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) => true,
      onMove: (_) => onHover(),
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidate, _) {
        final lit = active || candidate.isNotEmpty;
        return SizedBox(
          width: width,
          height: 156,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              width: lit ? 4 : 0,
              height: lit ? 128 : 0,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(99),
                boxShadow: lit
                    ? [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.5),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        );
      },
    );
  }
}

