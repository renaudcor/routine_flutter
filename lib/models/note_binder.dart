class NoteTab {
  const NoteTab({required this.id, required this.name, required this.color});

  final String id;
  final String name;
  final String color;

  NoteTab copyWith({String? name, String? color}) {
    return NoteTab(id: id, name: name ?? this.name, color: color ?? this.color);
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'color': color};

  static NoteTab? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = '${raw['id'] ?? ''}'.trim();
    final name = '${raw['name'] ?? ''}'.trim();
    final color = '${raw['color'] ?? ''}'.trim();
    if (id.isEmpty || name.isEmpty || color.isEmpty) return null;
    return NoteTab(id: id, name: name, color: color);
  }
}

class NoteBinder {
  const NoteBinder({this.tabs = const [], this.files = const {}});

  final List<NoteTab> tabs;
  final Map<String, String> files;

  static const palette = [
    '#F4E04D',
    '#F08A2A',
    '#5EC8E5',
    '#7B5EA7',
    '#C23B55',
    '#3D9B7A',
    '#E07A5F',
    '#8EA05A',
  ];

  NoteTab? tabById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final tab in tabs) {
      if (tab.id == id) return tab;
    }
    return null;
  }

  String? tabIdOf(String fileName) {
    final id = files[fileName];
    if (tabById(id) == null) return null;
    return id;
  }

  NoteBinder addTab({
    required String id,
    required String name,
    required String color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return this;
    return NoteBinder(
      tabs: [
        ...tabs,
        NoteTab(id: id, name: trimmed, color: color),
      ],
      files: files,
    );
  }

  NoteBinder updateTab(NoteTab tab) {
    return NoteBinder(
      tabs: [
        for (final current in tabs)
          if (current.id == tab.id) tab else current,
      ],
      files: files,
    );
  }

  NoteBinder removeTab(String id) {
    return NoteBinder(
      tabs: [
        for (final tab in tabs)
          if (tab.id != id) tab,
      ],
      files: {
        for (final entry in files.entries)
          if (entry.value != id) entry.key: entry.value,
      },
    );
  }

  NoteBinder assign(String fileName, String? tabId) {
    final next = Map<String, String>.from(files);
    if (tabId == null || tabById(tabId) == null) {
      next.remove(fileName);
    } else {
      next[fileName] = tabId;
    }
    return NoteBinder(tabs: tabs, files: next);
  }

  NoteBinder moveFile(String from, String to) {
    if (from == to || !files.containsKey(from)) return this;
    final next = Map<String, String>.from(files);
    final tabId = next.remove(from);
    if (tabId != null) next[to] = tabId;
    return NoteBinder(tabs: tabs, files: next);
  }

  NoteBinder forgetFile(String fileName) {
    if (!files.containsKey(fileName)) return this;
    final next = Map<String, String>.from(files)..remove(fileName);
    return NoteBinder(tabs: tabs, files: next);
  }

  Map<String, dynamic> toJson() => {
    'tabs': [for (final tab in tabs) tab.toJson()],
    'files': files,
  };

  factory NoteBinder.fromJson(Object? raw) {
    if (raw is! Map) return const NoteBinder();
    final tabs = <NoteTab>[];
    final seen = <String>{};
    final rawTabs = raw['tabs'];
    if (rawTabs is List) {
      for (final item in rawTabs) {
        final tab = NoteTab.fromJson(item);
        if (tab == null || !seen.add(tab.id)) continue;
        tabs.add(tab);
      }
    }
    final files = <String, String>{};
    final rawFiles = raw['files'];
    if (rawFiles is Map) {
      rawFiles.forEach((key, value) {
        final fileName = '$key'.trim();
        final tabId = '$value'.trim();
        if (fileName.isEmpty || !seen.contains(tabId)) return;
        files[fileName] = tabId;
      });
    }
    return NoteBinder(tabs: tabs, files: files);
  }
}
