import 'button_section.dart';
import 'launcher_button.dart';

class ButtonCatalog {
  ButtonCatalog({List<ButtonSection>? sections, List<LauncherButton>? buttons})
    : sections = sections ?? [ButtonSection.general],
      buttons = buttons ?? [];

  List<ButtonSection> sections;
  List<LauncherButton> buttons;

  static ButtonCatalog fromJson(dynamic json) {
    if (json is List) {
      final buttons = <LauncherButton>[];
      for (var i = 0; i < json.length; i++) {
        final item = json[i];
        if (item is! Map) continue;
        buttons.add(
          LauncherButton.fromJson(Map<String, dynamic>.from(item))
              .copyWith(sectionId: ButtonSection.generalId, sortIndex: i),
        );
      }
      return ButtonCatalog(sections: [ButtonSection.general], buttons: buttons);
    }
    if (json is Map) {
      final rawSections = json['sections'];
      final rawButtons = json['buttons'];
      final sections = rawSections is List
          ? rawSections
                .whereType<Map>()
                .map(
                  (e) => ButtonSection.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : <ButtonSection>[];
      if (sections.isEmpty) sections.add(ButtonSection.general);
      final buttons = rawButtons is List
          ? rawButtons
                .whereType<Map>()
                .map(
                  (e) => LauncherButton.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : <LauncherButton>[];
      return ButtonCatalog(sections: sections, buttons: buttons)..normalize();
    }
    return ButtonCatalog();
  }

  Map<String, dynamic> toJson() => {
    'version': 2,
    'sections': sections.map((s) => s.toJson()).toList(),
    'buttons': buttons.map((b) => b.toJson()).toList(),
  };

  void normalize() {
    final ids = sections.map((s) => s.id).toSet();
    if (!ids.contains(ButtonSection.generalId)) {
      sections.insert(0, ButtonSection.general);
    }
    buttons = [
      for (final b in buttons)
        ids.contains(b.sectionId)
            ? b
            : b.copyWith(sectionId: ButtonSection.generalId),
    ];
    reindex();
  }

  void reindex() {
    final next = <LauncherButton>[];
    for (final section in sections) {
      final group = buttons.where((b) => b.sectionId == section.id).toList()
        ..sort((a, b) => a.sortIndex.compareTo(b.sortIndex));
      for (var i = 0; i < group.length; i++) {
        next.add(group[i].copyWith(sortIndex: i));
      }
    }
    buttons = next;
  }

  List<LauncherButton> inSection(String sectionId) {
    final group = buttons.where((b) => b.sectionId == sectionId).toList()
      ..sort((a, b) => a.sortIndex.compareTo(b.sortIndex));
    return group;
  }

  void upsert(LauncherButton button) {
    final index = buttons.indexWhere((b) => b.id == button.id);
    if (index >= 0) {
      buttons[index] = button;
    } else {
      final group = inSection(button.sectionId);
      buttons.add(button.copyWith(sortIndex: group.length));
    }
    reindex();
  }

  void remove(String id) {
    buttons.removeWhere((b) => b.id == id);
    reindex();
  }

  void moveButton(
    String id, {
    required String sectionId,
    required int toIndex,
  }) {
    final button = buttons.firstWhere((b) => b.id == id);
    final others = buttons.where((b) => b.id != id).toList();
    final target = others.where((b) => b.sectionId == sectionId).toList()
      ..sort((a, b) => a.sortIndex.compareTo(b.sortIndex));
    final clamped = toIndex.clamp(0, target.length);
    target.insert(clamped, button.copyWith(sectionId: sectionId));
    for (var i = 0; i < target.length; i++) {
      target[i] = target[i].copyWith(sortIndex: i);
    }
    final rest = others.where((b) => b.sectionId != sectionId);
    buttons = [...rest, ...target];
    reindex();
  }

  /// Index d’insertion dans la liste sans l’élément déplacé.
  /// [gap] = 0 devant le premier, length derrière le dernier.
  static int insertIndex({required int from, required int gap}) {
    if (from >= 0 && gap > from) return gap - 1;
    return gap < 0 ? 0 : gap;
  }

  void addSection(ButtonSection section) {
    if (sections.any((s) => s.id == section.id)) return;
    sections.add(section);
  }

  void renameSection(String id, String title) {
    sections = [
      for (final s in sections)
        s.id == id
            ? s.copyWith(title: title.trim().isEmpty ? s.title : title.trim())
            : s,
    ];
  }

  void toggleCollapsed(String id) {
    sections = [
      for (final s in sections)
        s.id == id ? s.copyWith(collapsed: !s.collapsed) : s,
    ];
  }

  void removeSection(String id) {
    if (id == ButtonSection.generalId) return;
    buttons = [
      for (final b in buttons)
        b.sectionId == id ? b.copyWith(sectionId: ButtonSection.generalId) : b,
    ];
    sections.removeWhere((s) => s.id == id);
    reindex();
  }
}
